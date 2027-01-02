local Players = game:GetService("Players")

local RagdollClientManager = require("@Controllers/MovementController/RagdollClientManager")
local ShiftLockSystem = require("@Controllers/MovementController/ShiftLockSystem")

local MovementController = {};
MovementController.__index = MovementController;

function MovementController.new() : MovementController_Instance
    local self = setmetatable({}, MovementController);
    
    self.constraints = {};
    self.usingConstraints = false;
    self.constraintUseId = 0;

    self.dependencies = {
        getConstraint = function(constraintName)
            return self:getConstraint(constraintName);
        end;
        getCharacterComponents = function()
            return self:_getCharacterComponents();
        end;
        getCurrentCharacter = function()
            return self:getCurrentCharacter();
        end;
    }

    self.connections = {};

    self.systems = {};

    self:_init();
    
    return self;
end;

function MovementController._init(self:MovementController_Instance) : ()

    self:_initConnections();
    
    self:spawnConstraints();
    
    self:_initSystems();
    
end;

function MovementController._initConnections(self:MovementController_Instance) : ()
    local connections = self.connections;
    connections["characterSwap"] = Players.LocalPlayer.CharacterAdded:Connect(function(newCharacter: Model)
        self:onCharacterAdded(newCharacter);
    end);
end;

function MovementController._initSystems(self:MovementController_Instance) : ()
    local systems = self.systems;
    systems["shiftLockSystem"] = ShiftLockSystem.new(
        self.dependencies
    );
    -- systems["ragdollClientManager"] = RagdollClientManager.new(
    --     self.dependencies
    -- );
end;

function MovementController.bumpConstraintUseId(self:MovementController_Instance) : ()
    local newId = self.constraintUseId + 1;

    self.constraintUseId = newId;

    return newId;
end;

function MovementController.getConstraint(self:MovementController_Instance, constraintName) : Constraint?
    return self.constraints[constraintName];
end;

function MovementController.isUsingConstraints(self:MovementController_Instance) : (boolean)
    return self.usingConstraints;
end;

function MovementController.setSystemsEnabled(self:MovementController_Instance, enabled) : ()
    local systems = self.systems;
    for _, system in systems do
        system:setSystemEnabled(enabled);
        if enabled and system:getFunctionEnabled() then
            system:reload();
        end;
    end;
end;

function MovementController.setUsingConstraints(self:MovementController_Instance, isUsing:boolean) : ()
    self:setSystemsEnabled(not isUsing);
    self.usingConstraints = isUsing;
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
    rootOrientation.Enabled = false;
    constraints["rootOrientation"] = rootOrientation;

    local rootPosition = Instance.new("AlignPosition");
    rootPosition.Enabled = false;
    rootPosition.Attachment0 = attachment0;
    rootPosition.ForceRelativeTo = Enum.ActuatorRelativeTo.Attachment0;
    rootPosition.Mode = Enum.PositionAlignmentMode.OneAttachment;
    rootPosition.Parent = rootPart;
    constraints["rootPosition"] = rootPosition;

    self.constraints = constraints;
end;
    
function MovementController.getSystem(self:MovementController_Instance, systemTag:string) : (any)
    return self.systems[systemTag];
end;

function MovementController.onCharacterAdded(self:MovementController_Instance, newCharacter:Model) : ()
	newCharacter:WaitForChild("HumanoidRootPart");
    self:_resetConstraints();

    self:setUsingConstraints(false);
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

function MovementController.getCurrentCharacter(self:MovementController_Instance) : (Model?)
    return Players.LocalPlayer.Character;
end;

function MovementController.getSignalFromSystem(self:MovementController_Instance, systemName, signalName)
	local system = self:getSystem(systemName);
	return system and system[signalName];
end;

function MovementController.freezeCharacter(
    self:MovementController_Instance,
    endServerTime,
    overrideCFrame:CFrame?
) : ()

    local delta = 
        endServerTime and endServerTime - workspace:GetServerTimeNow();

    if delta and delta<=0 then
        return;
    end;
    
    local humanoid, rootPart = self:_getCharacterComponents();

    if not rootPart or not humanoid then
        return;
    end;

    local rootOrientation:AlignOrientation, rootPosition:AlignPosition = 
        self:getConstraint("rootOrientation"),
        self:getConstraint("rootPosition");

    local attachment0 = 
        self:getConstraint("attachment0");
    
    if not attachment0 then
        warn("[MOVEMENT CONTROLLER]: Missing attachment0 instance");
        return;
    end;
    if not rootOrientation then
        warn("[MOVEMENT CONTROLLER]: Missing rootOrientation instance");
        return;
    end;
    if not rootPosition then
        warn("[MOVEMENT CONTROLLER]: Missing rootPosition instance");
        return;
    end;

    local myUseId = self:bumpConstraintUseId();
    self:setUsingConstraints(true);
    local oldJumpState = humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping);
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false);
    rootOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment;
    rootOrientation.Attachment0 = attachment0;
    rootOrientation.AlignType = Enum.AlignType.PrimaryAxisParallel;
    rootOrientation.RigidityEnabled = true;
    rootOrientation.CFrame = overrideCFrame or rootPart.CFrame;
    rootOrientation.Enabled = true;

    rootPosition.Enabled = true;
    rootPosition.Attachment0 = attachment0;
    rootPosition.ForceRelativeTo = Enum.ActuatorRelativeTo.Attachment0;
    rootPosition.Position = 
        overrideCFrame and overrideCFrame.Position or 
        rootPart.Position;
    rootPosition.RigidityEnabled = true;
    rootPosition.Parent = rootPart;

    task.delay(delta, function()
        if self.constraintUseId ~= myUseId then
            return;
        end;
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, oldJumpState);
        rootPosition.Enabled = false;
        rootOrientation.Enabled = false;
        self:setUsingConstraints(false);
    end);
    
end;

-- SHIFT LOCK SPECIFIC API
function MovementController.toggleShiftLock(self:MovementController_Instance) : ()
    self:getSystem("shiftLockSystem"):toggleShiftLock();
end;
function MovementController:getShiftLockEnabled()
	return self:getSystem("shiftLockSystem"):getFunctionEnabled();
end;
function MovementController.setRagdollEnabled(self:MovementController_Instance, enabled:boolean, locked, duration) : ()
    local ragdollSystem = self:getSystem("ragdollClientManager");
    return ragdollSystem and
        ragdollSystem:ragdoll(enabled, locked, duration);
end;
--

type MovementController_fields = {
    constraints:{[string]:Constraint};
    usingConstraints:boolean;
    dependencies:{[string]:any};
    connections:{[string]:RBXScriptConnection};
    systems:{[string]:any};
    constraintUseId:any;
};

export type MovementController_Instance = MovementController_fields &
typeof(MovementController);

return MovementController
