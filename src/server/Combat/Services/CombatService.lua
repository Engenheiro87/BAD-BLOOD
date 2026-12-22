local types = require("@Shared/Enums/types")
local CombatService = {};

function CombatService.getImpactType(impactData:impactData)

    local momentum = impactData.hitTime<=impactData.criticalEnd;
    return 
        if momentum then
            types.impactTypes.critical
        else
            types.impactTypes.normal;
    
end;

export type impactData = {
    hitTime:number;
    criticalEnd:number;
}

return CombatService;