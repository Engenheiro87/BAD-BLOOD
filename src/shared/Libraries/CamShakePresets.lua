local CameraShaker = require("@Packages/CameraShaker");
local CameraShakeInstance = CameraShaker.CameraShakeInstance;
return {
    SmallImpact = function()
        local c = CameraShakeInstance.new(1.3, 13, .1, .5);
        c.RotationInfluence = Vector3.new(1, 1, 3);
        return c;
    end;
}
