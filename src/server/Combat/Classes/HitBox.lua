local RunService = game:GetService("RunService")

local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local types = require("@Shared/Enums/types")
local HitBox = {};
HitBox.__index = HitBox;

function HitBox.new(hitboxParams:hitboxParams) : HitBox_Instance
    local self = setmetatable({}, HitBox);
    
    self.reference = hitboxParams.reference;
    self.offset = hitboxParams.offset or CFrame.new();
    self.size = hitboxParams.size or Vector3.one;
    self.enabled = false;
    self.activeWindow = hitboxParams.activeWindow;
    self.overlapParams = hitboxParams.overlapParams;
    self.connections = {};
    self.maxObjectDetections = hitboxParams.maxObjectDetections or 1;
    
    return self;
end;

function HitBox.setActiveWindow(self:HitBox_Instance, window:number?)

    self.activeWindow = window >=0 and window or nil;
    
end;



function HitBox.activate(self:HitBox_Instance)

    local activationStart = tick();
    local activationEnd = self.activeWindow and activationStart + self.activeWindow;

    local instancesToFilter = {};
    local detections = 0;

    self.enabled = true;
    while self.enabled do

        if activationEnd and tick()>=activationEnd then
            self:deactivate();
            break;
        end;
        local queryResult = self:spatialQuery();
        
        for _, part:BasePart in queryResult do
            
            if detections>=self.maxObjectDetections then
                self:deactivate();
                break;
            end;

            local modelAncestor = part:FindFirstAncestorOfClass("Model");
            -- model was already verified
            if table.find(instancesToFilter, modelAncestor) or table.find(instancesToFilter, part) then
                continue;
            end;
            
            if not modelAncestor then
                -- random part
		table.insert(instancesToFilter, part);
                self:onPartFound(part);
                continue;
            end;
            
            table.insert(instancesToFilter, modelAncestor);
            self:onModelFound(part, modelAncestor);
            detections+=1;

        end;
        RunService.Heartbeat:Wait();
    
    end;
    table.clear(instancesToFilter);
    
end;

function HitBox.deactivate(self:HitBox_Instance)
    self.enabled = false;
end;

function HitBox.setConnection(self:HitBox_Instance, _type, callable:(callbackParams)->(any)?)
    self.connections[_type] = callable;
    return self;
end;

function HitBox.spatialQuery(self:HitBox_Instance)

    local hitboxCFrame = self.reference.CFrame * self.offset;
    local hitboxSize = self.size;
    return workspace:GetPartBoundsInBox(hitboxCFrame, hitboxSize, self.overlapParams);
    
end;

function HitBox.setOverlapParams(self:HitBox_Instance, newOverlapParams:OverlapParams)
    self.overlapParams = newOverlapParams;
end;

function HitBox.runCallableOfType(self:HitBox_Instance, _type, ...)
    local callable = self.connections[_type];
    if callable then
        task.spawn(callable, ...);
    end;
end;

function HitBox.onPartFound(self:HitBox_Instance, part:BasePart)
    self:runCallableOfType(types.Unknown, {part = part});
end;

function HitBox.onModelFound(self:HitBox_Instance, part:BasePart, model:Model)
    local ancestorObject = ObjectRegistry.get(types.Model3D, model);
    self:runCallableOfType(ancestorObject and ancestorObject._type or types.Unknown, {part = part, model = model, object = ancestorObject});
end;

export type hitboxParams = {
    reference: BasePart;
    offset: CFrame;
    size: Vector3;
    activeWindow: number?;
    overlapParams: OverlapParams?;
    maxObjectDetections: number?
};
export type callbackParams = {
    part:BasePart;
    model: Model;
    object: {any};
};

type HitBox_fields = {
    reference: BasePart;
    offset: CFrame;
    size: Vector3;
    enabled: boolean;
    activeWindow: number?;
    overlapParams: OverlapParams?;
    connections: {[any]:(any)->(any)};
    maxObjectDetections: number?
};

export type HitBox_Instance = HitBox_fields &
typeof(HitBox);

return HitBox
