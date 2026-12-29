local UserService = game:GetService("UserService")

local StateClass = require("@CoreApp/Classes/StateClass")
local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local DataTemplate = require("@DataStoreApp/DataTemplate")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local SignalNames = require("@Shared/Enums/SignalNames")
local States = require("@Shared/Enums/States")
local types = require("@Shared/Enums/types")
local InheritanceHandler = require("@Shared/Systems/InheritanceHandler")
local PlayerObject = {};
PlayerObject.__index = PlayerObject;
InheritanceHandler.inheritMethods(PlayerObject, PlayerObject, {StateClass});

function PlayerObject.new(player:Player, profile_data:any??)
    local self = InheritanceHandler.inheritAttributes(
        {}, 
        PlayerObject, 
        {
            StateClass.new(States.playerStates.Loading);
        }
    )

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
    
    return self;
end;

function PlayerObject.onRespawn(self:PlayerObject_Instance, newCharacter:Model)

    self.character = newCharacter;
    
end;

function PlayerObject.getCharacter(self:PlayerObject_Instance)
	return self.character or self.player.Character or self.player.CharacterAdded:Wait();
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

    local playerChannel = ObjectRegistry.get(
        types.Channel,
        SignalNames.PlayerSignal
    );
    local userId = self.user_id;
    self.fighter = fighter;
    if playerChannel then
        playerChannel:fire_client(
            userId,
            {
                context = ContextEnums.setLocalFighter,
                json = {
                    fighterId = fighter and fighter.id;
                }
            }
        );
    end;

end;

function PlayerObject.getFighterObject(self:PlayerObject_Instance)

    return self.fighter;

end;

function PlayerObject.getCFrame(self:PlayerObject_Instance) : (CFrame?)
    local character = self:getCharacter();
    if not character then
        return;
    end;
    return character:GetBoundingBox();
end;

function PlayerObject.getRobloxPlayer(self:PlayerObject_Instance) : (Player)
    return self.player;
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

export type PlayerObject_Instance = PlayerObject_fields&typeof(PlayerObject)
&StateClass.StateClass_Instance;

return PlayerObject;
