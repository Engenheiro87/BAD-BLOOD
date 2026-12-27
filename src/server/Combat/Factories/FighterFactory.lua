local Fighter = require("@CombatApp/Classes/Fighter")
local Physics = require("@CoreApp/Services/Physics");
local HitBox = require("@CombatApp/Classes/HitBox")
local CombatService = require("@CombatApp/Services/CombatService")
local PlayerObject = require("@PlayersApp/Classes/PlayerObject")
local types = require("@Shared/Enums/types")
local FighterFactory = {
    DEFAULTS = {
        power = 15;
        resistance = 0;
    }
};

function FighterFactory.createFighter(model:Model, params:fighterParams) : Fighter.Fighter_Instance
    
    local newFighter = Fighter.new(
        model, 
        params.power or FighterFactory.DEFAULTS.power, 
        params.resistance or FighterFactory.DEFAULTS.resistance
    )::Fighter.Fighter_Instance;
    newFighter:setCollisionGroup(Physics.GROUP_NAMES.safeZone);
    FighterFactory.createHitBox(newFighter);
    
    newFighter.onDied:Connect(function()
        CombatService.onFighterDied(newFighter);
    end);

    return newFighter;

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
