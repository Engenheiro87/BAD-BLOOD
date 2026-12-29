local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Signal = require("@Packages/_Index/sleitnick_comm@1.0.1/Signal")
local TweenBased = require("@UI/Libraries/Animations/TweenBased")
local MovementController = {};
MovementController.__index = MovementController;

const defaultHumanoidOffset = Vector3.zero;
const shoulderHumanoidOffset = Vector3.new(0, 0, 0);
const RENDER_NAME = "MovementShiftLock";

function MovementController.new(dependencies) : MovementController_Instance
    local self = setmetatable({}, MovementController);
    
    self.dependencies = dependencies;
    self.animations = {};
    self.shiftLockCooldown = 0;
    self.shiftLockEnabled = false;
    
    self.onShiftLockChanged = Signal.new();

    self.constraints = {};

    self.connections = {};

    self:_init();
    
    return self;
end;

function MovementController._init(self:MovementController_Instance) : ()

    local connections = self.connections;
    
    connections["characterSwap"] = Players.LocalPlayer.CharacterAdded:Connect(function(newCharacter: Model)
        self:onCharacterAdded(newCharacter);
    end);

    local animations = self.animations;
    animations.shoulderAnimation = function(humanoid, newValue)
        TweenBased._sine(
            humanoid, 
            "CameraOffset",
            defaultHumanoidOffset,
            .3
        )(newValue);
    end;

    self:spawnConstraints();
    
end;

function MovementController._resetConstraints(self:MovementController_Instance) : ()
    for _, v in pairs(self.constraints) do
        if v.Parent ~= nil then
            v:Destroy();
        end;
    end;
    self:spawnConstraints();
end;

function MovementController.spawnConstraints(self:MovementController_Instance) : ()
    local constraints = {};
    
    local _, rootPart = self:_getCharacterComponents();

    if not rootPart then
        return;
    end;
    
    local attachment0 = Instance.new("Attachment");
    attachment0.Parent = rootPart;
    constraints["attachment0"] = attachment0;
    
    local rootOrientation = Instance.new("AlignOrientation");
    rootOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment;
    rootOrientation.Attachment0 = attachment0;
    rootOrientation.Responsiveness = 40;
    rootOrientation.AlignType = Enum.AlignType.PrimaryAxisParallel;
    rootOrientation.Parent = rootPart;
    rootOrientation.Enabled = self:getShiftLockEnabled();
    constraints["rootOrientation"] = rootOrientation;

    self.constraints = constraints;
end;
    

function MovementController.onCharacterAdded(self:MovementController_Instance, newCharacter:Model) : ()
	newCharacter:WaitForChild("HumanoidRootPart");
    self:_resetConstraints();
    self:applyShiftLock(self:getShiftLockEnabled());
end;

function MovementController.isShiftLockOnCooldown(self:MovementController_Instance) : (boolean)
    return self.shiftLockCooldown >= tick()
end;

function MovementController._getCharacterComponents(self:MovementController_Instance):(Humanoid?, BasePart?)

    local character = self:getCurrentCharacter();
    if not character then
        return;
    end;

    local humanoid = character:FindFirstChildOfClass("Humanoid");
    local rootPart = character:FindFirstChild("HumanoidRootPart");

    if not humanoid or not rootPart then
        return;
    end;

    return humanoid, rootPart;

end;

function MovementController.applyShiftLock(self:MovementController_Instance, enabled) : ()

    local animations = self.animations;

    local humanoid, rootPart = self:_getCharacterComponents();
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
    local rootOrientation = self.constraints["rootOrientation"];
    if rootOrientation then
        rootOrientation.Enabled = enabled;
    end;
    
end;

function MovementController.setShiftLockEnabled(self:MovementController_Instance, enabled:boolean) : ()
    if self:isShiftLockOnCooldown() then
        return;
    end;

    self:applyShiftLock(enabled);
    self.shiftLockEnabled = enabled;
    self.onShiftLockChanged:Fire(enabled);
    self.shiftLockCooldown = tick()+.5;    
end;

function MovementController.unbindStep(self:MovementController_Instance) : ()
    RunService:UnbindFromRenderStep(RENDER_NAME);
end;

function MovementController.bindStep(self:MovementController_Instance) : ()
    RunService:BindToRenderStep(
        RENDER_NAME,
        Enum.RenderPriority.Character.Value + 1,
        function()
            local humanoid, rootPart = self:_getCharacterComponents();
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

            local constraint = self.constraints["rootOrientation"];
            
            if constraint then
                constraint.CFrame = CFrame.lookAt(
                    rootPart.Position,
                    rootPart.Position + horizontalDirection
                );
            end;
    
        end
    )
end;

function MovementController.getCurrentCharacter(self:MovementController_Instance) : (Model?)
    return Players.LocalPlayer.Character;
end;

function MovementController.getShiftLockEnabled(self:MovementController_Instance) : (boolean)
    return self.shiftLockEnabled;
end;

function MovementController.toggleShiftLock(self:MovementController_Instance) : ()
    self:setShiftLockEnabled(
        not self:getShiftLockEnabled()
    );
end;

type MovementController_fields = {
    connections:{[any]:RBXScriptConnection};
    dependencies:{[string]:any};
    shiftLockEnabled:boolean;
    animations:{[string]:(any)->()};
    shiftLockCooldown:number;
    onShiftLockChanged:any;
    constraints:{[string]:Constraint}
};

export type MovementController_Instance = MovementController_fields &
typeof(MovementController);

return MovementController
