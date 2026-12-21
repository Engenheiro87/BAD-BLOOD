local CameraHandler = require("@ClientServices/Modules/Handlers/CameraHandler")
local HapticsHandler = require("@ClientServices/Modules/Handlers/HapticsHandler")
local SoundHandler = require("@ClientServices/Modules/Handlers/SoundHandler")
local types = require("@Shared/Enums/types")
local CamShakePresets = require("@Shared/Libraries/CamShakePresets")
local SoundLibrary = require("@Shared/Libraries/SoundLibrary")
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

    local empty = self.spawnEmpty({
        cframe = params.impactCFrame
    });
    local impactSound, clearUp = SoundHandler.getSound(
        SoundLibrary.Combat.impact,
        {
            Parent = empty;
            Volume = 1;
            PlaybackSpeed = function()
                return 1+math.random(-10, 10)/100;
            end;
        }
    );
    impactSound:Play();
    CameraHandler.shakeWithPreset(
        CamShakePresets.SmallImpact()
    );
    HapticsHandler.vibratePreset(
        Enum.HapticEffectType.UIHover,
        workspace.CurrentCamera,
	.2
    );
    impactSound.Ended:Wait();
    clearUp();
    empty:Destroy();
    
end;

function EffectsHandler.spawnEmpty(params:emptyParams)

    local emptyTemplate = self.emptyTemplate;
    if not emptyTemplate then
        local empty = Instance.new("Part");
        empty.Transparency = 1;
        empty.CanCollide = false;
        empty.CanTouch = false;
        empty.Anchored = true;
        empty.Size = Vector3.zero;
        self.emptyTemplate = empty;
    end;

    local newEmpty = self.emptyTemplate:Clone();
    newEmpty.CFrame = params.cframe;
    newEmpty.Parent = params.parent or workspace.CurrentCamera;
    return newEmpty;
    
end;

type emptyParams = {
    cframe:CFrame;
    parent:Instance?;
}
type impactParams = {
    impactCFrame:CFrame;
    impactForce:number?;
    attackerId:string?;
    victimId:string?;
}

return EffectsHandler;
