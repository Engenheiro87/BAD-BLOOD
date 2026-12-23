local ControllerRegistry = {
    __registry = {}
};

function ControllerRegistry.register(object_type:string, key:any, value:any)
    local registry = ControllerRegistry.get_registry(object_type) or
        ControllerRegistry.create_registry(object_type);
    
    registry[key] = value;
end;

function ControllerRegistry.unregister(registry_name:string, key:any)
    local registry = ControllerRegistry.get_registry(registry_name);
    if not registry then
        return;
    end;

    registry[key] = nil;
end;

function ControllerRegistry.create_registry(registry_name:string)
    local new_registry = {};
    ControllerRegistry.__registry[registry_name] = new_registry;
    
    return new_registry;
end;

function ControllerRegistry.get_registry(registry_name:string)
    return ControllerRegistry.__registry[registry_name];
end;

function ControllerRegistry.get(registry_name:string, key:any): any
    local registry = ControllerRegistry.get_registry(registry_name);
    if not registry then
        return;
    end;

    return registry[key];
end;

return ControllerRegistry;
