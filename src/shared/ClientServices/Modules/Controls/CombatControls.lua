local BindedAction = require("@Controllers/BindedAction")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local ResultIds = require("@Shared/Enums/ResultIds")
local SignalNames = require("@Shared/Enums/SignalNames")
local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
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
                        moveId = MoveLibrary.MOVES.Punch;
                    }
                }
            ):andThen(function(resultId)
                if resultId == ResultIds.AttackResultIds.onCooldown then
                    print("COOLDOWN!");
                    return;
                elseif resultId ~= ResultIds.AttackResultIds.success then
                    print("Something went wrong. Result ID =", resultId);
                    return;
                end;
                print("SUCESS ON PUNCH!");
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
