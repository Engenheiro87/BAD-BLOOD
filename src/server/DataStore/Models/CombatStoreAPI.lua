local ProfileAPI = require("@DataStoreApp/ProfileAPI")
local CombatStoreAPI = {};
local api = CombatStoreAPI;

function api.incrementKills(playerObject, killCount)

    ProfileAPI.increment(
        playerObject.user_id, 
        "kills", 
        killCount, 
        {
            ProfileAPI.CONSTRAINTS.notUnder0;
            ProfileAPI.CONSTRAINTS.isInteger;
        }
    );
    
end;

return CombatStoreAPI;