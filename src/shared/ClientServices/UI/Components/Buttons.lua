local UIConstraints = require("@UI/Components/UIConstraints")
local SpringBased = require("@UI/Libraries/Animations/SpringBased")
local ImageLibrary = require("@UI/Libraries/ImageLibrary")
local UIContract = require("@UI/Libraries/UIContract")
local Buttons = {};

function Buttons.createTrigger(contract:UIContract.fusionContract, params:buttonParams)

	local scope = contract.scope;
	local OnEvent = contract.OnEvent;

	local function run(f)
		if f then
			f();
		end;
	end;

    return scope:New"TextButton"{
		Name = "Trigger";
		Size = UDim2.fromScale(1,1);
		BackgroundTransparency = 1;
		[OnEvent"Activated"] = params.onActivated;
		[OnEvent("MouseButton1Down")] = function()
			run(params.buttonDownAnim);
			run(params.onButtonDown);
		end;
		[OnEvent("MouseButton1Up")] = function()
			run(params.buttonUpAnim);
			run(params.onButtonUp);
		end;
		[OnEvent("MouseLeave")] = params.onMouseLeave;
        [OnEvent"MouseEnter"] = params.onMouseEnter;
	};

end;

function Buttons.gamepadStyle(
        contract:UIContract.fusionContract,
        position:UDim2,
        buttonParams:buttonParams,
        icon:string?,
        buttonStyle:{[string]:any}?
    )
    local scope = contract.scope;

	local animatedScale, setter = SpringBased.quickSpring(
		contract, 
		1
	);

    local primaryColor = buttonStyle and buttonStyle.primaryColor;
    local iconColor = buttonStyle and buttonStyle.iconColor;

	local function buttonDown()
		setter(.8);
	end;
	local function buttonUp()
		setter(1);
	end;
	buttonParams.buttonDownAnim = buttonDown;
	buttonParams.buttonUpAnim = buttonUp;
	
	return scope:New"Frame"{
		AnchorPoint = UIConstraints.ANCHOR_POINTS.center;
		Position = position;
		Size = UDim2.fromScale(.3,.3);
		BackgroundTransparency = 1;
		[contract.children] = {
			UIConstraints.aspectRatio(scope);
			UIConstraints.uiCorner(scope);
			scope:New"UIScale"{
				Scale = animatedScale;
			};
			scope:New"UIStroke"{
				Thickness = 2;
				Color = primaryColor or Color3.fromRGB(255,255,255);
			};
			scope:New"ImageLabel"{
				Image = ImageLibrary.VIGNETTE_ID;
				Size = UDim2.fromScale(1,1);
				BackgroundTransparency = 1;
				ImageColor3 = primaryColor or Color3.fromRGB(255,255,255);
				ImageTransparency = .6;
				[contract.children] = {
					UIConstraints.uiCorner(scope);
				}
			};
			scope:New"ImageLabel"{
				Image = icon;
				AnchorPoint = UIConstraints.ANCHOR_POINTS.center;
				Position = UDim2.fromScale(.5,.5);
				Size = UDim2.fromScale(.8,.8);
				BackgroundTransparency = 1;
				ImageColor3 = iconColor or Color3.fromRGB(255,255,255);
				ImageTransparency = 0;
				[contract.children] = {
					UIConstraints.uiCorner(scope);
				}
			};
			
            Buttons.createTrigger(
				contract,
				buttonParams
			);
		};
		
	}
end;

export type buttonParams = {
    onActivated:(any, clickCount:number)->();
    onButtonDown:()->()?;
    onButtonUp:()->()?;
    onMouseEnter:()->()?;
    onMouseLeave:()->()?;
	buttonDownAnim:()->();
	buttonUpAnim:()->();
}

return Buttons;