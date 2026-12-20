local CameraHandler = require("@ClientServices/Modules/Handlers/CameraHandler")
local types = require("@Shared/Enums/types")
local CamShakePresets = require("@Shared/Libraries/CamShakePresets")
local EffectsHandler = {};
local self = EffectsHandler;

ROUTER = {
    [types.EffectTypes.Impact] = self.onStrikeImpact;
};

function EffectsHandler.routeToEffect(effectType, params)
    local method = ROUTER[effectType];
    if not method then
        return;
    end;
    method(params);
end;

function EffectsHandler.onStrikeImpact(params:impactParams)

    CameraHandler.shakeWithPreset(
        CamShakePresets.SmallImpact()
    );
    
end;

type impactParams = {
    impactCFrame:CFrame;
    impactForce:number?;
    attackerId:string?;
    victimId:string?;
}

return EffectsHandler;
