local HitBox = require("@CombatApp/Classes/HitBox")
local CombatService = require("@CombatApp/Services/CombatService")
local SafeZoneService = require("@CombatApp/Services/SafeZoneService")
local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local Physics = require("@CoreApp/Services/Physics")
local GameObject = require("@GameElementsApp/Classes/GameObject")
local Channel = require("@NetworkApp/Classes/Channel")
local LivingBeing = require("@GameElementsApp/Classes/LivingBeing");
local ContextEnums = require("@Shared/Enums/ContextEnums")
local ResultIds = require("@Shared/Enums/ResultIds")
local SignalNames = require("@Shared/Enums/SignalNames")
local States = require("@Shared/Enums/States")
local types = require("@Shared/Enums/types")
local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
local InheritanceHandler = require("@Shared/Systems/InheritanceHandler")
local CombatCalculator = require("@SharedCalcs/CombatCalculator")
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
        [FIGHTER_STATES.Idle] = self.onIdle;
    }
    self.enabled = true;
    self.power = power;
    self.resistance = resistance;
    self.player = nil;
    self.lastMoveId = nil;
    self.lastMoveTime = 0;
    self.lastDamageReceived = 0;
    self.moveCooldowns = {};
    self.hitbox = nil;
    self.actionVersion = 0;
    self.stunToken = 0;

    self.lastHitLogId = nil;

    self:init();
    
    return self;
end;

function Fighter.getPower(self:Fighter_Instance) : (number)
    return self.power;
end;

function Fighter.bumpActionVersion(self:Fighter_Instance) : (number)
    self.actionVersion+=1;
    return self.actionVersion;
end;

function Fighter.getActionVersion(self:Fighter_Instance) : (number)
    return self.actionVersion;
end;

function Fighter.selfRagdollEnabled(self:Fighter_Instance, enabled:boolean, duration) : ()
    CombatService.ragdollFighter(self, duration);
end;

function Fighter.onIdle(self:Fighter_Instance) : ()
    self:setWalkSpeed(CombatService.DEFAULT_SPEED);
end;

function Fighter.onStunned(self:Fighter_Instance, duration) : ()
    self.stunToken+=1;
    local myStunToken = self.stunToken;
    self:bumpActionVersion();

    local humanoid:Humanoid? = self:get_humanoid();
    if humanoid then
        humanoid.PlatformStand = true;
    end;
    self:selfRagdollEnabled(
        true, 
        duration,
        function()
            return self.stunToken == myStunToken;
        end
    );
    task.delay(duration, function()
        if self.stunToken ~= myStunToken then
            return;
        end;

         if humanoid then
            humanoid.PlatformStand = false;
         end;

        if self:getState()==FIGHTER_STATES.Stunned then
            self:setState(FIGHTER_STATES.Idle);
        end;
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

    local myActionVersion = self:bumpActionVersion();

    self:setState(FIGHTER_STATES.Blocking);
    local moveStart = workspace:GetServerTimeNow();
    local cooldownEndTime = 
        moveStart +
        moveData.windUpTime +
        moveData.blockWindowDuration +
        moveData.recoilTime+
        (moveData.cooldownTime or 0);

    CombatService.applyBalanceSpeed(
        self, 
        myActionVersion,
        moveId
    );

    self.lastMoveId = moveId;
    self.lastMoveTime = moveStart;
    self:setCooldown(moveId, cooldownEndTime);

    local function stillThis() : (boolean)
        return self.actionVersion == myActionVersion and
            self:getState()==FIGHTER_STATES.Blocking;
    end;
    task.delay(moveData.windUpTime, function()
        if not stillThis() then
            return;
        end;
        self:setResistance(moveData.resistance);
        task.wait(moveData.blockWindowDuration);
        -- if they get damaged here, we still need
        -- to reset the resistance.
        self:setResistance(0);
        task.wait(moveData.recoilTime);
        if not stillThis() then
            return;
        end;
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
    local myActionVersion = self:bumpActionVersion();
    local moveStart = workspace:GetServerTimeNow();
    local cooldownEndTime = moveStart +
        moveData.windUpTime+
        moveData.damageWindowDuration+
        moveData.recoilTime+
        (moveData.cooldownTime or 0);
    
    CombatService.applyBalanceSpeed(
        self, 
        myActionVersion, 
        moveId
    );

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
        -- if they get damaged during windup
        if (self.actionVersion ~= myActionVersion or 
            self:getState() ~= FIGHTER_STATES.Attacking) then
            return;
        end
        hitbox:activate(
            moveData.damageWindowDuration, 
            {
                criticalEnd =
                    moveStart +
                    moveData.windUpTime +
                    moveData.damageWindowDuration/2;
                moveId = moveId;
                damage = self.power*(moveData.damageMultiplier or 1),
                attacker = self,
            }
        );
        task.wait(moveData.damageWindowDuration+moveData.recoilTime);
        -- if they get damaged during hitbox
        if (self.actionVersion ~= myActionVersion or 
            self:getState() ~= FIGHTER_STATES.Attacking) then
            return;
        end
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

function Fighter.calculateFinalDamage(self:Fighter_Instance, intentDamage) : (number)
    local resistance = self.resistance;
    local finalDamage = (1-resistance)*intentDamage;

    return finalDamage;
end;

function Fighter.destroy(self:Fighter_Instance) : ()
    if self.lastHitLogId then
        local log = ObjectRegistry.get(
            types.Log,
            self.lastHitLogId
        );
        if log then
            log:destroy();
        end;
    end;
    GameObject.destroy(self);
end;

function Fighter.onAttacked(self:Fighter_Instance) : ()
    local lastDamageReceived = self.lastDamageReceived or 0;
    local now = os.clock();
    local delta = now-lastDamageReceived;
    local stunTime = CombatCalculator.getStunTime(delta);

    self.lastDamageReceived = now;

    if stunTime>=.05 then
        self:setState(FIGHTER_STATES.Stunned, stunTime);
    end;
end;

function Fighter.take_damage(self:Fighter_Instance, damage)
    
    local currentState = self:getState();
    if currentState == FIGHTER_STATES.Stunned then
        return 0;
    end;

    self:onAttacked();

    return GameObject.take_damage(
        self, 
        self:calculateFinalDamage(damage)
    );

end;

function Fighter.setHealth(self:Fighter_Instance, newHealth)
    LivingBeing.setHealth(self, newHealth);

    local safeHealth = self.health >= SafeZoneService.MINIMUM_HEALTH_PERCENTAGE*self.max_health
    local collisionGroup = 
        safeHealth and Physics.GROUP_NAMES.safeZone or
        Physics.GROUP_NAMES.unsafe
    self:setCollisionGroup(
	    collisionGroup
    );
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
    actionVersion:number;
    stunToken:number;
    lastHitLogId:string;
    lastDamageReceived:number;
};

export type Fighter_Instance = Fighter_fields &
typeof(Fighter)
&GameObject.GameObject_Instance;


return Fighter
