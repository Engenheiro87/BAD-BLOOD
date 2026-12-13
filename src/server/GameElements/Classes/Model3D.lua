local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local types = require("@Shared/Enums/types")
local Model3D = {}
Model3D.__index = Model3D

function Model3D.new(model:Model)
    local self = setmetatable({}, Model3D);

    self._type = types.Model3D;
    self.model = model;
    self.collisionGroup = nil;

    ObjectRegistry.register(self._type, self.model, self);
    self:_track_destruction();

    return self
end;

function Model3D:_track_destruction()
    self.model.Destroying:Once(function()
        self:destroy();
    end);    
end;

function Model3D:pivot_to(cframe:CFrame)
    if self.model then
        self.model:PivotTo(cframe);
    end;
end;

function Model3D:get_root():BasePart?
    return self.model:FindFirstChild("HumanoidRootPart")
    or self.model:FindFirstChild("RootPart")
    or self.model.PrimaryPart;
end;

function Model3D:get_model()
    return self.model;
end;

function Model3D:get_boundingbox()
    local model:Model = self:get_model();
    local cframe, size = model:GetBoundingBox();

    return cframe, size;
end;

function Model3D.getSize(self:Model3D_Instance)
	local _cf, size = self.model:GetBoundingBox();
	return size;
end;

function Model3D:set_model_parent(parent:Instance?)
    if self.model then
        self.model.Parent = parent;
    end;
end;

function Model3D:get_child(child_name:string) : Instance?
    return self.model:FindFirstChild(child_name);
end;

function Model3D:scale(new_scale:number)
    if self.model then
        self.model:ScaleTo(new_scale);
    end;
end;

function Model3D:destroy()
    if self.destroyed then
	    return;
    end;
    self.destroyed = true;
    local model = self.model;
    ObjectRegistry.unregister(types.Model3D, model);

    if model and model:IsDescendantOf(game) then
	    model:Destroy();
    end;
end;

function Model3D:set_anchored(anchored:boolean)
    local root:BasePart = self:get_root();
    if not root then
        return;
    end;

    root.Anchored = anchored;
end;

function Model3D:claim_model()
    ObjectRegistry.register(types.Model3D, self.model, self);
end;

function Model3D:get_humanoid()
	return self.model:FindFirstChildOfClass("Humanoid");
end;

function Model3D.getCollisionGroup(self:Model3D_Instance)

    return self.collisionGroup;
    
end;

function Model3D.setCollisionGroup(self:Model3D_Instance, collisionGroup:string)

    local model = self.model;
    local currentGroup = self:getCollisionGroup();
    if currentGroup == collisionGroup then
        return;
    end;

    self.collisionGroup = collisionGroup;
    for _, part in model:GetChildren() do
        if not part:IsA"BasePart" then
            continue;
        end;
        part.CollisionGroup = collisionGroup;
    end;
    
end;

function Model3D:set_collision(can_collide:boolean)
	for _, part in pairs(self.model:GetDescendants()) do
		if not part:IsA"BasePart" then
			continue;
		end;
		if not can_collide then
			part:SetAttribute("CanCollide", part.CanCollide);
			part.CanCollide = can_collide;
	        else
			part.CanCollide = part:GetAttribute("CanCollide") or can_collide
		end;
	end;

end;

function Model3D:get_world_cframe()
    local root = self:get_root();
    if root then
        return root.CFrame;
    end;

    return;
end;

-- @staticmethods

function Model3D.from_part(part:BasePart)
    local new_model = Instance.new("Model");
    new_model.Name = "NewModel";
    new_model.PrimaryPart = part;

    return Model3D.new(new_model);
end;

function Model3D.from_empty(properties:{string:any}) : Model3D_Instance
    properties = properties or {};
    local default_properties = {
        Transparency = 1;
        CanCollide = false;
        CanQuery = false;
        CastShadow = false;
        CanTouch = false;
        Color = Color3.fromRGB(255,0,0);
        Size = Vector3.one;
        Anchored = false;
    };
    local new_model = Instance.new("Model");
    new_model.Name = properties['name'] or "Empty";

    local empty = Instance.new("Part");
    empty.Parent = new_model;
    
    for prop_name:string, prop_value in pairs(default_properties) do
        empty[prop_name] = properties[prop_name] or prop_value;
    end;

    new_model.PrimaryPart = empty;
    new_model.Name = properties["ModelName"] or "NewModel";

    return Model3D.new(new_model);
end;

type Model3D_fields = {
    model:Model;
    collisionGroup:string;
};

export type Model3D_Instance = Model3D_fields&
typeof(Model3D);

return Model3D;
