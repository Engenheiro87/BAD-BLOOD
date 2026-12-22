local ReplicatedStorage = game:GetService("ReplicatedStorage")

local types = require("@Shared/Enums/types")
local ParticleRecipes = require("@Shared/Libraries/ParticleRecipes")

local layerTypes = types.layerTypes;
local VFX = {
    INACTIVE_CARRIER = nil ::Part;
    CONTAINERS_PER_TYPE = {
        [layerTypes.emitter] =
            ReplicatedStorage.Assets.VFX.Particles;
    }::{[any]:Folder};
    TEMPLATE_ROUTE = {}::{[string]:Instance};
    inactiveEffects = {};
};

PRELOAD_VFX = {
    normalImpact = 4;
    criticalImpact = 4;
}

function VFX._initialize()

    VFX.CONSTRUCTORS_PER_TYPE = {
        [layerTypes.emitter] = 
            VFX.createEmitterLayer;
    }::{[any]:(layerData:ParticleRecipes.layer, carrier:Instance?)->(Layer_Instance)};

    local inactiveCarrier = VFX.getCarrier();
    inactiveCarrier.Name = "INACTIVE_CARRRIER";
    inactiveCarrier.CFrame = CFrame.new(0, 1000, 0);
    inactiveCarrier.Parent = workspace.CurrentCamera;
    VFX.INACTIVE_CARRIER = inactiveCarrier;

    VFX._initialize = nil;

    VFX.preloadVFX();
    
end;

function VFX.preloadVFX()

    for recipeId, count in PRELOAD_VFX do

        for i = 1, count do
            local vfx = VFX.loadNewVFX(recipeId, VFX.INACTIVE_CARRIER);
            VFX.returnVFX(recipeId, vfx);
        end;
    
    end;
    
end;

function VFX.borrowVFX(recipeId:number, carrier) : VFX_Instance

    local inactiveTable = VFX.getInactiveTable(recipeId);
    local finalVfx;
    if #inactiveTable<=0 then
        finalVfx = VFX.loadNewVFX(recipeId, carrier);
    else
        finalVfx = table.remove(inactiveTable);
        finalVfx:setCarrier(carrier);
    end;

    return finalVfx;

end;

function VFX.returnVFX(recipeId, vfx)

    local inactiveTable = VFX.getInactiveTable(recipeId);
    vfx:reset();
    vfx:setCarrier(VFX.INACTIVE_CARRIER);
    table.insert(inactiveTable, vfx);
    
end;

function VFX.getInactiveTable(recipeId)

    local existing = VFX.inactiveEffects[recipeId];
    if not existing then
        existing = {};
        VFX.inactiveEffects[recipeId] = {};
    end;

    return existing;
    
end;

function VFX.getCarrier(carrierSize:Vector3?)

    local part = Instance.new("Part");
    part.Name = "PARTICLE_CARRIER";
    part.Anchored = true;
    part.CanCollide = false;
    part.CanQuery = false;
    part.CanTouch = false;
    part.Transparency = 1;
    part.Size = carrierSize or Vector3.one;
    return part;
    
end;

function VFX.loadNewVFX(
    recipeId:any,
    carrier:BasePart?
)
    local recipe = ParticleRecipes[recipeId];
    assert(recipe~=nil, "Could not find recipe with ID = "..tostring(recipeId));

    local finalCarrier =
        carrier or
        VFX.getCarrier(recipe.carrierSize);

    local newVfx = {
        attachments = {};
        layers = {};
        reset = function(self)
            for _, layer in self.layers do
                layer.reset()
            end
        end;
        setCarrier = function(self:VFX_Instance, newCarrier)
            for _, attachment in self.attachments do
                attachment.Parent = newCarrier;
            end;
            for _, layer in self.layers do
                layer.setCarrier(newCarrier);
            end
        end;
    };

    local attachments = recipe.attachments;
    local layers = recipe.layers;
    if attachments then
        for attachName, attachData in attachments do
            newVfx.attachments[attachName] = VFX.createAttachment(
                attachData,
                finalCarrier
            );
        end;
    end;
    for layerName, layerData in layers do
        local layerType = layerData.layerType;
        assert(layerType~=nil, "No layerType defined for layer = "..layerName);
        local constructor = VFX.CONSTRUCTORS_PER_TYPE[layerType];
        if not constructor then
            warn("No constructor for layer type ="..tostring(layerType));
            continue;
        end;
        local layerParent =
            if layerData.attachedTo then
                newVfx.attachments[layerData.attachedTo]
            else
                finalCarrier;
        local newLayer = constructor(
            layerData,
            layerParent
        );
        newVfx.layers[layerName] = newLayer;
    end;

    return newVfx, finalCarrier;
    
end;

function VFX.playFullVFX(vfx)
    local layers = vfx.layers;
    for _, layer in layers do
        layer.play();
    end;
end;

function VFX.createEmitterLayer(layerData:ParticleRecipes.layer, carrier)
    local template = VFX.getTemplate(
        layerData.layerType,
        layerData.path
    );
    local clone = template:Clone();
    local overrides = layerData.overrides;

    if overrides then
        for pName, pValue in overrides do
            clone[pName] = pValue;
        end;
    end;

    clone.Parent = carrier;

    return {
        instance = clone;
        play = function()
            clone:Emit(clone.Rate);
        end;
        setCarrier = function(newCarrier)
            if layerData.attachedTo then
                -- parent attachment will be moved and
                -- bring it automatically.
                return;
            end;
            clone.Parent = newCarrier;
        end;
        reset = function()
            clone.Enabled = false;
        end
    }::Layer_Instance
end;

function VFX.getTemplate(layerType, path) : Instance?

    local existing = VFX.TEMPLATE_ROUTE[path];
    if existing then
        return existing;
    end;

    local startParent = VFX.CONTAINERS_PER_TYPE[layerType];
    if not startParent then
        warn("Could not find start parent to look for "..path);
        return;
    end;
    local template = VFX.getInstanceFromPath(
        startParent, 
        path
    );

    VFX.TEMPLATE_ROUTE[path] = template;

    return template;
    
end;

function VFX.getInstanceFromPath(
        startingFrom:Instance, 
        path:string
    ) : Instance?

    local current = startingFrom;
    for segment in path:gmatch("[^/]+") do
        local foundInstance = current:FindFirstChild(segment);
        if not foundInstance then
            error(
                "Could not find \""..tostring(segment).."\" inside "..current:GetFullName()
            );
            return;
        end;
        current = foundInstance;
    end;

    return current;

end;


function VFX.createAttachment(
        attachData:ParticleRecipes.attachmentData,
        carrier
    ) : Attachment

    local newAttachment = Instance.new("Attachment");
    newAttachment.CFrame = attachData.offset or newAttachment.CFrame;
    newAttachment.Parent = carrier;

    return newAttachment;
    
end;

VFX._initialize();

export type Layer_Instance = {
    reset:()->();
    setCarrier:(Instance)->();
    play:()->();
};
export type VFX_Instance = {
    attachments:{[string]:Attachment};
    layers:{[string]:Layer_Instance};
    reset:()->();
    setCarrier:(Instance)->();
}
return VFX;
