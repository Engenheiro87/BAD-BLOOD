local TweenService = game:GetService("TweenService")
local TweenBased = {};

-- methods starting with underline don't use fusion

function TweenBased._sine(
        object:Instance,
        property:string,
        initialValue:any,
        duration:number?
    )

    return function(newValue)
        TweenService:Create(
            object, 
            TweenInfo.new(
                duration or .45,
                Enum.EasingStyle.Sine
            ), 
            {
                [property] = newValue
            }
        ):Play();
    end;
    
end;

return TweenBased;
