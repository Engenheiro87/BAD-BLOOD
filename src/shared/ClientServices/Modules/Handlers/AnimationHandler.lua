local AnimationHandler = {
    ANIMATION_INSTANCES = {};
    ANIMATION_TRACKS = {};
};

function AnimationHandler.createNew(params:createParams)

    local animationId = params.animationId;
    local model = params.model;
    local animator = AnimationHandler.getAnimatorFromModel(model);

    local register = AnimationHandler.getAnimatorRegister(animator);

    if register[animationId] then
        return register[animationId];
    end;

    local animationInstance = 
        AnimationHandler.getAnimationInstance(animationId) or
        AnimationHandler.createAnimationInstance(animationId);

    local track = animator:LoadAnimation(animationInstance);
    if params.properties then
        AnimationHandler.applyProperties(track, params.properties);
    end;
    
    register[animationId] = track;

    return track;
    
end;

function AnimationHandler.getAnimationTrack(animator, animationId)
    local register = AnimationHandler.getAnimatorRegister(animator);
    return register[animationId];
end;

function AnimationHandler.getAnimatorFromModel(model:Model) : Animator
    local humanoid = 
        model:FindFirstChildOfClass("Humanoid") or 
        model:FindFirstChildOfClass("AnimationController");
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator");
    
    if not humanoid then
        error("[ANIMATION HANDLER]: No 'Humanoid' or 'AnimationController' instance in model ="..model:GetFullName());
        return;
    end;

    if not animator then
        animator = Instance.new("Animator", humanoid);
    end;

    return animator;
end;

function AnimationHandler.clearAnimatorRegister(animator)
    AnimationHandler.ANIMATION_TRACKS[animator] = nil;
end;

function AnimationHandler.applyProperties(track:AnimationTrack, properties) : Animation?

    for propertyName, propertyValue in properties do
        track[propertyName] = propertyValue;
    end;
    
end;

function AnimationHandler.getAnimatorRegister(animator)
    return AnimationHandler.ANIMATION_TRACKS[animator] or
        AnimationHandler.createAnimatorRegister(animator);
end;

function AnimationHandler.createAnimatorRegister(animator:Animator)
    local new = {};
    AnimationHandler.ANIMATION_TRACKS[animator] = new;
    animator.AncestryChanged:Connect(function()
	    if animator:FindFirstAncestorOfClass("DataModel") then
		    return;
	    end;
        AnimationHandler.clearAnimatorRegister(animator);
    end);
    return new;
end;

function AnimationHandler.getAnimationInstance(animationId) : Animation?

    return AnimationHandler.ANIMATION_INSTANCES[animationId];
    
end;

function AnimationHandler.createAnimationInstance(animationId) : Animation

    local newAnimation = Instance.new("Animation");
    newAnimation.AnimationId = "rbxassetid://"..tostring(animationId);
    AnimationHandler.ANIMATION_INSTANCES[animationId] = newAnimation;
    return newAnimation;
    
end;

function AnimationHandler.getAnimationFromController(controller, animationId)

    local animList = controller.animations;
    if not animList then
        local list = {};
        controller.animations = list;
        animList = list;
    end;

    return animList[animationId];
    
end;

function AnimationHandler.getOrCreateFromController(
        controller, 
        animationId,
        properties
    ) : AnimationTrack

    local existingAnimation = AnimationHandler.getAnimationFromController(
        controller, 
        animationId
    );

    if not existingAnimation then
        existingAnimation = AnimationHandler.createNew({
            model = controller.model,
            animationId = animationId,
            properties = properties
        });
    end;

    return existingAnimation;
    
end;


export type createParams = {
    model:Model;
    animationId:string;
    properties:{[string]:any}?;
}

return AnimationHandler;
