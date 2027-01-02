local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local RagdollData = require("@Shared/Systems/RagdollService/RagdollData");

const isServer = RunService:IsServer();
const isClient = RunService:IsClient();

local RagdollService = {
	rigs = {};
	localRagdolled = isClient or nil;
};

const remoteName = "RagdollClientRemote";
local remote:RemoteEvent? = script:FindFirstChild(remoteName);


if isServer and not remote then
	remote = Instance.new("RemoteEvent");
	remote.Name = remoteName;
	remote.Parent = script;
elseif isClient then
	if not remote then
		remote = script:WaitForChild(remoteName, 10);
	end;
	remote.OnClientEvent:Connect(function(struct:rigStruct, enabled:boolean)
		if struct.model == Players.LocalPlayer.Character then
			RagdollService.localRagdolled = enabled;
		end;
		RagdollService._applyRagdoll(struct, enabled);
	end);
end;

export type rigStruct = {
	model:Model;
	ragdollEnabled:boolean;
	isLocked:boolean;
	instances:{
		limbs:{Part};
		motors:{Motor6D};
		joints:{BallSocketConstraint};
		noCollision:{NoCollisionConstraint};
		collisionParts:{Part};
		attachments:{Attachment};
	};
};

-- API
function RagdollService.setRagdoll(model:Model, enabled:boolean, applyImpulse:boolean?, lock:boolean?)

	local player = Players:GetPlayerFromCharacter(model);
	local rootPart:BasePart = model:FindFirstChild("HumanoidRootPart");
	local rig = RagdollService._getOrCreateRig(model);

	if rig.isLocked then
		return;
	end;
	rig.isLocked = lock;
	
	if rig.ragdollEnabled == enabled then
		return;
	end;

	if player and isServer then
		model.PrimaryPart:SetNetworkOwner(player);
		remote:FireAllClients(rig, enabled);
	else
		if isServer then
			model.PrimaryPart:SetNetworkOwner(nil);
		end;
		RagdollService._applyRagdoll(rig, enabled);
	end
	rig.ragdollEnabled = enabled;

	if enabled and rootPart and applyImpulse then
		rootPart:ApplyImpulse(rootPart.CFrame.LookVector*300);
	end;

end;
--

-- module exclusive
function RagdollService._applyRagdoll(rig:rigStruct, enabled:boolean)

	local model = rig.model;
	local human:Humanoid = model and model:FindFirstChildOfClass("Humanoid");

	if not human then
		return false;
	end;
	RagdollService._setCollidersEnabled(rig, enabled);

	if human then
		human.RequiresNeck = not enabled;
		human:SetStateEnabled(Enum.HumanoidStateType.GettingUp, not enabled);
		human:ChangeState(
			if enabled then
				Enum.HumanoidStateType.Physics
				else
				Enum.HumanoidStateType.GettingUp
		);
	end

	for _, motor in rig.instances.motors do
		motor.Enabled = not enabled;
	end;
	for _, joint in rig.instances.joints do
		joint.Enabled = enabled;
	end;

	return;

end
function RagdollService._getOrCreateRig(model:Model) : rigStruct

	local rig = RagdollService.rigs[model];
	if not rig then
		rig = RagdollService._createRig(model);
		RagdollService.rigs[model] = rig;
	end;

	return rig;
end;

function RagdollService._createRig(model) : rigStruct

	local struct = RagdollService._createRigStruct(model);

	RagdollService._watchModel(model);
	RagdollService._buildJoints(model, struct);

	return struct;

end;

function RagdollService._buildJoints(model:Model, struct:rigStruct)

	local torso = model:FindFirstChild("Torso");
	local rootPart = model:FindFirstChild("HumanoidRootPart");
	local motors = struct.instances.motors;
	local joints = struct.instances.joints;
	local attachments = struct.instances.attachments;
	local limbs = struct.instances.limbs;
	local noCollisionConstraints = struct.instances.noCollision;
	local collisionParts = struct.instances.collisionParts;

	if not rootPart then
		return false;
	end;

	for _, child in model:GetChildren() do

		if not child:IsA("BasePart") or
			child.Name:find("Torso") or 
			child.Name:find("Root") then
			continue;
		end;

		local offset = RagdollData.offsets[child.Name];
		if not offset then
			continue;
		end;

		local at0, at1 = Instance.new("Attachment"), Instance.new("Attachment");
		local joint:BallSocketConstraint = RagdollData.templates.ballSocketTemplate[child.Name]:Clone();

		joint.Name = "RAGDOLL_JOINT";

		at0.Parent = child;
		at1.Parent = rootPart;
		joint.Parent = child;

		at0.CFrame = offset.CFrame[2];
		at1.CFrame = offset.CFrame[1];

		joint.Attachment0 = at0;
		joint.Attachment1 = at1;

		table.insert(limbs, child);
		table.insert(attachments, at0);
		table.insert(attachments, at1);
		table.insert(joints, joint);
		table.insert(noCollisionConstraints, RagdollService._buildNoCollisionConstraints(child, torso));
		table.insert(collisionParts, RagdollService._buildCollisionPart(child));

		child.Massless = true;

	end;

	for _, desc in model:GetDescendants() do
		if not desc:IsA("Motor6D") or
			desc.Name:find("Root") then
			continue;
		end;
		table.insert(motors, desc);
	end

	return;

end;

function RagdollService._buildCollisionPart(limb:Part)

	local part, weld = Instance.new("Part"), Instance.new("Weld");
	part.Name = "RagdollCollisionPart";
	part.Size = Vector3.one;
	part.Transparency = 1;
	part.CanCollide = false;
	part.CanQuery = false;
	part.CanTouch = false;

	weld.Part0 = part;
	weld.Part1 = limb;
	weld.Enabled = true;

	weld.Parent = limb;
	part.Parent = limb;

	return part;

end


function RagdollService._buildNoCollisionConstraints(limb:Part, target)

	local constraint = Instance.new("NoCollisionConstraint");
	constraint.Part0 = limb;
	constraint.Part1 = target;
	constraint.Parent = limb;

	return constraint;

end

function RagdollService._watchModel(model)
	local ancestryConnection;
	ancestryConnection = model.AncestryChanged:Connect(function()
		if model:FindFirstAncestorOfClass("DataModel") then
			return;
		end;
		ancestryConnection:Disconnect();
		RagdollService.rigs[model] = nil;
	end);
end;

function RagdollService._createRigStruct(model:Model)

	return {
		model = model;
		ragdollEnabled = false;
		isLocked = false;
		instances = {
			limbs = {};
			motors = {};
			joints = {};
			noCollision = {};
			attachments = {};
			collisionParts = {};
		}			
	}::rigStruct

end

-- helpers
function RagdollService._setCollidersEnabled(rig:rigStruct, enabled:boolean)
	local noCollision = rig.instances.noCollision;
	local collisionParts = rig.instances.collisionParts;
	local limbs = rig.instances.limbs;

	for _, part in collisionParts do
		part.CanCollide = enabled;
	end;

	for _, limb in limbs do
		limb.Massless = enabled;
		limb.CanCollide = not enabled;
	end;

	for _, constraint in noCollision do
		constraint.Enabled = enabled;
	end;
end;
--

return RagdollService;
