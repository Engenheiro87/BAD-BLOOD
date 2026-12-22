local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local types = require("@Shared/Enums/types")
local HitBox = {};
HitBox.__index = HitBox;
VISUALIZE = false;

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
    self._type = types.HitBox;
    
    return self;
end;

function HitBox.setActiveWindow(self:HitBox_Instance, window:number?)

    self.activeWindow = window >=0 and window or nil;
    
end;

function HitBox.activate(self:HitBox_Instance, activeWindow:number?, detectionParams:{any}?)

    local activationStart = tick();
    local activationEnd = 
        (activeWindow and activationStart + activeWindow) or
        (self.activeWindow and activationStart + self.activeWindow);

    local instancesToFilter = {};
    local detections = 0;

    self.enabled = true;
    task.spawn(function()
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
                    self:onPartFound(part, detectionParams);
                    continue;
                end;
                
                table.insert(instancesToFilter, modelAncestor);
                self:onModelFound(part, modelAncestor, detectionParams);
                detections+=1;
                
            end;
            RunService.Heartbeat:Wait();
            
        end;
        table.clear(instancesToFilter);

    end)
    
end;

function HitBox.setOffsetAndSize(self:HitBox_Instance, offset:CFrame, size:Vector3)
    self.offset = offset;
    self.size = size;
end;

function HitBox.deactivate(self:HitBox_Instance)
    self.enabled = false;
end;

function HitBox.setConnection(self:HitBox_Instance, _type, callable:(callbackParams)->(any)?)
    self.connections[_type] = callable;
    return self;
end;

function HitBox.getCurrentCFrame(self:HitBox_Instance) : (CFrame)
    return self.reference.CFrame * self.offset;
end;

function HitBox.spatialQuery(self:HitBox_Instance)

    local hitboxCFrame = self:getCurrentCFrame();
    local hitboxSize = self.size;
    if VISUALIZE then
        HitBox.render(hitboxCFrame, hitboxSize);
    end;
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

function HitBox.onPartFound(self:HitBox_Instance, part:BasePart, detectionParams)
    self:runCallableOfType(
        types.Unknown, 
        {
            part = part, 
            activateCallParams=detectionParams
        }
    );
end;

function HitBox.onModelFound(self:HitBox_Instance, part:BasePart, model:Model, detectionParams)
    local ancestorObject = ObjectRegistry.get(types.Model3D, model);
    local hitBoxCFrame = self:getCurrentCFrame();
    self:runCallableOfType(
        ancestorObject and ancestorObject._type or types.Unknown, 
        {
            hitTime = workspace:GetServerTimeNow();
            roughCollisionCFrame = hitBoxCFrame:Lerp(part.CFrame, .5);
            part = part;
            model = model;
            object = ancestorObject;
            activateCallParams=detectionParams;
        }
    );
end;

function HitBox.render(cframe:CFrame, size:Vector3, duration:number?)
    local part = Instance.new("Part");
    part.CFrame = cframe;
    part.Size = size;
    part.Anchored = true;
    part.CanCollide = false;
    part.CanQuery = false;
    part.CanTouch = false;
    part.Transparency = .5;
    part.BrickColor = BrickColor.Red();
    part.Material = Enum.Material.Neon;
    part.Parent = workspace;
    Debris:AddItem(part, duration or .5);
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
    hitTime:number;
    roughCollisionCFrame:CFrame;
    part:BasePart;
    model: Model;
    object: {any};
    activateCallParams:{any}?;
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
