local ContextEnums = require("@Shared/Enums/ContextEnums")
local SignalNames = require("@Shared/Enums/SignalNames")
local types = require("@Shared/Enums/types")
local KeybindsLibrary = require("@Shared/Libraries/KeybindsLibrary")
local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
local PythonImported = require("@Shared/Systems/PythonImported")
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
    
    -- Controller attributes
    self.dependencies = sessionProperties;
    self.localFighter = false;
    
    return self;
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

function FighterController.loadInputs(self:FighterController_Instance, inputController)

    print("loading fighter inputs... fighter =", self);
    
end;

function FighterController.unloadInputs(self:FighterController_Instance, inputController)

    print("unloading fighter inputs... fighter =", self);
    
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
    localFighter:boolean;
    dependencies:{[string]:any}
};

export type FighterController_Instance = FighterController_fields &
typeof(FighterController);

return FighterController