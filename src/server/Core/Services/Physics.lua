local PhysicsService = game:GetService("PhysicsService")

const GROUP_NAMES = {
    safeZone = "safeZoneGroup";
    unsafe = "unsafe";
    Default = "Default";
};
const COLLISIONS = {
	[GROUP_NAMES.safeZone] = {
		GROUP_NAMES.Default,
		GROUP_NAMES.unsafe
	};
	[GROUP_NAMES.unsafe] = {
		GROUP_NAMES.Default,
		GROUP_NAMES.safeZone
	};
}
local Physics = {
    INITIALIZED = false;
    DEFAULT_GROUP = GROUP_NAMES.Default;
    GROUP_NAMES = GROUP_NAMES;
};
local self = Physics;

function Physics.initialize()

    if self.INITIALIZED then
        return;
    end;
    self.INITIALIZED = true;
    self.initializeGroups();

end;

function Physics.initializeGroups()
    -- registering groups
    for index:string, groupName:string in pairs(GROUP_NAMES) do
        self.createGroup(groupName);
    end;
    -- setting collisions
    for groupName, collisions in COLLISIONS do
	    self.setCollisionsFrom(groupName, collisions);
    end;
end;

function Physics.setCollisionsFrom(group0, collisions)
	for index, otherGroup in pairs(GROUP_NAMES) do
		PhysicsService:CollisionGroupSetCollidable(
			group0, 
			otherGroup,
			table.find(collisions, otherGroup)~=nil
		);
	end;

end;

function Physics.createGroup(name:string)

	if name == GROUP_NAMES.Default then
		return;
	end;
    PhysicsService:RegisterCollisionGroup(name);

end;

function Physics.addModelToGroup(model:Model, groupName:string)
    for _, part in model:GetDescendants() do
        if not part:IsA("BasePart") then
            continue;
        end;
        part.CollisionGroup = groupName;
    end;
end;

function Physics.apply_part_impulse(part:BasePart, direction:Vector3, power:number?)
	part:ApplyImpulse(
		(direction * part.AssemblyMass)
 		*(power or 1)
	);
end;

return Physics;
