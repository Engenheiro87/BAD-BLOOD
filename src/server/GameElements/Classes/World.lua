local SafeZoneService = require("@CombatApp/Services/SafeZoneService")
local WorldConfigs = require("@SharedConfigs/WorldConfigs");
local python_imported = require("@Shared/Systems/PythonImported");
local World = {};
World.__index = World;

function World.new(folder, config) : World_Instance
    local self = setmetatable({}, World);

    World.assertWorldFolder(folder);
    local components = folder:WaitForChild("Components")::Folder;

    self.worldFolder = folder;
    self.config = config;
    self.components = python_imported.dict_comprehension(
        config.Components, 
        function(
                componentName,
                componentData:WorldConfigs.component
            )
            return componentName, self:loadComponent(
                components:FindFirstChild(componentData.InstanceName),
                componentName,
                componentData
            );
        end
    );
    
    return self;
end;

function World.getFolder(self:World_Instance)

    return self.worldFolder;
    
end;

function World.getComponent(self:World_Instance, componentId:number) : Instance?

    return self.components[componentId];
    
end;

function World.serialize(self:World_Instance)
    return {
	components = self.components;
    }
end;

-- Static methods
function World.assertWorldFolder(folder:Folder)

    local components = folder:FindFirstChild("Components");

    assert(components and components:IsA("Folder"), "Map is lacking \"Components\" or components isn't a folder.");
    
end;

function World.loadComponent(
        self:World_Instance,
        component:Instance,
        componentId,
        componentData:WorldConfigs.component
    )

    if componentId == WorldConfigs.Components.SafeZones then
        SafeZoneService.initialize(component);
    end;

    return component;
    
end;

type World_fields = {
    worldFolder:Folder;
    centerCFrame:CFrame;
    config: {[string]:any};
    components:{[number]:Instance};
};

export type World_Instance = World_fields &
typeof(World);

return World
