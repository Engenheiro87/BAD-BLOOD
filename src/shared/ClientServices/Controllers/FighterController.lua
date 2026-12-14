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
    self.userId = json.userId;
    self.power = json.power;
    self.resistance = json.resistance;
    
    return self;
end;

function FighterController.setHealth(self:FighterController_Instance, newHealth)
    self.health = newHealth;
end;

type FighterController_fields = {
    model:Model;
    variant:any;
    state:any;
    health:number;
    max_health:number;
    userId:number?;
    power:number;
    resistance:number;
};

export type FighterController_Instance = FighterController_fields &
typeof(FighterController);

return FighterController