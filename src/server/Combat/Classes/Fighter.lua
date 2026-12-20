local HitBox = require("@CombatApp/Classes/HitBox")
local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local GameObject = require("@GameElementsApp/Classes/GameObject")
local Channel = require("@NetworkApp/Classes/Channel")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local ResultIds = require("@Shared/Enums/ResultIds")
local SignalNames = require("@Shared/Enums/SignalNames")
local States = require("@Shared/Enums/States")
local types = require("@Shared/Enums/types")
local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
local InheritanceHandler = require("@Shared/Systems/InheritanceHandler")
local Fighter = {};
Fighter.__index = Fighter;
InheritanceHandler.inheritMethods(Fighter, Fighter, {GameObject});
FIGHTER_STATES = States.fighterStates;

function Fighter.new(model, power, resistance) : Fighter_Instance
    local self = InheritanceHandler.inheritAttributes(
        {}, 
        Fighter, 
        {
            GameObject.new({
                _type = types.Fighter,
                model = model,
                defaultState = FIGHTER_STATES.Idle,
            })
        }
    );

    self.stateRoutes = {
        [FIGHTER_STATES.Stunned] = self.onStunned;
    }
    self.enabled = true;
    self.power = power;
    self.resistance = resistance;
    self.player = nil;
    self.lastMoveId = nil;
    self.lastMoveTime = 0;
    self.moveCooldowns = {};
    self.hitbox = nil;

    self:init();
    
    return self;
end;

function Fighter.onStunned(self:Fighter_Instance, duration) : ()
    local humanoid:Humanoid? = self:get_humanoid();
    if humanoid then
        humanoid.PlatformStand = true;
    end;
    task.delay(duration, function()
        humanoid.PlatformStand = false;
        self:setState(FIGHTER_STATES.Idle);
    end);
end;

function Fighter.setEnabled(self:Fighter_Instance, enabled)
    if self:getEnabled() == enabled then
        return;
    end;

    local fighterChannel = ObjectRegistry.get(
        types.Channel,
        SignalNames.FighterSignal
    )::Channel.Channel_Instance?;
    if fighterChannel then
        fighterChannel:fire({
            context = ContextEnums.SetEnabled,
            json = {
                _type = self._type;
                id = self.id;
                enabled = enabled
            }
        });
    end;
    self.enabled = enabled;
end;

function Fighter.getEnabled(self:Fighter_Instance)
    return self.enabled;
end;

function Fighter.canAttack(self:Fighter_Instance, moveId) : (boolean)
    return not self:isOnCooldown(moveId) and 
        self:getEnabled() and 
        self:getState()==FIGHTER_STATES.Idle;
end;

function Fighter.setResistance(self:Fighter_Instance, resistance)

    self.resistance = resistance;
    
end;

function Fighter.block(self:Fighter_Instance, moveId)

    if not self:canAttack(moveId) then
        return ResultIds.AttackResultIds.onCooldown;
    end;
    
    local moveData = MoveLibrary.MoveData[moveId];
    if not moveData then
        warn("[BLOCKING]: Couldn't find move data with moveId =", moveId);
        return ResultIds.AttackResultIds.unknownMove;
    end;

    self:setState(FIGHTER_STATES.Blocking);
    local moveStart = workspace:GetServerTimeNow();
    local cooldownEndTime = 
        moveStart +
        moveData.windUpTime +
        moveData.blockWindowDuration +
        moveData.recoilTime+
        (moveData.cooldownTime or 0);

    self.lastMoveId = moveId;
    self.lastMoveTime = moveStart;
    self:setCooldown(moveId, cooldownEndTime);
        
    task.delay(moveData.windUpTime, function()
        self:setResistance(moveData.resistance);
        task.wait(moveData.blockWindowDuration);
        self:setResistance(0);
        task.wait(moveData.recoilTime);
        self:setState(FIGHTER_STATES.Idle);
    end);

    return ResultIds.AttackResultIds.success, cooldownEndTime;
    
end;

function Fighter.attack(self:Fighter_Instance, moveId:number) : number

    if not self:canAttack(moveId) then
        return ResultIds.AttackResultIds.onCooldown;
    end;
    
    local moveData = MoveLibrary.MoveData[moveId];
    if not moveData then
        warn("Couldn't find move data with moveId =", moveId);
        return ResultIds.AttackResultIds.unknownMove;
    end;

    local hitbox = self.hitbox;
    if not hitbox then
        warn("Fighter doesn't have a hitbox. Fighter=", self);
        return ResultIds.AttackResultIds.missingHitBox;
    end;

    self:setState(FIGHTER_STATES.Attacking);
    local moveStart = workspace:GetServerTimeNow();
    local cooldownEndTime = moveStart+(moveData.cooldownTime or 0);

    self.lastMoveId = moveId;
    self.lastMoveTime = moveStart;
    self:setCooldown(moveId, cooldownEndTime);

    local charWidth = self:getSize().X;
    hitbox:setOffsetAndSize(
        CFrame.new(
            0,
            moveData.hitboxHeight,
            (moveData.hitboxOrientation or -1)*moveData.range/2
        ),
        Vector3.new(charWidth, 2, moveData.range)
    );
        
    task.delay(moveData.windUpTime, function()
        hitbox:activate(moveData.damageWindowDuration, {damage = self.power});
        task.wait(moveData.damageWindowDuration+moveData.recoilTime);
        self:setState(FIGHTER_STATES.Idle);
    end);

    return ResultIds.AttackResultIds.success, cooldownEndTime;

end;

function Fighter.addHitBox(self:Fighter_Instance, hitbox)
    self.hitbox = hitbox;
end;

function Fighter.setCooldown(self:Fighter_Instance, moveId, endTime:number)
    local moveCooldowns = self.moveCooldowns;
    moveCooldowns[moveId] = endTime;
end;

function Fighter.isOnCooldown(self:Fighter_Instance, moveId) : boolean
    local moveCooldowns = self.moveCooldowns;
    local register = moveCooldowns[moveId];
    return register and workspace:GetServerTimeNow()<=register;
end;

function Fighter.setPlayerObject(self:Fighter_Instance, playerObject)

    self.player = playerObject;
    
end;

function Fighter.getStateEnum(self:Fighter_Instance)

    return States.fighterStates;
    
end;

function Fighter.serialize(self:Fighter_Instance)
    local primitive = GameObject.serialize(self);
    local playerObject = self.player;

    primitive.enabled = self.enabled;
    primitive.userId = playerObject and playerObject.user_id;
    primitive.power = self.power;
    primitive.resistance = self.resistance;
    
    return primitive;
end;

function Fighter.take_damage(self:Fighter_Instance, damage)
    
    local currentState = self:getState();
    if currentState == FIGHTER_STATES.Stunned then
        return;
    end;

    if damage>=.15*self.health then
    	self:setState(FIGHTER_STATES.Stunned, 1);
    end;

    local resistance = self.resistance;
    damage = (1-resistance)*damage;
    GameObject.take_damage(self, damage);

end;

type Fighter_fields = {
    enabled:boolean;
    power:number;
    resistance:number;
    hitbox:HitBox.HitBox_Instance?;
    player:any;
    lastMoveId:number?;
    lastMoveTime:number;
    moveCooldowns:{[any]:number};
};

export type Fighter_Instance = Fighter_fields &
typeof(Fighter)
&GameObject.GameObject_Instance;


return Fighter
