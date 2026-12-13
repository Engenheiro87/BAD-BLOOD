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
    self.hitboxes = {};

    self:init();
    
    return self;
end;

function Fighter.setResistance(self:Fighter_Instance, resistance)

    self.resistance = resistance;
    
end;

function Fighter.addHitBox(self:Fighter_Instance, hitboxId:any, hitbox:HitBox.HitBox_Instance)
    self.hitboxes[hitboxId] = hitbox;
end;

function Fighter.removeHitBox(self:Fighter_Instance, hitboxId:any)
    self.hitboxes[hitboxId] = nil;
end;

function Fighter.block(self:Fighter_Instance)
    
end;

function Fighter.attack(self:Fighter_Instance, moveId:integer) : number

    if self:isOnCooldown() then
        return ResultIds.AttackResultIds.onCooldown;
    end;
    
    local moveData = MoveLibrary.MoveData[moveId];
    if not moveData then
        warn("Couldn't find move data with moveId =", moveId);
        return ResultIds.AttackResultIds.unknownMove;
    end;

    local moveHitboxId = moveData.hitboxType;
    local hitboxes = self.hitboxes;
    local currentHitbox:HitBox.HitBox_Instance? = hitboxes[moveHitboxId];
    if not currentHitbox then
        warn("Couldn't find hitbox with hitbox type =", moveHitboxId, "for move ID =", moveId);
        return ResultIds.AttackResultIds.missingHitBox;
    end;
        
    task.wait(moveData.windUpTime);
    currentHitbox:activate(moveData.damageWindowDuration, {damage = self.power});
    task.wait(moveData.damageWindowDuration+moveData.recoilTime);
    
    local moveEnd = tick();
    self.lastMoveId = moveId;
    self.lastMoveTime = moveEnd;
    self:setCooldown(moveEnd+(moveData.cooldownTime or 0));

    return ResultIds.AttackResultIds.success;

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

type Fighter_fields = {
    power:number;
    resistance:number;
    hitboxes:{[string]:HitBox.HitBox_Instance};
    player:any;
    lastMoveId:number?;
    lastMoveTime:number;
    cooldownEnd:number;
};

export type Fighter_Instance = Fighter_fields &
typeof(Fighter)
&GameObject.GameObject_Instance;


return Fighter
