local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local DataTemplate = require("@DataStoreApp/DataTemplate")
local PlayerObject = require("@PlayersApp/Classes/PlayerObject")
local ProfileStore = require("@ServerPackages/ProfileStore")

local ProfileService = {
    INITIALIZED = false;
    store = nil :: typeof(ProfileStore.New(...));
    profiles = {} ::{typeof(ProfileStore.New(...):StartSessionAsync(...))};
    leaderstatsValues = {
        -- ADDRESS in database : instance details
        kills = {
            name = "Kills";
            instanceType = "IntValue";
            getValue = function(data)
                return data.kills or 0;
            end;
        };
        deaths = {
            name = "Deaths";
            instanceType = "IntValue";
            getValue = function(data)
                return data.deaths or 0;
            end;
        };
    }::{[string]:{name:string, instanceType:string, getValue:({any})->(any)}};
};

local self = ProfileService;

function ProfileService.initialize()
    if self.INITIALIZED then
        return;
    end;
    self.INITIALIZED = true;

    self.store = ProfileStore.New(
        RunService:IsStudio() and "TestData" or "PlayerStore", 
        self.getTemplateByVersion(
            self.getCurrentTemplateVersion()
        )
    );

end;

function ProfileService.getCurrentTemplateVersion() : (number)

    return DataTemplate.CURRENT_VERSION;
    
end;

function ProfileService.getTemplateByVersion(version)

    return DataTemplate.Structures[version];
    
end;

function ProfileService.setProfile(userId:number, profile)

    self.profiles[userId] = profile;
    
end;

function ProfileService.getProfile(userId:number)

    return self.profiles[userId];
    
end;

function ProfileService.getLeaderStats(userId:number) : Folder?

    local rPlayer = Players:GetPlayerByUserId(userId);
    if not rPlayer then
        return;
    end;
    return rPlayer:FindFirstChild("leaderstats");
    
end;

function ProfileService.createProfile(player:PlayerObject.PlayerObject_Instance)

    self.assertInitialized();
    local robloxPlayer = player:getRobloxPlayer();
    local userId = player.user_id;

    local profile = self.store:StartSessionAsync(
        `{userId}`,
        {
            Cancel = function()
                return robloxPlayer.Parent ~= Players;
            end;
        }
    );

    if profile ~= nil then

        profile:AddUserId(userId) -- GDPR compliance
        profile:Reconcile() -- Fill in missing variables from PROFILE_TEMPLATE (optional)

        profile.OnSessionEnd:Connect(function()
            self.setProfile(userId, nil);
            robloxPlayer:Kick(`Profile session end - Please rejoin`)
        end);

        if robloxPlayer.Parent == Players then
        
            self.setProfile(userId, profile);
            self.createLeaderstats(player, profile.Data);
            print(`Profile loaded for {player.display_name}!`);
	    print("Profile =", profile);

        else
            -- The robloxPlayer has left before the profile session started
            profile:EndSession()
        end

   else
        -- This condition should only happen when the Roblox server is shutting down
        robloxPlayer:Kick(`Profile load fail - Please rejoin`)
   end
    
end;

-- HELPERS
function ProfileService.assertInitialized()
    assert(self.INITIALIZED, "Profile Service hasn't been initialized yet.");
end;
function ProfileService.createLeaderstats(playerObject:PlayerObject.PlayerObject_Instance, userData)
    local rPlayer = playerObject:getRobloxPlayer();
    if rPlayer then
        local leaderstats = Instance.new("Folder");
        leaderstats.Name = "leaderstats";
        leaderstats.Parent = rPlayer;

        for baseName, instanceData in self.leaderstatsValues do
            local newInstance = Instance.new(instanceData.instanceType);
            newInstance.Value = instanceData.getValue(userData);
	    newInstance.Name = instanceData.name;
            newInstance.Parent = leaderstats;
        end;
    end;
end;
--

-- EVENTS
function ProfileService.onPlayerAdded(playerObject:PlayerObject.PlayerObject_Instance)

    self.createProfile(playerObject);
     
end;

function ProfileService.onPlayerRemoved(playerObject:PlayerObject.PlayerObject_Instance)

    self.assertInitialized();
    local userId = playerObject.user_id;
    local profile = self.getProfile(userId);

    if profile ~= nil then
	    print(`Ending session for player {playerObject.user_id}`);
        profile:EndSession();
    end;
    
end;
--


return ProfileService;
