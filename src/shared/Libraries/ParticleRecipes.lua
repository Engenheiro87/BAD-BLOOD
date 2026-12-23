--!strict
local types = require("@Shared/Enums/types")
local layerTypes = types.layerTypes;

export type layer = {
    layerType:any;
    path:string;
    attachedTo:string?; -- pointer to that attachment
    -- for emitters
    overrides:{[string]:any}?
};
export type attachmentData = {
    offset:CFrame;
};
export type recipe = {
    recycleAfter:number;
    carrierSize:Vector3?;
    attachments:{[string]:attachmentData}?;
    layers:{[string]:layer}
};

local GENERIC = {
    normalImpact = {
        recycleAfter = .5;
        attachments = {
            attachment0 = {};
        };
        layers = {
            smoke = {
                path = "Smoke/faintSmoke";
                layerType = layerTypes.emitter;
                attachedTo = "attachment0";
            };
            ring = {
                path = "Rings/airRing";
                layerType = layerTypes.emitter;
                attachedTo = "attachment0";
            }
        }
    },
}::{[string]:recipe};
return {
    normalImpact = GENERIC.normalImpact;
    criticalImpact = {
        recycleAfter = .5;
        attachments = GENERIC.normalImpact.attachments;
        layers = {
            smoke = GENERIC.normalImpact.layers.smoke;
            ring = GENERIC.normalImpact.layers.ring;
            bloodSplatter = {
                path = "Splatter/spikeyBlood";
                layerType = layerTypes.emitter;
                attachedTo = "attachment0";
            },
            bloodDrops = {
                path = "Drop/bloodDrops";
                layerType = layerTypes.emitter;
                attachedTo = "attachment0";
            }
        }
    },
}::{[string]:recipe};