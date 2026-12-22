--!strict
local types = require("@Shared/Enums/types")
local layerTypes = types.layerTypes;

export type layer = {
    layerType:any;
    path:string;
    isAttached:boolean?; -- creates attachment
    offset:CFrame?; -- offset from carrier (creates attachment).
    -- for emitters
    overrides:{[string]:any}?

};
export type recipe = {
    recycleAfter:number;
    carrierSize:Vector3?;
    layers:{[string]:layer}
};

local GENERIC = {
    normalImpact = {
        recycleAfter = .5;
        layers = {
            smoke = {
                path = "Smoke/faintSmoke";
                layerType = layerTypes.emitter;
                isAttached = true;
            };
            ring = {
                path = "Rings/airRing";
                layerType = layerTypes.emitter;
                isAttached = true;
            }
        }
    },
}

return {
    normalImpact = GENERIC.normalImpact;
    criticalImpact = {
        recycleAfter = .5;
        layers = {
            smoke = GENERIC.normalImpact.layers.smoke;
            ring = GENERIC.normalImpact.layers.ring;
            bloodSplatter = {
                path = "Splatter/spikeyBlood";
                layerType = layerTypes.emitter;
                isAttached = true;
            },
            bloodDrops = {
                path = "Drop/bloodDrops";
                layerType = layerTypes.emitter;
                isAttached = true;
            }
        }
    },
}::{[string]:recipe};