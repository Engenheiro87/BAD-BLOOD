local CameraShaker = require("@Packages/CameraShaker");
local CameraShakeInstance = CameraShaker.CameraShakeInstance;
return {
    SmallImpact = function(intensity)
        local c = CameraShakeInstance.new(
            2*intensity, 
            13, 
            .1, 
            intensity
        );
        c.RotationInfluence = Vector3.new(1, 1, 3);
        return c;
    end;
}
