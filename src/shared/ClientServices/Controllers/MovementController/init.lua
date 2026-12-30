local Players = game:GetService("Players")

local ShiftLockSystem = require("@Controllers/MovementController/ShiftLockSystem")

local MovementController = {};
MovementController.__index = MovementController;

function MovementController.new() : MovementController_Instance
    local self = setmetatable({}, MovementController);
    
    self.constraints = {};
    self.usingConstraints = false;

    self.dependencies = {
        getConstraint = function(constraintName)
            return self:getConstraint(constraintName);
        end;
        getCharacterComponents = function()
            return self:_getCharacterComponents();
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
    rootPosition.Parent = rootPart;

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

-- SHIFT LOCK SPECIFIC API
function MovementController.toggleShiftLock(self:MovementController_Instance) : ()
    self:getSystem("shiftLockSystem"):toggleShiftLock();
end;
function MovementController:getShiftLockEnabled()
	return self:getSystem("shiftLockSystem"):getFunctionEnabled();
end;
--

type MovementController_fields = {
    constraints:{[string]:Constraint};
    usingConstraints:boolean;
    dependencies:{[string]:any};
    connections:{[string]:RBXScriptConnection};
    systems:{[string]:any};
};

export type MovementController_Instance = MovementController_fields &
typeof(MovementController);

return MovementController
