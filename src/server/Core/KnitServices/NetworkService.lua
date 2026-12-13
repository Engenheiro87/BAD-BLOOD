local Channel = require("@NetworkApp/Classes/Channel");
local Knit = require("@Packages/Knit")
local Signal = require("@Packages/_Index/sleitnick_comm@1.0.1/Signal")
local SignalNames = require("@Shared/Enums/SignalNames");

local NetworkService = Knit.CreateService({
    Name = "NetworkService";
    Client = {
        Loaded = Knit.CreateSignal();
        IsLoaded = false;
    };

    LOADED = Signal.new(); -- So other services wait until this is loaded.
});

for _, channel_name in pairs(SignalNames) do
	NetworkService.Client[channel_name] = Knit.CreateSignal();
end;

function NetworkService:KnitStart()

    self.PlayerService = Knit.GetService("PlayerService");

    self.__channels = {};

    self:load_channels();

end;

function NetworkService:load_channels()
    for _, channel_name in pairs(SignalNames) do
	    local signal = self.Client[channel_name];

        self:create_channel(channel_name, signal);
    end;

    self:set_loaded(true);
end;

function NetworkService:set_loaded(loaded:boolean)
    self.Loaded = loaded;
    self.Client.IsLoaded = loaded;

    if loaded then
        self.LOADED:Fire();
        self.Client.Loaded:Fire();
    end;
end;

function NetworkService:get_channel(channel_name:string)
    return self.__channels[channel_name];
end;

function NetworkService:create_channel(channel_name:string, signal)
    local channel = Channel.new(channel_name, signal);
    self.__channels[channel_name] = channel;
end;

function NetworkService.Client:call_channel(player:Player, channel_name:string, ...)

    self = NetworkService;
    local channel:Channel.Channel_Instance = self:get_channel(channel_name);

    if not channel then
        warn("Couldn't find channel \""..tostring(channel_name).."\"!");
        return;
    end;

    local translated_player = self.PlayerService:get_player(player.UserId);

    if not translated_player then
        return warn("The player "..tostring(player.UserId).." doesn't have a player object.");
    end;

    return channel:call(translated_player, ...);

end;

return NetworkService;
