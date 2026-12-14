local Knit = require("@Packages/Knit");
local NetworkController = Knit.CreateController{
    Name = "NetworkController";
};

function NetworkController:KnitStart()
    self.network_service = Knit.GetService("NetworkService");
end;

function NetworkController:get_signal(signal_name:string)
    return self.network_service[signal_name];
end;

function NetworkController:call_channel(channel_name, ...)
	return self.network_service:call_channel(channel_name, ...);
end;

return NetworkController;
