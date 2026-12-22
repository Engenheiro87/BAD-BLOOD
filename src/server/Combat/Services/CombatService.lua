local StarterPlayer = game:GetService("StarterPlayer")
local types = require("@Shared/Enums/types")
local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
local CombatService = {
    DEFAULT_SPEED = StarterPlayer.CharacterWalkSpeed;
};

function CombatService.getImpactType(impactData:impactData)

    local momentum = impactData.hitTime<=impactData.criticalEnd;
    return 
        if momentum then
            types.impactTypes.critical
        else
            types.impactTypes.normal;
    
end;

function CombatService.applyBalanceSpeed(
        fighter, 
        actionVersion:number, 
        moveId:any
    )

    local moveData = MoveLibrary.MoveData[moveId];
    local speedDecrease = moveData.walkSpeedDecrease;
    local humanoid = fighter:get_humanoid()::Humanoid?;
    
    if not humanoid or 
        not speedDecrease or 
        fighter:getActionVersion()~=actionVersion then
        return;
    end;

    fighter:setWalkSpeed((1-speedDecrease)*CombatService.DEFAULT_SPEED);
    
    task.delay(
        moveData.windUpTime+
        (moveData.damageWindowDuration or moveData.blockWindowDuration) +
        moveData.recoilTime,
        function()
            if not humanoid or fighter:getActionVersion()~=actionVersion then
                return;
            end;
            fighter:setWalkSpeed(CombatService.DEFAULT_SPEED);
        end
    );
    
end;

export type impactData = {
    hitTime:number;
    criticalEnd:number;
}

return CombatService;