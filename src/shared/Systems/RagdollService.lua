const RAGDOLL_RELEASED = false;
local RagdollService = {
	RAGDOLL_RELEASED = RAGDOLL_RELEASED;
	activeRigs = {}::{[Model]:ragdollStruct};
};

local JOINT_SPECS: { { name: string, limitsEnabled: boolean, upperAngle: number?, twistLimits: boolean?, twistUpper: number?, twistLower: number? } } = {
	["Neck"] = { limitsEnabled = true, upperAngle = 45, twistLimits = true, twistUpper = 40, twistLower = -40 },
	["Left Shoulder"] = { limitsEnabled = true, upperAngle = 85 },
	["Right Shoulder"] = { limitsEnabled = true, upperAngle = 85 },
	["Left Hip"] = { limitsEnabled = true, upperAngle = 65 },
	["Right Hip"] = { limitsEnabled = true, upperAngle = 65 },
}

export type ragdollStruct = {
	enabled:boolean;
	destroyed:boolean;
	locked:boolean;
	humanoid:Humanoid;
	ballSockets:{BallSocketConstraint};
	attachments:{Attachment};
	origCollide:{[BasePart]:boolean};
	motors:{Motor6D};
	noColliders:{NoCollisionConstraint};
};

function RagdollService.applySocketProps(socket:BallSocketConstraint, props)
	socket.LimitsEnabled = props.limitsEnabled;
	socket.UpperAngle = props.upperAngle;
	socket.TwistLimitsEnabled = props.twistLimits;
	socket.TwistUpperAngle = props.twistUpper or socket.TwistUpperAngle;
	socket.TwistLowerAngle = props.twistLower or socket.TwistLowerAngle;
end

function RagdollService.createRagdoll(model:Model)

	local humanoid:Humanoid? = model:FindFirstChildOfClass("Humanoid");

	if not humanoid then
		warn("[RAGDOLL SERVICE]: Model is missing humanoid");
		return;
	end;

	local ragdoll = RagdollService.createRagdollStruct(humanoid);

	for _, motor:Motor6D in model:GetDescendants() do

		if not motor:IsA("Motor6D") or 
			motor.Name == "RootJoint"
		then
			continue;
		end;

		local attachment0 = Instance.new("Attachment");
		local attachment1 = Instance.new("Attachment");
		local socket = Instance.new("BallSocketConstraint");
		local noCollider = Instance.new("NoCollisionConstraint");

		socket.Enabled = false;
		noCollider.Enabled = false;
		
		local props = JOINT_SPECS[motor.Name];
		if props then
			RagdollService.applySocketProps(socket, props);
		end;
		
		table.insert(ragdoll.motors, motor);
		table.insert(ragdoll.ballSockets, socket);
		table.insert(ragdoll.attachments, attachment0);
		table.insert(ragdoll.attachments, attachment1);
		table.insert(ragdoll.noColliders, noCollider);


		noCollider.Part0 = motor.Part0;
		noCollider.Part1 = motor.Part1;
		noCollider.Parent = motor.Part0;

		-- parenting the attachments
		attachment0.Parent = motor.Part0;
		attachment1.Parent = motor.Part1;

		-- setting their positions
		attachment0.CFrame = motor.C0;
		attachment1.CFrame = motor.C1;

		-- setting up the ball socket constraint
		socket.Attachment0 = attachment0;
		socket.Attachment1 = attachment1;
		socket.Parent = motor.Part0;

	end;

	RagdollService.activeRigs[model] = ragdoll;

	return ragdoll, function(enabled)
		RagdollService.setRagdollEnabled(ragdoll, enabled);
	end;

end;

function RagdollService.setRagdollEnabled(ragdoll:ragdollStruct, enabled:boolean, lock:boolean)
	if not RAGDOLL_RELEASED then
		return;
	end;
	if ragdoll.locked then
		return;
	end;
	ragdoll.locked = lock;
	local humanoid = ragdoll.humanoid;
	local motors = ragdoll.motors;
	local ballConstraints = ragdoll.ballSockets;
	local noColliders = ragdoll.noColliders;
	
	humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, not enabled);
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics, enabled);

	for _, motor in motors do
		motor.Enabled = not enabled;
	end;
	for _, t in {
		ballConstraints,
		noColliders
		} do
		for _, constraint in t do
			constraint.Enabled = enabled;
		end;
	end;
	humanoid:ChangeState(
		if enabled then
			Enum.HumanoidStateType.FallingDown
		else
			Enum.HumanoidStateType.GettingUp
	);
end;

function RagdollService.getRig(model):ragdollStruct
	return RagdollService.activeRigs[model];
end;

function RagdollService.removeRig(model, skipDisable:boolean?)
	local rig = RagdollService.getRig(model);
	if rig then
		if not skipDisable then
			RagdollService.setRagdollEnabled(rig, false);
		end;
		RagdollService.destroyRig(rig);
	end;
	RagdollService.activeRigs[model] = nil;
end

function RagdollService.destroyRig(ragdoll:ragdollStruct)
	if ragdoll.destroyed then
		return;
	end;
	ragdoll.destroyed = true;
	for _, t in {
		ragdoll.attachments,
		ragdoll.ballSockets,
		ragdoll.noColliders,
		} do
		for _, inst:Instance in t do
			inst:Destroy();
		end
	end;
	for _, t in {
		ragdoll.motors,
		} do
		for _, inst:Instance in t do
			inst.Enabled = true;
		end;
	end;
end;

function RagdollService.createRagdollStruct(humanoid)
	return {
		enabled = false;
		destroyed = false;
		locked = false;
		humanoid = humanoid;
		ballSockets = {};
		origCollide = {};
		motors = {};
		noColliders = {};
		attachments = {};
		setEnabled = function(self)

		end
	}::ragdollStruct;
end

return RagdollService;
