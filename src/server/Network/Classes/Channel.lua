local Players = game:GetService("Players")

local player_object = require("@PlayersApp/Classes/PlayerObject");
local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry");
local Signal = require("@Packages/_Index/sleitnick_comm@1.0.1/Signal")
local types = require("@Shared/Enums/types")
local Channel = {};
Channel.__index = Channel;

function Channel.new(channel_name:string, signal)
    local self = setmetatable({}, Channel);

    self.name = channel_name;

    self.signal = signal;
    self.connections = {};
    self._main_connection = signal:Connect(function(player:Player, ...)

        local translated_player = 
            ObjectRegistry.get(
                types.PlayerObject,
                player.UserId
            ) or self:waitForPlayerId(player.UserId, 15);

        if not translated_player then
            warn("Couldn't find player_object instance for player id = "..tostring(player.UserId));
	    warn("object registry =", ObjectRegistry);
            return;
        elseif translated_player.is_bot then
            warn("Can't fire a signal to a bot.");
            return;
        end;

        for _, callable in pairs(self.connections) do
            callable(translated_player, ...);
        end;

    end);

    self.main_route = nil;

    ObjectRegistry.register(
        types.Channel,
        self.name,
        self
    );
    
    return self;
end;

function Channel.waitForPlayerId(self:Channel_Instance, userId, maxWait:number?)
    local playerObject;
    local start = tick();
    while not playerObject and tick()-start<maxWait do
	playerObject  = 
            ObjectRegistry.get(
                types.PlayerObject,
                userId 
            );
	task.wait(.05);
    end;
    return playerObject;
end;

function Channel:connect(connection_name:string, callable)
    self.connections[connection_name] = callable;
end;

function Channel:get_signal()
    return self.signal;
end;

function Channel:fire(...)
    local signal = self.signal;
    signal:FireAll(...);
end;

function Channel:fire_client(user_id:number, ...)
    local roblox_player = Players:GetPlayerByUserId(user_id);
    if not roblox_player then
        return;
    end;

    local signal = self.signal;
    signal:Fire(roblox_player, ...);
end;

function Channel:destroy()
    local connection:RBXScriptConnection = self._main_connection;
    if connection then
        connection:Disconnect();
    end;
end;

function Channel:set_route(route)
    self.main_route = route;
end;

function Channel:call(player:player_object.PlayerObject_Instance, ...)
    local route = self.main_route;

    if route then
        return route(player, ...);
    end;

    return;
end;

type KnitSignal = typeof(Signal.new(...));

type Channel_fields = {
    name:string;
    signal:KnitSignal;
    connections:{()->()};
    main_route:((player_object.PlayerObject_Instance, any)->(any))?;
};

export type Channel_Instance = Channel_fields & typeof(Channel);

return Channel
