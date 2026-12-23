--!strict
const Components = {
    SafeZones = 0;
};
const Collections = {
    [Components.SafeZones] = "safeZones";
};

export type component = {
    InstanceName:string;
}

return {

    Components = Components;
    Collections = Collections;
    Default = {
        Components = { -- instance names to look for.
            [Components.SafeZones] = {
                InstanceName = "SafeZones";
            }
        }
    };

}
