local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Signal = require("@Packages/_Index/sleitnick_comm@1.0.1/Signal")
local TweenBased = require("@UI/Libraries/Animations/TweenBased")
local MovementController = {};
MovementController.__index = MovementController;

const shiftLockAttributeTag = "shiftLockEnabled";
const defaultHumanoidOffset = Vector3.zero;
const shoulderHumanoidOffset = Vector3.new(1.75, 0, 0);
const RENDER_NAME = "MovementShiftLock";

function MovementController.new(dependencies) : MovementController_Instance
    local self = setmetatable({}, MovementController);
    
    self.dependencies = dependencies;
    self.animations = {};
    self.shiftLockCooldown = 0;
    self.onShiftLockChanged = Signal.new();

    self:_init();
    
    return self;
end;

function MovementController._init(self:MovementController_Instance) : ()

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

function MovementController.setShiftLockEnabled(self:MovementController_Instance, enabled:boolean) : ()
    if self:isShiftLockOnCooldown() then
        return;
    end;

    local animations = self.animations;
    local character = self:getCurrentCharacter();
    if not character then
        return;
    end;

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

    if enabled then
        self:bindStep();
    else
        self:unbindStep();
    end;
    
    character:SetAttribute(shiftLockAttributeTag, enabled);
    self.onShiftLockChanged:Fire(enabled);
    self.shiftLockCooldown = tick()+.5;
end;

function MovementController.unbindStep(self:MovementController_Instance) : ()
    RunService:UnbindFromRenderStep(RENDER_NAME);
end;

function MovementController.bindStep(self:MovementController_Instance) : ()
    local humanoid, rootPart = self:_getCharacterComponents();
    if not humanoid or (not rootPart) then
        return;
    end;
    RunService:BindToRenderStep(
        RENDER_NAME,
        Enum.RenderPriority.Character.Value + 1,
        function()
    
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
    
            rootPart.CFrame = CFrame.lookAt(
                rootPart.Position,
                rootPart.Position + horizontalDirection
            )
    
        end
    )
end;

function MovementController.getCurrentCharacter(self:MovementController_Instance) : (Model?)
    return Players.LocalPlayer.Character;
end;

function MovementController.getShiftLockEnabled(self:MovementController_Instance) : (boolean)
    local character = self:getCurrentCharacter();
    if not character then
        return false;
    end;

    return character:GetAttribute(shiftLockAttributeTag) or false;
end;

function MovementController.toggleShiftLock(self:MovementController_Instance) : ()
    self:setShiftLockEnabled(
        not self:getShiftLockEnabled()
    );
end;

type MovementController_fields = {
    dependencies:{[string]:any};
    shiftLockEnabled:boolean;
    animations:{[string]:(any)->()};
    shiftLockCooldown:number;
    onShiftLockChanged:any;
};

export type MovementController_Instance = MovementController_fields &
typeof(MovementController);

return MovementController
