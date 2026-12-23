local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PoolSystem = require("@Shared/Systems/PoolSystem")
local HapticsHandler = {
    INITIALIZED = false;
    pool = nil ::PoolSystem.PoolSystem_Instance;
};
local self = HapticsHandler;
local mainDirectory = Instance.new("Folder");
mainDirectory.Parent = ReplicatedStorage;
mainDirectory.Name = "HAPTIC_EFFECTS";

function HapticsHandler.initialize()

    if self.INITIALIZED then
        return;
    end;
    self.INITIALIZED = true;
    self.pool = PoolSystem.new(
        self._createDefault(), 
        function(effect:HapticEffect)
	    effect.Parent = mainDirectory;
            effect:Stop();
        end
    ):_init(2);
    
end;

function HapticsHandler._createDefault() : HapticEffect

    local effect = Instance.new("HapticEffect");
    return effect;

end;

function HapticsHandler.vibratePreset(
        preset:Enum.HapticEffectType,
        parent:Instance?,
        duration:number?
    )

    local effect, cleanUp = self.pool:allocateInstance(
        {
            Parent = parent or mainDirectory;
            Looped = true; 
            Type = preset;
        }
    );

    effect:Play();
    if duration then
        task.delay(duration, cleanUp);
    end;

    return effect, cleanUp;
    
end

self.initialize();

return HapticsHandler;
