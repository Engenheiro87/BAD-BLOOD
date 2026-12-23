local CameraShaker = require("@Packages/CameraShaker")
local CameraHandler = {
    INITIALIZED = false;
    camShake = nil :: typeof(CameraShaker.new(...));
    focusCFrame = nil;
};
local self = CameraHandler;
local CAMERA = workspace.CurrentCamera;

function CameraHandler.initialize()
    if self.INITIALIZED then
        return;
    end;
    self.INITIALIZED = true;
    local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCFrame)
        local focusCFrame = 
            self:getFocusCFrame() or
            CAMERA.CFrame;
        CAMERA.CFrame = focusCFrame * shakeCFrame;
    end)
    
    camShake:Start()
    self.camShake = camShake;
end;

function CameraHandler.getFocusCFrame() : (CFrame?)
    return self.focusCFrame;
end;

function CameraHandler.setFocusCFrame(cframe:CFrame) : ()
    self.focusCFrame = cframe;
end;

function CameraHandler.shakeWithPreset(preset)
    if not self.INITIALIZED then
        self.initialize();
    end;
    self.camShake:Shake(preset);
end;

function CameraHandler.shake(
        magnitude,
        roughness,
        fadeInTime,
        fadeOutTime,
        posInfluence,
        rotInfluence
    )
    if not self.INITIALIZED then
        self.initialize();
    end;
    local camShake = self.camShake;
    camShake:ShakeOnce(magnitude, roughness, fadeInTime, fadeOutTime, posInfluence, rotInfluence);
end;

return CameraHandler;