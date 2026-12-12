local Container = require("@CoreApp/Classes/Container")
local GameObject = require("@GameElementsApp/Classes/GameObject")
local States = require("@Shared/Enums/States")
local types = require("@Shared/Enums/types")
local InheritanceHandler = require("@Shared/Systems/InheritanceHandler")
local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry");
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

    self:init();
    
    return self;
end;

function Fighter.setResistance(self:Fighter_Instance, resistance)

    self.resistance = resistance;
    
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
    hitboxes:Container.Container_Instance;
    player:any;
};

export type Fighter_Instance = Fighter_fields &
typeof(Fighter)
&GameObject.GameObject_Instance;

return Fighter
