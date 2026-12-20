local HitBox = require("@CombatApp/Classes/HitBox")
local GameObject = require("@GameElementsApp/Classes/GameObject")
local ResultIds = require("@Shared/Enums/ResultIds")
local States = require("@Shared/Enums/States")
local types = require("@Shared/Enums/types")
local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
local InheritanceHandler = require("@Shared/Systems/InheritanceHandler")
local Fighter = {};
Fighter.__index = Fighter;
InheritanceHandler.inheritMethods(Fighter, Fighter, {GameObject});

function Fighter.new(model, power, resistance) : Fighter_Instance
    local self = InheritanceHandler.inheritAttributes(
        {}, 
        Fighter, 
        {
            GameObject.new({
                _type = types.Fighter,
                model = model,
                defaultState = States.fighterStates.Idle,
            })
        }
    );
    
    self.power = power;
    self.resistance = resistance;
    self.player = nil;
    self.lastMoveId = nil;
    self.lastMoveTime = 0;
    self.cooldownEnd = 0;
    self.hitbox = nil;

    self:init();
    
    return self;
end;

function Fighter.setResistance(self:Fighter_Instance, resistance)

    self.resistance = resistance;
    
end;

function Fighter.block(self:Fighter_Instance)
    
end;

function Fighter.attack(self:Fighter_Instance, moveId:number) : number

    -- TODO: implement cooldown per move
    -- instead of global
    if self:isOnCooldown() then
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

    local moveStart = tick();
    self.lastMoveId = moveId;
    self.lastMoveTime = moveStart;
    self:setCooldown(moveStart+(moveData.cooldownTime or 0));

    local charWidth = self:getSize().X;
    hitbox:setOffsetAndSize(
        CFrame.new(
            0,
            moveData.hitboxHeight,
            (moveData.hitboxOrientation or -1)*moveData.range/2
        ),
        Vector3.new(charWidth, 2, moveData.range)
    );
        
    task.wait(moveData.windUpTime);
    hitbox:activate(moveData.damageWindowDuration, {damage = self.power});
    task.wait(moveData.damageWindowDuration+moveData.recoilTime);
    
    return ResultIds.AttackResultIds.success;

end;

function Fighter.addHitBox(self:Fighter_Instance, hitbox)
    self.hitbox = hitbox;
end;

function Fighter.setCooldown(self:Fighter_Instance, endTime:number)
    self.cooldownEnd = endTime;
end;

function Fighter.isOnCooldown(self:Fighter_Instance) : boolean
    return tick()<self.cooldownEnd;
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

    primitive.userId = playerObject and playerObject.user_id;
    primitive.power = self.power;
    primitive.resistance = self.resistance;
    
    return primitive;
end;

function Fighter.take_damage(self:Fighter_Instance, damage)
    local resistance = self.resistance;
    damage = (1-resistance)*damage;
    GameObject.take_damage(self, damage);
end;

type Fighter_fields = {
    power:number;
    resistance:number;
    hitbox:HitBox.HitBox_Instance?;
    player:any;
    lastMoveId:number?;
    lastMoveTime:number;
    cooldownEnd:number;
};

export type Fighter_Instance = Fighter_fields &
typeof(Fighter)
&GameObject.GameObject_Instance;


return Fighter
