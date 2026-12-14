local CommandRouter = require("@NetworkApp/Classes/CommandRouter")
local Session = {};
Session.__index = Session;

function Session.new() : Session_Instance
    local self = setmetatable({}, Session);
    
    self.timeStart = tick();
    self.commandRouter = CommandRouter.new(self);
    
    return self;
end;

function Session:run()
    error("No implementation for Session:run() on session = ", self);
end;

function Session:onPlayerJoin(playerObject)
    error("No implementation for Session:onPlayerJoin() on session = ", self);
end;

function Session:onPlayerLeaving(playerObject)
    error("No implementation for Session:onPlayerLeaving() on session = ", self);
end;

function Session:onPlayerRespawn(playerObject, newCharacter)
    error("No implementation for Session:onPlayerRespawn() on session = ", self);
end;

function Session.serialize(self:Session_Instance)
    error("No implementation for Session:serialize() on session ="..tostring(self));
end;

type Session_fields = {
    timeStart:number;
    commandRouter:CommandRouter.CommandRouter_Instance;
};

export type Session_Instance = Session_fields &
typeof(Session);

return Session
