local UserService = game:GetService("UserService")

local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local DataTemplate = require("@DataStoreApp/DataTemplate")
local types = require("@Shared/Enums/types")
local PlayerObject = {};
PlayerObject.__index = PlayerObject;

function PlayerObject.new(player:Player, profile_data:any??)
    local self = setmetatable({}, PlayerObject);

    local user_info = PlayerObject.get_user_info(player.UserId);

    self._type = types.PlayerObject;
    self.user_id = player.UserId;
    self.name = user_info['Username'] or '???';
    self.display_name = user_info['DisplayName'] or "???";
    self.profile_data = profile_data or DataTemplate;
    self.character = player.Character;
    self.connections = {};
    self.player = player;
    self.fighter = nil;
    
    ObjectRegistry.register(
        types.PlayerObject,
        self.user_id,
        self
    );

    self:_init();
    
    return self;
end;

function PlayerObject._init(self:PlayerObject_Instance)

    local connections = self.connections;
    local player = self.player;

    table.insert(
        connections,
        player.CharacterAdded:Connect(function(character: Model)
            self.character = character;
        end)    
    );
    
end;

function PlayerObject:get_data(data_name:string?, default_value:any?) : any
    if not data_name then
        return self.profile_data;
    end;
    return self.profile_data[data_name] or default_value;
end;

function PlayerObject.destroy(self:PlayerObject_Instance)
    
    local connections = self.connections;

    for _, v in pairs(connections) do
        v:Disconnect();
    end;

    ObjectRegistry.unregister(
        types.PlayerObject,
        self.user_id
    );

end;

function PlayerObject.setFighterObject(self:PlayerObject_Instance, fighter)

    self.fighter = fighter;

end;

function PlayerObject.getFighterObject(self:PlayerObject_Instance)

    return self.fighter;

end;

-- static methods
function PlayerObject.get_user_info(user_id):{}
    local _sucess, result = pcall(function()
        return UserService:GetUserInfosByUserIdsAsync({user_id})[1];
    end);
    return result;
end;

type PlayerObject_fields = {
    user_id:number;
    name:string;
    display_name:string;
    profile_data:{any};
    connections:{RBXScriptConnection};
    player:Player;
    character:Model?;
    fighter: any;
};

export type PlayerObject_Instance = PlayerObject_fields&typeof(PlayerObject);

return PlayerObject;
