local Players = game:GetService("Players")

local ProfileService = require("@DataStoreApp/Services/ProfileService")
local Knit = require("@Packages/Knit");
local Signal = require("@Packages/_Index/sleitnick_comm@1.0.1/Signal")
local PlayerObject = require("@PlayersApp/Classes/PlayerObject")

local PlayerService = Knit.CreateService({
    Name = "PlayerService";
    Client = {
	Loaded = Knit.CreateSignal();
	IsLoaded = false;
    };
    LOADED = Signal.new();
});

function PlayerService:KnitStart()
    -- signals
    self.onPlayerAdded = Signal.new();
    self.onPlayerRemoved = Signal.new();
    self.onPlayerRespawn = Signal.new();

    self.__players = {};
    self.__respawnConnections = {};

    ProfileService.initialize();

    for _, player in Players:GetPlayers() do
		self:create_player(player);
    end;

	Players.PlayerAdded:Connect(function(player: Player)
		local player_created:PlayerObject.PlayerObject_Instance = self:create_player(player);
		self.onPlayerAdded:Fire(player_created);
		self.__respawnConnections[player] = player.CharacterAdded:Connect(function(newCharacter)
			player_created:onRespawn(newCharacter);
			self.onPlayerRespawn:Fire(player_created, newCharacter);
		end)
    end);

    Players.PlayerRemoving:Connect(function(player: Player, _reason: Enum.PlayerExitReason)
        local object = self:get_player(player.UserId);
        local respawnConnection = self.__respawnConnections[player];
        if not object then
            return;
        end;
        if respawnConnection then
            respawnConnection:Disconnect();
            self.__respawnConnections[player] = nil;
        end;
        self.onPlayerRemoved:Fire(object);
        self:remove_player(player.UserId);
    end)
    self:setLoaded(true);
end;

function PlayerService:setLoaded(loaded)
    self.Loaded = loaded;
    self.Client.IsLoaded = loaded;
    if loaded then
	self.Client.Loaded:Fire();
        self.LOADED:Fire();
    end;
end;

function PlayerService:get_players() : {PlayerObject.PlayerObject_Instance}
	return self.__players;
end;

function PlayerService:get_player(user_id:number) : PlayerObject.PlayerObject_Instance?
    local player = self.__players[user_id];
    return player;
end;

function PlayerService:create_player(player:Player):PlayerObject.PlayerObject_Instance?
    if not self:get_player(player.UserId) then
        local new_player = PlayerObject.new(player);
        self.__players[player.UserId] = new_player;

        ProfileService.onPlayerAdded(new_player);
        return new_player;
    end;
    return;
end;

function PlayerService:remove_player(user_id:number)
    local player = self:get_player(user_id);
    -- if you want to implement a destroy function here.
    self.__players[user_id] = nil;
    ProfileService.onPlayerRemoved(player);
end;

function PlayerService:kick_player(user_id:number, message:string)
    local roblox_player = Players:GetPlayerByUserId(user_id);
    if roblox_player then
       roblox_player:Kick(message);
    end;
    self:remove_player(user_id);
end;

function PlayerService:kick_all(message:string)
    for _, player in pairs(Players:GetPlayers()) do
        self:kick_player(player.UserId, message);
    end;
end;

return PlayerService;
