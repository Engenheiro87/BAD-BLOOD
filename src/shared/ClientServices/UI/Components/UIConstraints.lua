local UIConstraints = {
    ANCHOR_POINTS = {
        center = Vector2.new(.5, .5);
        bottomRight = Vector2.new(1,1);
    }
};

function UIConstraints.aspectRatio(scope) : UIAspectRatioConstraint
    return scope:New"UIAspectRatioConstraint"{};
end;

function UIConstraints.uiCorner(
        scope,
        radius:number?
    ) : UICorner
    return scope:New"UICorner"{
		CornerRadius = UDim.new(radius or 1,0);
	};
end;


return UIConstraints;