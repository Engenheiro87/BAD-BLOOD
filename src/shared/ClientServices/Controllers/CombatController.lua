local AnimationHandler = require("@Modules/Handlers/AnimationHandler")
local Signal = require("@Packages/_Index/sleitnick_comm@1.0.1/Signal")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local ResultIds = require("@Shared/Enums/ResultIds")
local SignalNames = require("@Shared/Enums/SignalNames")
local States = require("@Shared/Enums/States")
local AnimationLibrary = require("@Shared/Libraries/AnimationLibrary")
local CombatController = {};
CombatController.__index = CombatController;

const ANIMATION_TRACKER = {};

function CombatController.new(dependencies) : CombatController_Instance
    local self = setmetatable({}, CombatController);
    
    self.dependencies = dependencies;
    -- cooldown ends
    self.cooldowns = {};
    self.onCooldownChanged = Signal.new();
    
    return self;
end;

function CombatController.getLocalFighter(self:CombatController_Instance) : (any)
    return self.dependencies.getLocalFighter();
end;

function CombatController.getCooldownEndTime(self:CombatController_Instance, moveId) : (number)
    return self.cooldowns[moveId] or 0;
end;

function CombatController.canUseMove(
        self:CombatController_Instance, 
        moveId
    ) : (boolean)

    local current = self:getCooldownEndTime(moveId);
    return self:canAttack() and workspace:GetServerTimeNow() > current;
    
end;

function CombatController.setCooldownEndTimeForMove(self:CombatController_Instance, moveId, endTime) : ()
    local cooldowns = self.cooldowns;
    cooldowns[moveId] = endTime;
    self.onCooldownChanged:Fire(moveId, endTime);
end;

function CombatController.canAttack(self:CombatController_Instance) : (boolean)
    local localFighter = self:getLocalFighter();
    return localFighter and localFighter:canAttack();
end;

function CombatController.getAnimation(self:CombatController_Instance, moveId:number)

    local animationData = AnimationLibrary.COMBAT[moveId];
    if typeof(animationData) == "number" then
        return animationData;
    end;

    local tracker = ANIMATION_TRACKER[moveId];
    if not tracker then
        tracker = 0;
        ANIMATION_TRACKER[moveId] = tracker;
    end;
    if tracker+1>#animationData then
        tracker = 1;
    else
        tracker += 1;
    end;

    ANIMATION_TRACKER[moveId] = tracker;
    return animationData[tracker];
    
end;

function CombatController.playMoveAnimation(self:CombatController_Instance, 
        fighter, 
        moveId
    ) : ()
    local moveAnimation = AnimationHandler.getOrCreateFromController(
        fighter,
        self:getAnimation(moveId)
    );
    local currentAnimation = fighter.currentAnimation;
    if currentAnimation and currentAnimation.IsPlaying then
        currentAnimation:Stop();
    end;
    
    fighter.currentAnimation = moveAnimation;
    moveAnimation:Play();
    return moveAnimation;
end;

function CombatController.promptAction(
        self:CombatController_Instance, 
        moveId,
        finalState,
        context
    ) : ()

    if not self:canUseMove(moveId) then
        return;
    end;

    local networkController = self.dependencies.knitControllers.NetworkController;

    local fighter = self:getLocalFighter();
    if not fighter then
        warn("Strike command ran without local fighter controller.");
        return;
    end;

    fighter:setState(finalState);
    
    local moveAnimation = self:playMoveAnimation(fighter, moveId);

    networkController:call_channel(
        SignalNames.FighterSignal,
        {
            context = context,
            json = {
                moveId = moveId;
            }
        }
    ):andThen(function(resultId, cooldownEndTime:number?)
        if resultId ~= ResultIds.AttackResultIds.success then
            -- correction (server declined)
            fighter:setState(States.fighterStates.Idle);
            moveAnimation:Stop();
            warn(`[COMBAT CONTROLLER]: Something went wrong while performing move. Move ID = {moveId} | Result Id = {resultId}`);
            return;
        end;
        self:setCooldownEndTimeForMove(
            moveId,
            cooldownEndTime
        );
    end);

end;

function CombatController.promptAttack(
        self:CombatController_Instance, 
        moveId
    ) : ()
    return self:promptAction(
        moveId, 
        States.fighterStates.Attacking,
        ContextEnums.FighterStrike
    );
end;

function CombatController.promptDefense(
        self:CombatController_Instance, 
        moveId
    ) : ()
    return self:promptAction(
        moveId, 
        States.fighterStates.Blocking, 
        ContextEnums.FighterBlock
    );
end;
type KnitSignal = typeof(Signal.new());
type CombatController_fields = {
    dependencies:{[string]:any};
    cooldowns:{[any]:number?};
    onCooldownChanged:KnitSignal;
};

export type CombatController_Instance = CombatController_fields &
typeof(CombatController);

return CombatController
