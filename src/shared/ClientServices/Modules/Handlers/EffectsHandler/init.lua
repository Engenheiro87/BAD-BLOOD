local CameraHandler = require("@ClientServices/Modules/Handlers/CameraHandler")
local VFX = require("@ClientServices/Modules/Handlers/EffectsHandler/VFX")
local HapticsHandler = require("@ClientServices/Modules/Handlers/HapticsHandler")
local SoundHandler = require("@ClientServices/Modules/Handlers/SoundHandler")
local types = require("@Shared/Enums/types")
local CamShakePresets = require("@Shared/Libraries/CamShakePresets")
local SoundLibrary = require("@Shared/Libraries/SoundLibrary")
local PythonImported = require("@Shared/Systems/PythonImported")
local ControllerRegistry = require("@ClientServices/Utils/ControllerRegistry");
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

    local impactForce = params.impactForce;
    local empty = parsed.empty;

    -- vfx
    local vfxEffect = VFX.borrowVFX(
        parsed.vfxRecipeId,
        empty
    );

    -- sound
    local soundGroup = parsed.soundGroup;
    
    soundGroup:play();
    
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
    
    if parsed.freezeDelta and parsed.localFighter then
	    EffectsHandler.freezeFighter(parsed.localFighter, parsed.freezeDelta);
    end;

    VFX.playFullVFX(vfxEffect);
    -- cleaning up
    task.delay(1.2, function()
        soundGroup:clearUp();
        VFX.returnVFX(parsed.vfxRecipeId, vfxEffect);
        task.wait();
        empty:Destroy();
    end);
    
end;

-- HELPERS
function EffectsHandler.freezeFighter(fighter, delta)

    local currentAnimation:AnimationTrack? = fighter.currentAnimation;

    if currentAnimation and currentAnimation.IsPlaying and delta>0 then

	    local sucess, hitKeyframeTime = pcall(function()
		    return currentAnimation:GetTimeOfKeyframe("hit");
	    end);
	    if not sucess then
		    return;
	    end;

        local oldSpeed = currentAnimation.Speed;
        local overTime = currentAnimation.TimePosition > hitKeyframeTime;
        local timePositionDelta = math.abs(currentAnimation.TimePosition - hitKeyframeTime);
        if (not overTime) or timePositionDelta>.07 then
            return;
        end;

	    currentAnimation.TimePosition = hitKeyframeTime;
        currentAnimation:AdjustSpeed(0);

        task.wait(delta);

        currentAnimation:AdjustSpeed(oldSpeed);

    end;

end;
function EffectsHandler.groupSoundIds(sounds)

    local soundGroup = PythonImported.dict_comprehension(
        sounds, 
        function(soundKey, data)
            local sound, clearUp = SoundHandler.getSound(
                data.id,
                data.properties
            );
            return soundKey, {
                clearUp = clearUp;
                play = function()
                    sound:Play();
                end
            }
        end
    );

    local fullGroup = {
        sounds = soundGroup;
        play = function(self)
            for _, member in self.sounds do
                member.play();
            end;
        end;
        clearUp = function(self)
            for _, member in self.sounds do
                member.clearUp();
            end;
        end;
    }

    return fullGroup;
    
end;
--

-- PARSERS
function EffectsHandler.parseImpactParams(params:impactParams)
    local empty = self.spawnEmpty({
        cframe = params.impactCFrame
    });
    local isAttacker =
        params.localFighterId and
        params.localFighterId == params.attackerId;

    local isVictim =
        params.localFighterId and
        params.localFighterId == params.victimId;

    local impactForce = params.impactForce;
    local freezeDelta = params.freezeEnd-workspace:GetServerTimeNow();

    return {
        localFighter = ControllerRegistry.get(
            types.Fighter,
            params.localFighterId
        );
        freezeDelta = freezeDelta;
        empty = empty;
        isAttacker = isAttacker;
        isVictim = isVictim;
        isInvolved = isAttacker or isVictim;
        soundGroup = EffectsHandler.groupSoundIds({
            punch = impactForce>.1 and {
                id = getRandomImpactSound();
                properties = {
                    Parent = empty;
                    Volume = impactForce;
                    PlaybackSpeed = function()
                        return 1+math.random(-15, 15)/100;
                    end;
                }
            } or 
            {
                id = SoundLibrary.Combat.blockedPunch;
                properties = {
                    Parent = empty;
                    Volume = 1;
                    PlaybackSpeed = function()
                        return 1+math.random(-15, 15)/100;
                    end;
                }
            };
            extraSound = 
                params.impactType == types.impactTypes.critical and
                {
                    id = SoundLibrary.Combat.blood01;
                    properties = {
                        Parent = empty;
                        Volume = impactForce;
                    }
                } or nil;
        });
        hapticIntensity = .3*params.impactForce;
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
    freezeEnd:number?;
    impactType:any;
    impactCFrame:CFrame;
    impactForce:number?;
    attackerId:string?;
    victimId:string?;
    -- provided by clientsystem
    localFighterId:string?;
}

return EffectsHandler;
