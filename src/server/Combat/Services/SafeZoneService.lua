local CollectionService = game:GetService("CollectionService")

local Physics = require("@CoreApp/Services/Physics")
local WorldConfigs = require("@SharedConfigs/WorldConfigs")
local SafeZoneService = {
    INITIALIZED = false;
    collectionTag = nil ::string;
    MINIMUM_HEALTH_PERCENTAGE = .75;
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

end;

function SafeZoneService.addParts(parts:{BasePart})

    assert(self.INITIALIZED, "[SZ SERVICE]: Not initialized.");
    for _, part in parts do
        self.addPartAsZone(part);
    end;
    
end;

function SafeZoneService.addPartAsZone(part:BasePart)
    part:AddTag(self.collectionTag);
    part.CollisionGroup = Physics.GROUP_NAMES.safeZone;
end;

function SafeZoneService.getZones()
    return CollectionService:GetTagged(self.collectionTag);
end;

function SafeZoneService.getSafeZoneInPosition(position:Vector3)

    assert(self.INITIALIZED, "[SZ SERVICE]: Not initialized.");
    local zones = self.getZones();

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