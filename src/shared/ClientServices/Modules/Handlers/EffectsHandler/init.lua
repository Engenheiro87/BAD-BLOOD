local CameraHandler = require("@ClientServices/Modules/Handlers/CameraHandler")
local VFX = require("@ClientServices/Modules/Handlers/EffectsHandler/VFX")
local HapticsHandler = require("@ClientServices/Modules/Handlers/HapticsHandler")
local SoundHandler = require("@ClientServices/Modules/Handlers/SoundHandler")
local types = require("@Shared/Enums/types")
local CamShakePresets = require("@Shared/Libraries/CamShakePresets")
local SoundLibrary = require("@Shared/Libraries/SoundLibrary")
local PythonImported = require("@Shared/Systems/PythonImported")
local EffectsHandler = {};
local self = EffectsHandler;

ROUTER = {
    [types.EffectTypes.Impact] = self.onStrikeImpact;
};

SOUND_PER_IMPACT_TYPE = {
    [types.impactTypes.critical] = SoundLibrary.Combat.blood01;
}

VFX_PER_IMPACT_TYPE = {
    [types.impactTypes.normal] = "normalImpact";
    [types.impactTypes.critical] = "criticalImpact";
}

-- INTERNAL FUNCTIONS
local impactList = PythonImported.list_comprehension(
    SoundLibrary.Combat.Punch, 
    function(index, soundId)
        return soundId
    end
);
local function getRandomImpactSound()
    return impactList[math.random(1, #impactList)];
end;
--

function EffectsHandler.routeToEffect(effectType, params)
    local method = ROUTER[effectType];
    if not method then
        return;
    end;
    method(params);
end;

function EffectsHandler.onStrikeImpact(
        params:impactParams
    )

    local parsed = self.parseImpactParams(params);

    local empty = self.spawnEmpty({
        cframe = params.impactCFrame
    });
    local impactForce = params.impactForce;

    -- vfx
    local vfxEffect = VFX.borrowVFX(
        parsed.vfxRecipeId,
        empty
    );

    -- sound
    local extraSound, clearExtraSound = parsed.extraSound and SoundHandler.getSound(
            parsed.extraSound, 
            {
                Parent = empty;
                Volume = parsed.soundVolume*2;
            }
        ) or nil, nil;
    local impactSound, clearUpSound = SoundHandler.getSound(
        parsed.soundId,
        {
            Parent = empty;
            Volume = parsed.soundVolume;
            PlaybackSpeed = function()
                return 1+math.random(-15, 15)/100;
            end;
        }
    );

    -- playing
    if extraSound then
        extraSound:Play();
    end
    impactSound:Play();
    VFX.playFullVFX(vfxEffect);

    if parsed.isInvolved then
        -- camera shake
        CameraHandler.shakeWithPreset(
            CamShakePresets.SmallImpact(impactForce)
        );
        -- haptics
        HapticsHandler.vibratePreset(
            Enum.HapticEffectType.UIHover,
            workspace.CurrentCamera,
            parsed.hapticIntensity
        );
    end;

    -- cleaning up
    task.delay(1.2, function()
        if clearExtraSound then
            clearExtraSound();
        end;
        clearUpSound();
        VFX.returnVFX(parsed.vfxRecipeId, vfxEffect);
        task.wait();
        empty:Destroy();
    end);
    
end;

-- PARSERS
function EffectsHandler.parseImpactParams(params:impactParams)
    local isAttacker =
        params.localFighterId and
        params.localFighterId == params.attackerId;

    local isVictim =
        params.localFighterId and
        params.localFighterId == params.victimId;


    return {
        isAttacker = isAttacker;
        isVictim = isVictim;
        isInvolved = isAttacker or isVictim;
        soundId = getRandomImpactSound();
        soundVolume = params.impactForce;
        extraSound = 
            if params.impactType == types.impactTypes.critical then
                SoundLibrary.Combat.blood01
            else
                nil;
        hapticIntensity = .165*params.impactForce;
        vfxRecipeId = VFX_PER_IMPACT_TYPE[params.impactType];
    }

end;
--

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
    impactType:any;
    impactCFrame:CFrame;
    impactForce:number?;
    attackerId:string?;
    victimId:string?;
    -- provided by clientsystem
    localFighterId:string?;
}

return EffectsHandler;
