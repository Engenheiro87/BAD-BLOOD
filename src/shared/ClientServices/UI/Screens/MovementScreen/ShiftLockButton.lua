local Buttons = require("@UI/Components/Buttons")
local UIConstraints = require("@UI/Components/UIConstraints")
local ImageLibrary = require("@UI/Libraries/ImageLibrary")
local UIContract = require("@UI/Libraries/UIContract")
return function(
    contract:UIContract.fusionContract,
    dependencies
)

	
    local movementController = dependencies.movementController;

    local scope = contract.scope;
    local shiftValue = scope:Value(
        movementController:getShiftLockEnabled()
    );

    local onShiftLockChanged = movementController:getSignalFromSystem("shiftLockSystem", "onShiftLockChanged");
	local connection1 = onShiftLockChanged:Connect(function(enabled)
        shiftValue:set(enabled);
	end);
	
	table.insert(scope, function()
		connection1:Disconnect();
	end);

    const SHIFT_ON = ImageLibrary.SHIFT_ON;
    const SHIFT_OFF = ImageLibrary.SHIFT_OFF;

    local preferredInput = dependencies.managerDependencies.flags.preferredInput;

    local button = scope:New("ImageLabel"){
		Size = UDim2.fromScale(.1,.1);
		AnchorPoint = UIConstraints.ANCHOR_POINTS.center;
		Position = UDim2.fromScale(.6, .9);
		BackgroundTransparency = 1;
		Visible = scope:Computed(function(use)
			local currentInput = use(preferredInput);
			return currentInput == Enum.PreferredInput.Touch;
		end);
		Image = scope:Computed(function(use)
			local enabled = use(shiftValue);
			return 
				if enabled then
				    SHIFT_ON
				else
				    SHIFT_OFF;
		end);
		[contract.children] = {
			UIConstraints.aspectRatio(scope);
			Buttons.createTrigger(
				contract,
				{
					onActivated = function()
                        movementController:toggleShiftLock();
					end,
				}
			)
		}
	}

    return button;

end;
