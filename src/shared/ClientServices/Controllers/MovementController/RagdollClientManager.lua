local RagdollService = require("@Shared/Systems/RagdollService")
local RagdollClientManager = {};
RagdollClientManager.__index = RagdollClientManager;

function RagdollClientManager.new(dependencies) : RagdollClientManager_Instance
	local self = setmetatable({}, RagdollClientManager);
	
	self.dependencies = dependencies;
	self.systemEnabled = true;
	self.ragdollVersion = 0;

	self:_init();
	
	return self;
end;

function RagdollClientManager._init(self:RagdollClientManager_Instance) : ()
	self:createRig();
end;

-- managed by movement controller
function RagdollClientManager.setSystemEnabled(self:RagdollClientManager_Instance, enabled) : ()
	self.systemEnabled = enabled;
end;

function RagdollClientManager.getFunctionEnabled(self:RagdollClientManager_Instance) : (boolean)
	local currentCharacter = self.dependencies.getCurrentCharacter();
	local myRig =
		currentCharacter and
		RagdollService.getRig(currentCharacter);
	return myRig and
		myRig.enabled;
end;

function RagdollClientManager.reload(self:RagdollClientManager_Instance) : ()
	
end;
--
function RagdollClientManager.bumpRagdollVersion(self:RagdollClientManager_Instance) : (number)
	local newVersion = self.ragdollVersion+1;
	self.ragdollVersion = newVersion;
	return newVersion;
end;

function RagdollClientManager.createRig(self:RagdollClientManager_Instance) : ()
	local currentCharacter:Model = self.dependencies.getCurrentCharacter();
	local ancestryConnection;
	local myRig = RagdollService.createRagdoll(currentCharacter);
	ancestryConnection = currentCharacter.AncestryChanged:Connect(function()
		if currentCharacter:FindFirstAncestorOfClass("DataModel") then
			return;
		end;
		print("character removed on the client. Destroying ragdoll.");
		ancestryConnection:Disconnect();
		RagdollService.removeRig(currentCharacter);
	end);
	return myRig;
end;

function RagdollClientManager.ragdoll(self:RagdollClientManager_Instance, enabled:boolean, lock:boolean?, duration:number?) : ()
	local currentCharacter = self.dependencies.getCurrentCharacter();
	if not currentCharacter then
		return;
	end;

	local myVersion = self:bumpRagdollVersion();

	local myRagdoll = RagdollService.getRig(currentCharacter);
	if not myRagdoll then
		myRagdoll = self:createRig();
	end;

	RagdollService.setRagdollEnabled(myRagdoll, enabled, lock);

	local function switch()
		if self.ragdollVersion ~= myVersion then
			return;
		end;
		RagdollService.setRagdollEnabled(myRagdoll, not enabled, lock);
	end;

	if duration then	
		task.delay(duration, switch);
	end;

	return switch;
end;

type RagdollClientManager_fields = {
	dependencies:{[string]:any};
	ragdollEnabled:boolean;
	systemEnabled:boolean;
	ragdollVersion:number;
};

export type RagdollClientManager_Instance = RagdollClientManager_fields &
typeof(RagdollClientManager);

return RagdollClientManager