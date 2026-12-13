local ObjectRegistry = {
    __registry = {}
};

function ObjectRegistry.register(object_type:string, key:any, value:any)
    local registry = ObjectRegistry.get_registry(object_type) or
        ObjectRegistry.create_registry(object_type);
    
    registry[key] = value;
end;

function ObjectRegistry.unregister(registry_name:string, key:any)
    local registry = ObjectRegistry.get_registry(registry_name);
    if not registry then
        return;
    end;

    registry[key] = nil;
end;

function ObjectRegistry.create_registry(registry_name:string)
    local new_registry = {};
    ObjectRegistry.__registry[registry_name] = new_registry;
    
    return new_registry;
end;

function ObjectRegistry.get_registry(registry_name:string)
    return ObjectRegistry.__registry[registry_name];
end;

function ObjectRegistry.get(registry_name:string, key:any): any
    local registry = ObjectRegistry.get_registry(registry_name);
    if not registry then
        return;
    end;

    return registry[key];
end;

function ObjectRegistry.query(filters:query_filters)

    local allowed_registries = filters.FilterTypes;
    local ExcludedTeam = not filters.IncludeTeamId and filters.ExcludeTeamId;
    local IncludedTeam = not filters.ExcludeTeamId and filters.IncludeTeamId;
    local ExcludedObjects = filters.ExcludeObjects;
    local IncludedObjects = filters.IncludeObjects;

    local Origin = filters.Origin;
    local Radius = Origin and filters.Radius;

    local RequiredMethods = filters.RequiredMethods;
    local RequiredAttributes = filters.RequiredAttributes;


    -- this search
    local FILTERED_OBJECTS = {};
    local SEARCHED_OBJECTS = {};

    local function was_searched(object)
	    return table.find(SEARCHED_OBJECTS, object);
    end;

    for registry_name, registry in pairs(ObjectRegistry.__registry) do
        if allowed_registries and not table.find(allowed_registries, registry_name) then 
            continue;
        end;

        for key, value in pairs(registry) do
            if was_searched(value) then
                continue;
            end;
            local world_cframe:CFrame = value.get_world_cframe and value:get_world_cframe();
            local distance:number? = world_cframe and Radius and (world_cframe.Position - Origin.Position).Magnitude;
            local team_id:number? = value.team_id;
            
            -- SPACIAL FILTERING
            if Radius then

                if not distance or distance>Radius then
                    continue;
                end;

            end;

            -- TEAM FILTERING
            if ExcludedTeam or IncludedTeam then

                if not team_id then
                    continue;
                end;

                if ExcludedTeam and table.find(ExcludedTeam, team_id) then
                    continue;
                elseif IncludedTeam and not table.find(IncludedTeam, team_id) then
                    continue;
                end;

            end;

            -- OBJECT FILTERING
            if IncludedObjects and not table.find(IncludedObjects, value) then
                continue;
            elseif ExcludedObjects and table.find(ExcludedObjects, value) then
                continue;
            end;

            if RequiredMethods then
                local filtered = false;
                for _, method_name in pairs(RequiredMethods) do
                    local found = value[method_name];
                    if not found then
                        filtered = true;
                        break;
                    end;
                end;
                if filtered then
                    continue;
                end;
            end;

            if RequiredAttributes then

                local filtered = false;
                for attributeName, expectedValue in pairs(RequiredAttributes) do

                    if value[attributeName] ~= expectedValue then
                        filtered = true;
                        break;
                    end;
                
                end;

                if filtered then
                    continue;
                end;
            
            end;

            FILTERED_OBJECTS[key] = value;
	        table.insert(SEARCHED_OBJECTS, value);
        end;

    end;

    return FILTERED_OBJECTS;

end;

export type query_filters = {
    Origin:CFrame?; -- Origin of the thing searching
    Radius:number?; -- Radius of search starting from Origin

    ExcludeTeamId:{number}?; -- Search only objects with team id and team id ~= this
    IncludeTeamId:{number}?; -- Search only objects with team id and team_id == this

    ExcludeObjects:{any}?;
    IncludeObjects:{any}?;

    FilterTypes:{string}?; -- Search only objects in these registries

    RequiredMethods:{string}?;-- Search only objects with these methods
    RequiredAttributes:{[string]:any}? -- Search only objects with these attributes
};

return ObjectRegistry;
