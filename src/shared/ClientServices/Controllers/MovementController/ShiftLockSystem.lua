local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Signal = require("@Packages/_Index/sleitnick_comm@1.0.1/Signal")
local TweenBased = require("@UI/Libraries/Animations/TweenBased")
local ShiftLockSystem = {};
ShiftLockSystem.__index = ShiftLockSystem;

const defaultHumanoidOffset = Vector3.zero;
const shoulderHumanoidOffset = Vector3.new(0, 0, 0);
const RENDER_NAME = "MovementShiftLock";

function ShiftLockSystem.new(dependencies) : ShiftLockSystem_Instance
    local self = setmetatable({}, ShiftLockSystem);

    self.systemEnabled = true;
    self.dependencies = dependencies;
    self.animations = {};
    self.shiftLockCooldown = 0;
    self.shiftLockEnabled = false;
    
    self.onShiftLockChanged = Signal.new();

    self.connections = {};

    self:_init();
    
    return self;
end;

function ShiftLockSystem._init(self:ShiftLockSystem_Instance) : ()

    local animations = self.animations;
    animations.shoulderAnimation = function(humanoid, newValue)
        TweenBased._sine(
            humanoid, 
            "CameraOffset",
            defaultHumanoidOffset,
            .3
        )(newValue);
    end;

end;

-- controlled by its manager (movement controller)
function ShiftLockSystem.getSystemEnabled(self) : (boolean)
    return self.systemEnabled;
end;

function ShiftLockSystem.setSystemEnabled(self:ShiftLockSystem_Instance, enabled) : ()
    self.systemEnabled = enabled;
end;
--

-- controlled by itself
function ShiftLockSystem.getFunctionEnabled(self:ShiftLockSystem_Instance) : ()
    return self.shiftLockEnabled;
end;

function ShiftLockSystem._reloadConstraints(self:ShiftLockSystem_Instance) : ()
    local dependencies = self.dependencies;
    local attachment0 = dependencies.getConstraint("attachment0");
    local rootOrientation = dependencies.getConstraint("rootOrientation");
    local rootPosition = dependencies.getConstraint("rootPosition");
    if rootOrientation then
        rootOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment;
        rootOrientation.Attachment0 = attachment0;
        rootOrientation.RigidityEnabled = false;
        rootOrientation.Responsiveness = 40;
        rootOrientation.AlignType = Enum.AlignType.PrimaryAxisParallel;
        rootOrientation.Enabled = self:getShiftLockEnabled();
    end;
    if rootPosition then
        rootPosition.Enabled = false;
    end;
end;
    
function ShiftLockSystem.reload(self:ShiftLockSystem_Instance) : ()
    self:_reloadConstraints();
    self:applyShiftLock(self:getShiftLockEnabled())
end;

function ShiftLockSystem.isShiftLockOnCooldown(self:ShiftLockSystem_Instance) : (boolean)
    return self.shiftLockCooldown >= tick()
end;

function ShiftLockSystem.applyShiftLock(self:ShiftLockSystem_Instance, enabled) : ()

    local animations = self.animations;

    local humanoid, rootPart = self.dependencies.getCharacterComponents();
    if not humanoid or (not rootPart) then
        return;
    end;

    humanoid.AutoRotate = not enabled;
    animations.shoulderAnimation(
	    humanoid,
        if enabled then
		    shoulderHumanoidOffset
        else
		    defaultHumanoidOffset
    );
    if UserInputService.MouseEnabled then
        UserInputService.MouseBehavior = 
            if enabled then    
                Enum.MouseBehavior.LockCenter
            else
                Enum.MouseBehavior.Default;
    end;

    if self.shiftLockEnabled ~= enabled then
        if enabled then
            self:bindStep();
        else
            self:unbindStep();
        end;
    end;
    local rootOrientation = self.dependencies.getConstraint("rootOrientation");
    if rootOrientation then
        rootOrientation.Enabled = enabled;
    end;
    
end;

function ShiftLockSystem.setShiftLockEnabled(self:ShiftLockSystem_Instance, enabled:boolean) : ()
    if self:isShiftLockOnCooldown() or (not self:getSystemEnabled()) then
        return;
    end;

    self:applyShiftLock(enabled);
    self.shiftLockEnabled = enabled;
    self.onShiftLockChanged:Fire(enabled);
    self.shiftLockCooldown = tick()+.5;    
end;

function ShiftLockSystem.unbindStep(self:ShiftLockSystem_Instance) : ()
    RunService:UnbindFromRenderStep(RENDER_NAME);
end;

function ShiftLockSystem.bindStep(self:ShiftLockSystem_Instance) : ()
    RunService:BindToRenderStep(
        RENDER_NAME,
        Enum.RenderPriority.Character.Value + 1,
        function()
            if not self:getSystemEnabled() then
                return;
            end;
            local humanoid, rootPart = self.dependencies.getCharacterComponents();
            if not humanoid or (not rootPart) then
                return;
            end;
    
            if not self:getShiftLockEnabled() or not rootPart.Parent then
                return
            end
    
            local camera = workspace.CurrentCamera
            if not camera then
                return
            end
    
            local lookVector = camera.CFrame.LookVector
    
            -- Ignore vertical camera rotation.
            local horizontalDirection = Vector3.new(
                lookVector.X,
                0,
                lookVector.Z
            )
    
            if horizontalDirection.Magnitude < 0.001 then
                return
            end

            local constraint = self.dependencies.getConstraint("rootOrientation");
            
            if constraint then
                constraint.CFrame = CFrame.lookAt(
                    rootPart.Position,
                    rootPart.Position + horizontalDirection
                );
            end;
    
        end
    )
end;

function ShiftLockSystem.getShiftLockEnabled(self:ShiftLockSystem_Instance) : (boolean)
    return self.shiftLockEnabled;
end;

function ShiftLockSystem.toggleShiftLock(self:ShiftLockSystem_Instance) : ()
    self:setShiftLockEnabled(
        not self:getShiftLockEnabled()
    );
end;

type ShiftLockSystem_fields = {
    connections:{[any]:RBXScriptConnection};
    dependencies:{[string]:any};
    shiftLockEnabled:boolean;
    animations:{[string]:(any)->()};
    shiftLockCooldown:number;
    onShiftLockChanged:any;
};

export type ShiftLockSystem_Instance = ShiftLockSystem_fields &
typeof(ShiftLockSystem);

return ShiftLockSystem
