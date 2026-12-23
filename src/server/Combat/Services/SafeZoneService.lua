local CollectionService = game:GetService("CollectionService")

local WorldConfigs = require("@SharedConfigs/WorldConfigs")
local SafeZoneService = {
    INITIALIZED = false;
    collectionTag = nil ::string;
    zones = {}::{BasePart};
};
local self = SafeZoneService;

function SafeZoneService.initialize(zoneFolder:Folder)

    if self.INITIALIZED then
        return;
    end;
    self.INITIALIZED = true;
    
    local collectionTag = WorldConfigs.Collections[
        WorldConfigs.Components.SafeZones
        ];
    assert(collectionTag~=nil, "[SAFE ZONE SERVICE]: Missing collection tag for safe zones.");
    self.collectionTag = collectionTag;

    self.addParts(zoneFolder:GetChildren());

    self.refreshZones();

end;

function SafeZoneService.addParts(parts:{BasePart})

    assert(self.INITIALIZED, "[SZ SERVICE]: Not initialized.");
    for _, part in parts do
        part:AddTag(self.collectionTag);
    end;
    
end;

function SafeZoneService.refreshZones()

    assert(self.INITIALIZED, "[SZ SERVICE]: Not initialized.");
    local zones = CollectionService:GetTagged(self.collectionTag);
    self.zones = zones;
    
end;

function SafeZoneService.getSafeZoneInPosition(position:Vector3)

    assert(self.INITIALIZED, "[SZ SERVICE]: Not initialized.");
    local zones = self.zones;

    for _, zone:BasePart in zones do
        local result = self.isInZone(position, zone);
        if result == true then
            return zone;
        end;
    end;

    return nil;
end;

function SafeZoneService.isInZone(position:Vector3, zone:BasePart) : (boolean)

    local oPosition = zone.CFrame:PointToObjectSpace(position);
    local halfSize = zone.Size/2;

    return math.abs(oPosition.X)<=halfSize.X and
    	   math.abs(oPosition.Z)<=halfSize.Z and
    	   math.abs(oPosition.Y)<=halfSize.Y;

end;

return SafeZoneService;