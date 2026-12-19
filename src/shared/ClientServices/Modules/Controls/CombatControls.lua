local BindedAction = require("@Controllers/BindedAction")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local CombatControls = {};

function CombatControls.connect(
    inputController
)

    print("connecting combat controls...");
    CombatControls.connectPunch(inputController);
    
end;

function CombatControls.connectPunch(
    inputController
)
    print("connecting punch controls...");
    local action = BindedAction.new({
        onStart = function()
            print("punch started!");
        end;
        onEnd = function()
            print("punch ended!")
        end;
        cooldown = 2;
        keyCodes = {
            Enum.KeyCode.P;
            Enum.KeyCode.ButtonY
        };
	inputTypes = {
	    Enum.UserInputType.Touch,
	    Enum.UserInputType.MouseButton1;
	}
    })

    inputController:addActionToContexts(
        {
            ContextEnums.InputControllerContexts.FighterOn
        },
        action
    );
    
end;

return CombatControls;
