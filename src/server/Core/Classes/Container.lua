local GameObject = require("@GameElementsApp/Classes/GameObject");
local Container = {};
Container.__index = Container;

function Container.new(typeRestriction:number, robloxParent:Instance?, restriction:((GameObject.GameObject_Instance)->(boolean))?) : Container_Instance
    local self = setmetatable({}, Container);
    
    self.typeRestriction = typeRestriction;
    self.restriction = restriction;
    self.objects = {};
    self.robloxParent = robloxParent;
    self.parentingPolicy = nil;
    
    return self;
end;

function Container.canEnter(self:Container_Instance, object:GameObject.GameObject_Instance):boolean

    local restriction = self.restriction;
    if restriction then
        return restriction(object);
    end;

    return object._type == self.typeRestriction;
    
end;

function Container.insert(self:Container_Instance, object:GameObject.GameObject_Instance, key:any)

    local allowed = self:canEnter(object);
    if not allowed then
	    warn("Attempt to insert object from type =", object._type, "into container with type = ", self.typeRestriction);
        return;
    end;

    local parentingPolicy = self.parentingPolicy;
    local rParent = self.robloxParent;
    if parentingPolicy then
        object:set_model_parent(
            parentingPolicy(object)
        );
    elseif rParent then
        object:set_model_parent(rParent);
    end;

    self.objects[key or object.id] = object;
    
end;

function Container.remove(self:Container_Instance, id:string)

    self.objects[id] = nil;
    
end;

function Container.getObject(self:Container_Instance, id:string)

    return self.objects[id];
    
end;

function Container.getAll(self:Container_Instance)

    return self.objects;
    
end;

function Container.clear(self:Container_Instance)

    table.clear(self.objects);
    
end;

function Container.clearAndDestroy(self:Container_Instance)

    for _, v in pairs(self.objects) do

        v:destroy();
    
    end;
    self:clear();
    
end;

function Container.setParentingPolicy(self:Container_Instance, policy)

    self.parentingPolicy = policy;
    return self;
    
end;

function Container.createDirectory(name:string?, parent:Instance?) : Folder

    local newFolder = Instance.new("Folder");
    newFolder.Name = name or "NewFolder";
    newFolder.Parent = parent;

    return newFolder;
    
end;

type Container_fields = {
    typeRestriction:number,
    restriction:((GameObject.GameObject_Instance)->(boolean));
    objects:{[string]:GameObject.GameObject_Instance};
    robloxParent:Instance?;
    parentingPolicy:(GameObject.GameObject_Instance)->(Instance?);
};

export type Container_Instance = Container_fields &
typeof(Container);

return Container
