local FighterController = require("@Controllers/FighterController")
local types = require("@Shared/Enums/types")
local PythonImported = require("@Shared/Systems/PythonImported")
local SessionController = {};
SessionController.__index = SessionController;

function SessionController.new(json, createFunction, systemProperties) : SessionController_Instance
    local self = setmetatable({}, SessionController);
    
    self._type = types.Session;
    self.fighters = PythonImported.dict_comprehension(
        json.fighters, 
        function(userId, fighterData)
            return fighterData.id, createFunction(fighterData, systemProperties);
        end
    );
    
    return self;
end;

function SessionController.addFighter(self:SessionController_Instance, id, fighter)
    self.fighters[id] = fighter;
end;

function SessionController.removeFighter(self:SessionController_Instance, id)
    self.fighters[id] = nil;
end;

function SessionController.getFighter(self:SessionController_Instance, id)
    return self.fighters[id];
end;

type SessionController_fields = {
    fighters:{[any]:FighterController.FighterController_Instance};
};

export type SessionController_Instance = SessionController_fields &
typeof(SessionController);

return SessionController