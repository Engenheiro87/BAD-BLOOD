local ContentProvider = game:GetService("ContentProvider")
local PoolSystem = {};
PoolSystem.__index = PoolSystem;

function PoolSystem.new(templateInstance:Instance, cleanUpFunction:(Instance)->()) : PoolSystem_Instance
    local self = setmetatable({}, PoolSystem);
    
    self.template = templateInstance;
    self.activePool = {};
    self.inactivePool = {};
    self.templates = {};
    self.destroyingTrackers = {};
    self.cleanUpFunction = cleanUpFunction;
    
    ContentProvider:PreloadAsync({templateInstance});
    
    return self;
end;

function PoolSystem._init(self:PoolSystem_Instance, instanceCount:number) : (PoolSystem_Instance)
    local inactivePool = self.inactivePool;
    for i = 1, instanceCount do
        local clone = self:createNew();
        PoolSystem.appendToList(inactivePool, clone);
    end;
    return self;
end;

function PoolSystem.createNew(self:PoolSystem_Instance) : (Instance)
    return self.template:Clone();
end;

function PoolSystem.allocateInstance(self:PoolSystem_Instance, properties) : (Instance, ()->())
    local inactivePool = self.inactivePool;
    local clearedUp = false;
    local object;
    if #inactivePool <= 0 then
        object = self:createNew();
    else
        object = inactivePool[1];
    end;
    self:addActive(object);
    self:trackDestruction(object);
    if properties then
        PoolSystem.applyProperties(object, properties);
    end;
    return object, function()
        if clearedUp then
            return;
        end;
        clearedUp = true;
        self:addInactive(object);
    end;
end;

function PoolSystem.trackDestruction(self:PoolSystem_Instance, object:Instance) : (RBXScriptConnection)
    local connection = object.Destroying:Once(function()
        self.destroyingTrackers[object] = nil;
        PoolSystem.removeFromList(self.inactivePool, object);
        PoolSystem.removeFromList(self.activePool, object);
    end);
    self.destroyingTrackers[object] = connection;
    return connection;
end;

function PoolSystem.addActive(self:PoolSystem_Instance, object) : ()
    local activePool = self.activePool;
    local inactivePool = self.inactivePool;
    PoolSystem.removeFromList(inactivePool, object);
    PoolSystem.appendToList(activePool, object);
end;

function PoolSystem.addInactive(self:PoolSystem_Instance, object) : ()
    local cleanUp = self.cleanUpFunction;
    local destroyingTracker = self.destroyingTrackers[object];
    PoolSystem.removeFromList(self.activePool, object);
    PoolSystem.appendToList(self.inactivePool, object);
    if cleanUp then
        cleanUp(object);
    end;
    if destroyingTracker then
        destroyingTracker:Disconnect();
    end;
    self.destroyingTrackers[object] = nil;
end;

function PoolSystem.applyProperties(
        object:Instance, 
        properties:{[string]:any}
    )
    local versionTag = "_version";
    if properties[versionTag] then
        if object:GetAttribute(versionTag) == properties[versionTag] then
            return;
        end;
    end;
    object:SetAttribute(versionTag, properties[versionTag]);
    for propertyName, propertyValue in properties do
        if propertyName == versionTag then
            continue;
        end;
        object[propertyName] = propertyValue;
    end;
    return object;
end;

function PoolSystem.appendToList(list, object) : ()
    if not table.find(list, object) then
        table.insert(list, object);
    end;
end;

function PoolSystem.removeFromList(list, object) : ()
    local index = table.find(list, object);
    if index then
        table.remove(list, index);
    end;
end;

type PoolSystem_fields = {
    activePool:{};
    inactivePool:{};
    template:{};
    cleanUpFunction:(Instance)->();
    destroyingTrackers:{[Instance]:RBXScriptConnection};
    template:Instance;
};

export type PoolSystem_Instance = PoolSystem_fields &
typeof(PoolSystem);

return PoolSystem
