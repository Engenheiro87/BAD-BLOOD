local Fighter = require("@CombatApp/Classes/Fighter")
local HitBox = require("@CombatApp/Classes/HitBox")
local CombatService = require("@CombatApp/Services/CombatService")
local ReplicationService = require("@NetworkApp/Services/ReplicationService")
local PlayerObject = require("@PlayersApp/Classes/PlayerObject")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local SignalNames = require("@Shared/Enums/SignalNames")
local types = require("@Shared/Enums/types")
local Constraints = require("@Shared/Libraries/Constraints")
local FighterFactory = {
    DEFAULTS = {
        power = 15;
        resistance = 0;
    }
};

function FighterFactory.createFighter(model:Model, params:fighterParams) : Fighter.Fighter_Instance
    
    local newFighter = Fighter.new(
        model, 
        params.power or FighterFactory.DEFAULTS.power, 
        params.resistance or FighterFactory.DEFAULTS.resistance
    );
    FighterFactory.createHitBox(newFighter);

    return newFighter;

end;

function FighterFactory.createHitBox(fighter:Fighter.Fighter_Instance)
    
    local fighterRoot = fighter:get_root();
    
    local overlapParams = OverlapParams.new();
    overlapParams.FilterDescendantsInstances = {fighter:get_model()};
    overlapParams.FilterType = Enum.RaycastFilterType.Exclude;

    local newHitBox = HitBox.new({
        reference = fighterRoot;
        offset = CFrame.new();
        size = Vector3.zero;
        overlapParams = overlapParams;
    }):setConnection(types.Fighter, FighterFactory.onFighterHit);
    
    fighter:addHitBox(newHitBox);
    
end;

function FighterFactory.onFighterHit(hitboxCallbackParams:HitBox.callbackParams)
    local headshotDamage = Constraints.MULTIPLIERS.HEADSHOT_DAMAGE;
    local part = hitboxCallbackParams.part;
    local otherFighter:Fighter.Fighter_Instance = hitboxCallbackParams.object;
    local activateCallParams = hitboxCallbackParams.activateCallParams;
    local collisionCFrame = hitboxCallbackParams.roughCollisionCFrame;
    if not otherFighter then
        return;
    end;
    if not activateCallParams then
        warn("no activate call parameters received during damage application. hitboxCallbackParams =", hitboxCallbackParams);
        return;
    end;
    local attacker:Fighter.Fighter_Instance = activateCallParams.attacker;
    local damageTaken = otherFighter:take_damage(
        activateCallParams.damage*(part and part.Name == "Head" and headshotDamage or 1)
    );
    local criticalEnd = activateCallParams.criticalEnd;
    ReplicationService.fireWithinRadius(
        SignalNames.EventSignal,
        {
            origin = collisionCFrame.Position
        },
        {
            context = ContextEnums.StrikeImpact,
            json = {
                impactType = CombatService.getImpactType({
                    criticalEnd = criticalEnd;
                    hitTime = hitboxCallbackParams.hitTime
                });
                impactCFrame = collisionCFrame;
                impactForce = .5*damageTaken/attacker:getPower();
                attackerId = attacker.id;
                victimId = otherFighter.id;
            }
        }
    );
end;

export type fighterParams = {
    player:PlayerObject.PlayerObject_Instance?;
    power:number?;
    resistance:number?;
}

return FighterFactory;
