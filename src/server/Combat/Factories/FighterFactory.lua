local Fighter = require("@CombatApp/Classes/Fighter")
local HitBox = require("@CombatApp/Classes/HitBox")
local PlayerObject = require("@PlayersApp/Classes/PlayerObject")
local types = require("@Shared/Enums/types")
local Constraints = require("@Shared/Libraries/Constraints")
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
    );
    FighterFactory.createHitBoxes(newFighter);

    return newFighter;

end;

function FighterFactory.createHitBoxes(fighter:Fighter.Fighter_Instance)
    
    local fighterRoot = fighter:get_root();
    
    local charSize = fighter:getSize();
    local charWidth = charSize.X;

    local smallRange = Constraints.ATTACK_RANGES.smallRange;
    local mediumRange = Constraints.ATTACK_RANGES.mediumRange;
    local longRange = Constraints.ATTACK_RANGES.longRange;

    local overlapParams = OverlapParams.new();
    overlapParams.FilterDescendantsInstances = {fighter:get_model()};
    overlapParams.FilterType = Enum.RaycastFilterType.Exclude;
    
    local punchHB = HitBox.new({
        reference = fighterRoot;
        offset = CFrame.new(0, .5, -smallRange/2);
        size = Vector3.new(charWidth, 2, smallRange);
        overlapParams = overlapParams;
    }):setConnection(types.Fighter, FighterFactory.onFighterHit);

    local lowKickHB = HitBox.new({
        reference = fighterRoot;
        offset = CFrame.new(0, -1, -mediumRange/2);
        size = Vector3.new(charWidth, 2, mediumRange);
        overlapParams = overlapParams;
    }):setConnection(types.Fighter, FighterFactory.onFighterHit);

    local highKickHB = HitBox.new({
        reference = fighterRoot;
        offset = CFrame.new(0, 1, -longRange/2);
        size = Vector3.new(charWidth, 2.3, longRange);
        overlapParams = overlapParams;
    }):setConnection(types.Fighter, FighterFactory.onFighterHit);

    fighter:addHitBox(types.HITBOX_TYPES.punchHB, punchHB);
    fighter:addHitBox(types.HITBOX_TYPES.lowKickHB, lowKickHB);
    fighter:addHitBox(types.HITBOX_TYPES.highKickHB, highKickHB);
    
end;

function FighterFactory.onFighterHit(hitboxCallbackParams:HitBox.callbackParams)
    local headshotDamage = Constraints.MULTIPLIERS.HEADSHOT_DAMAGE;
    local part = hitboxCallbackParams.part;
    local otherFighter = hitboxCallbackParams.object;
    local activateCallParams = hitboxCallbackParams.activateCallParams;
    if not otherFighter then
        return;
    end;
    if not activateCallParams then
        warn("no activate call parameters received during damage application. hitboxCallbackParams =", hitboxCallbackParams);
        return;
    end;
    otherFighter:take_damage(
        activateCallParams.damage*(part and part.Name == "Head" and headshotDamage or 1)
    );
end;

export type fighterParams = {
    player:PlayerObject.PlayerObject_Instance?;
    power:number?;
    resistance:number?;
}

return FighterFactory;
