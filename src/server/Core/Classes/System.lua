local Session = require("@CoreApp/Classes/Session")
local NormalSession = require("@CoreApp/Models/NormalSession")
local Knit = require("@Packages/Knit")
local PlayerObject = require("@PlayersApp/Classes/PlayerObject")
local System = {};
System.__index = System;

function System.new() : System_Instance
    local self = setmetatable({}, System);
    
    self.currentSession = nil;
    self.knitServices = {
        PlayerService = Knit.GetService("PlayerService");
        NetworkService = Knit.GetService("NetworkService");
    };
    self.connections = {};
    
    self:waitForDependencies();
    
    return self;
end;

function System.waitForDependencies(self:System_Instance)

	for _, service in self.knitServices do
	    if not service.Loaded then
		    service.LOADED:Wait();
	    end;
	end;

end;

function System.initSession(self:System_Instance, session:Session.Session_Instance)

    local connections = self.connections;
    local playerService = self:getKnitService("PlayerService");


    -- making the connections
    table.insert(
        connections, 
        playerService.onPlayerAdded:Connect(
            function(playerObject:PlayerObject.PlayerObject_Instance)
                return session:onPlayerJoin(playerObject);
            end
        )
    );

    table.insert(
        connections, 
        playerService.onPlayerRemoved:Connect(
            function(playerObject:PlayerObject.PlayerObject_Instance)
                return session:onPlayerLeaving(playerObject);
            end
        )
    );

    table.insert(
        connections, 
        playerService.onPlayerRespawn:Connect(
            function(playerObject:PlayerObject.PlayerObject_Instance, newCharacter)
                return session:onPlayerRespawn(playerObject, newCharacter);
            end
        )
    );

end;

function System.run(self:System_Instance)

    local session = NormalSession.new();
    self.currentSession = session;
    
    self:initSession(session);
    
end;

function System.getKnitService(self:System_Instance, serviceName:string)

    return self.knitServices[serviceName];
    
end;

type System_fields = {
    currentSession: Session.Session_Instance;
    knitServices:any;
    connections:{RBXScriptConnection};
};

export type System_Instance = System_fields &
typeof(System);

return System
