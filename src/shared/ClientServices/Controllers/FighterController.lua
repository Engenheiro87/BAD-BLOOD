local AnimationHandler = require("@ClientServices/Modules/Handlers/AnimationHandler")
local States = require("@Shared/Enums/States")
local FighterController = {};
FighterController.__index = FighterController;

function FighterController.new(json, createFunction, sessionProperties) : FighterController_Instance
    local self = setmetatable({}, FighterController);
    
    -- Game object attributes
    self._type = json._type;
    self.id = json.id;
    self.model = json.model;
    self.variant = json.variant;
    self.state = json.state;
    self.health = json.health;
    self.max_health = json.max_health;

    -- Fighter attributes
    self.enabled = json.enabled;
    self.userId = json.userId;
    self.power = json.power;
    self.resistance = json.resistance;
    
    -- Controller attributes
    self.dependencies = sessionProperties;
    self.localFighter = false;

    self.animations = {};
    
    return self;
end;

function FighterController.canAttack(self:FighterController_Instance) : (boolean)
    return self:getEnabled() and 
        self:getState()==States.fighterStates.Idle;
end;

function FighterController.setEnabled(self:FighterController_Instance, enabled)
    self.enabled = enabled;
end;

function FighterController.getEnabled(self:FighterController_Instance)
    return self.enabled;
end;

function FighterController.setState(self:FighterController_Instance, newState) : ()
    self.state = newState;
end;

function FighterController.getState(self:FighterController_Instance) : (any)
    return self.state;
end;

function FighterController.setAsLocal(self:FighterController_Instance, isLocal:boolean)
    local currentValue = self.localFighter;
    if currentValue == isLocal then
        return;
    end;
    self.localFighter = isLocal;

    if isLocal then
        -- Set indicators or start UI
        -- based on this controller.
    end;
end;

function FighterController.setHealth(self:FighterController_Instance, newHealth)
    self.health = newHealth;
end;

function FighterController.destroy(self:FighterController_Instance)
    AnimationHandler.clearAnimatorRegister(
        AnimationHandler.getAnimatorFromModel(
            self.model
        )
    );
end;

type FighterController_fields = {
    enabled:boolean;
    model:Model;
    variant:any;
    state:any;
    health:number;
    max_health:number;
    userId:number?;
    power:number;
    resistance:number;
    localFighter:boolean;
    dependencies:{[string]:any};
    animations:{[string]:AnimationTrack};
};

export type FighterController_Instance = FighterController_fields &
typeof(FighterController);

return FighterController
