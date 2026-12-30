local Fighter = require("@CombatApp/Classes/Fighter")
local Physics = require("@CoreApp/Services/Physics");
local HitBox = require("@CombatApp/Classes/HitBox")
local CombatService = require("@CombatApp/Services/CombatService")
local RagdollService = require("@GameElementsApp/Services/RagdollService")
local PlayerObject = require("@PlayersApp/Classes/PlayerObject")
local types = require("@Shared/Enums/types")
local FighterFactory = {
    DEFAULTS = {
        power = 15;
        resistance = 0;
    }
};

const UNWANTED_HUMANOID_STATES = {
    Enum.HumanoidStateType.FallingDown;
    Enum.HumanoidStateType.Ragdoll;
};

function FighterFactory.createFighter(model:Model, params:fighterParams) : Fighter.Fighter_Instance
    
	if not model then
		warn("[FIGHTER FACTORY]: Attempt to create fighter without model");
		return;
	end;
    FighterFactory.prepareFighterModel(model);
    local connections = {};
    local newFighter = Fighter.new(
        model, 
        params.power or FighterFactory.DEFAULTS.power, 
        params.resistance or FighterFactory.DEFAULTS.resistance
    )::Fighter.Fighter_Instance;
    newFighter:setCollisionGroup(Physics.GROUP_NAMES.safeZone);
    FighterFactory.createHitBox(newFighter);
    
    connections["onDied"] = newFighter.onDied:Connect(function()
        local model = newFighter:get_model();
        local rig = model and RagdollService.getRig(model);
        if rig then
            RagdollService.setRagdollEnabled(rig, true, true);
        end;
        CombatService.onFighterDied(newFighter);
    end);
    connections["onDestroying"] = newFighter.onDestroying:Once(function(...: unknown)
        for _, connection in connections do
            connection:Disconnect();
        end;
        FighterFactory.onFighterDestroyed(newFighter);
    end);

    FighterFactory.postCreation(newFighter);

    return newFighter;

end;

function FighterFactory.onFighterDestroyed(fighter:Fighter.Fighter_Instance)

    local model = fighter:get_model();
    if not model then
        warn("[FIGHTER FACTORY]: Failed to retrieve fighter model to destroy ragdoll rig.");
        return;
    end;
    RagdollService.removeRig(model, true);

end;

function FighterFactory.postCreation(fighter:Fighter.Fighter_Instance)
    local model = fighter:get_model();

    if model then
        RagdollService.createRagdoll(model);
    end;
end;

function FighterFactory.prepareFighterModel(model:Model)

    local healthScript = model:FindFirstChild("Health");
    local humanoid = model:FindFirstChildOfClass("Humanoid");
    if healthScript then
        healthScript:Destroy();
    end;

    -- TODO: review this when implementing ragdoll
    if humanoid then
        for _, state in UNWANTED_HUMANOID_STATES do
            humanoid:SetStateEnabled(state, false);
        end;
    end;
    
end;

function FighterFactory.createHitBox(fighter:Fighter.Fighter_Instance)
    
    local fighterRoot = fighter:get_root();
    
    local overlapParams = OverlapParams.new();
    overlapParams.FilterDescendantsInstances = {fighter:get_model()};
    overlapParams.FilterType = Enum.RaycastFilterType.Exclude;

    local newHitBox = HitBox.new({
        reference = fighterRoot;
        offset = CFrame.new();
        size = Vector3.zero;
        overlapParams = overlapParams;
    }):setConnection(types.Fighter, CombatService.onFighterHit);
    
    fighter:addHitBox(newHitBox);
    
end;

export type fighterParams = {
    player:PlayerObject.PlayerObject_Instance?;
    power:number?;
    resistance:number?;
}

return FighterFactory;
