local AnimationHandler = require("@ClientServices/Modules/Handlers/AnimationHandler")
local BindedAction = require("@Controllers/BindedAction")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local ResultIds = require("@Shared/Enums/ResultIds")
local SignalNames = require("@Shared/Enums/SignalNames")
local types = require("@Shared/Enums/types")
local AnimationLibrary = require("@Shared/Libraries/AnimationLibrary")
local KeybindsLibrary = require("@Shared/Libraries/KeybindsLibrary")
local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
local CombatControls = {};

function CombatControls.connect(
    inputController,
    dependencies
)


    CombatControls.connectPunch(inputController, dependencies);
    
end;

function CombatControls.connectPunch(
    inputController,
    dependencies
)
    local networkController = dependencies.knitControllers.NetworkController;
    local getLocalFighter:()->(any) = dependencies.getLocalFighter;
    local moveKey = MoveLibrary.MOVES.Punch;
    local moveData = MoveLibrary.MoveData[moveKey];

    local action = BindedAction.new({
        onStart = function()
            local fighter = getLocalFighter();
            if not fighter then
                warn("Punch command ran without local fighter controller.");
                return;
            end;
            local punchAnim = AnimationHandler.getOrCreateFromController(
                fighter,
                AnimationLibrary.COMBAT.punch
            );

            punchAnim:Play();

            networkController:call_channel(
                SignalNames.FighterSignal,
                {
                    context = ContextEnums.FighterStrike,
                    json = {
                        moveId = MoveLibrary.MOVES.Punch;
                    }
                }
            ):andThen(function(resultId)
                if resultId ~= ResultIds.AttackResultIds.success then
                    warn("Something went wrong while attacking. Result ID =", resultId);
                    return;
                end;
            end);
        end;
        cooldown = moveData.cooldownTime; 
        keyCodes = {
            KeybindsLibrary.CombatControls.punch[
                types.ControllingTypes.gamepad
            ];
        };
        inputTypes = {
            Enum.UserInputType.Touch,
            Enum.UserInputType.MouseButton1;
        }
    });

    inputController:addActionToContexts(
        {
            ContextEnums.InputControllerContexts.FighterOn
        },
        action
    );
    
end;

return CombatControls;
