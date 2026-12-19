local BindedAction = require("@Controllers/BindedAction")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local SignalNames = require("@Shared/Enums/SignalNames")
local CombatControls = {};

function CombatControls.connect(
    inputController,
    dependencies
)

    local knitControllers = dependencies.knitControllers;
    local networkController = knitControllers.NetworkController;

    CombatControls.connectPunch(inputController, networkController);
    
end;

function CombatControls.connectPunch(
    inputController,
    networkController
)
    local action = BindedAction.new({
        onStart = function()
            networkController:call_channel(
                SignalNames.FighterSignal,
                {
                    context = ContextEnums.FighterStrike,
                    json = {
                        move = "punch";
                    }
                }
            ):andThen(function(answer)
                print("after punch, client got answer = ", answer);
            end)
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
