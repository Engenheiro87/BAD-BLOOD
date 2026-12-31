local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local Channel = require("@NetworkApp/Classes/Channel")
local types = require("@Shared/Enums/types")
local ReplicationService = {};

DEFAULT_REPLICATION_RADIUS = 100;

function ReplicationService.getChannel(signalName) : Channel.Channel_Instance?

    return ObjectRegistry.get(
        types.Channel,
        signalName
    );
    
end;

function ReplicationService.fireTo(playerObject, channelName, ...) : ()

    local channel = ReplicationService.getChannel(channelName);
    if not channel then
        warn(`[REPLICATION SERVICE]: Could not find network channel named \"{channelName}\"`);
        return;
    end;
    channel:fire_client(playerObject.user_id, ...);
    
end;

function ReplicationService.fireWithinRadius(
        channelName:any,
        spatialData:spatialData,
        ...
    )
    
    local channel = ReplicationService.getChannel(
        channelName
    );
    local playerRegistry;
    local origin, radius = 
        spatialData.origin,
        spatialData.radius or DEFAULT_REPLICATION_RADIUS;
    if not channel then
        warn("[REPLICATION SERVICE]: Could not find channel named \""..tostring(channelName).."\"");
        return;
    end;

    playerRegistry = ObjectRegistry.get_registry(
        types.PlayerObject
    );

    for _, playerObject in playerRegistry do
        
        local charCFrame = playerObject:getCFrame();
        if not charCFrame then
            continue;
        end;

        if (charCFrame.Position - origin).Magnitude>radius then
            continue;
        end;

        channel:fire_client(playerObject.user_id, ...);

    end;
    
end;
export type spatialData = {
    origin:Vector3,
    radius:number? 
} ;

return ReplicationService;