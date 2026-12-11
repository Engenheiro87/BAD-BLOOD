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

function System.run(self:System_Instance)

    
end;

function System.getKnitService(self:System_Instance, serviceName:string)

    return self.knitServices[serviceName];
    
end;

type System_fields = {
    currentSession:nil;
    knitServices:any;
};

export type System_Instance = System_fields &
typeof(System);

return System
