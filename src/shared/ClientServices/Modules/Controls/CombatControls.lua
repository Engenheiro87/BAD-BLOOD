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
    CombatControls.connectLowKick(inputController, dependencies);
    CombatControls.connectHighKick(inputController, dependencies);
    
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

function CombatControls.connectLowKick(
    inputController,
    dependencies
)
    local networkController = dependencies.knitControllers.NetworkController;
    local getLocalFighter:()->(any) = dependencies.getLocalFighter;
    local moveKey = MoveLibrary.MOVES.LowKick;
    local moveData = MoveLibrary.MoveData[moveKey];

    local action = BindedAction.new({
        onStart = function()
            local fighter = getLocalFighter();
            if not fighter then
                warn("Punch command ran without local fighter controller.");
                return;
            end;
            local lowKickAnim = AnimationHandler.getOrCreateFromController(
                fighter,
                AnimationLibrary.COMBAT.lowKick
            );

            lowKickAnim:Play();

            networkController:call_channel(
                SignalNames.FighterSignal,
                {
                    context = ContextEnums.FighterStrike,
                    json = {
                        moveId = MoveLibrary.MOVES.LowKick;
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
            KeybindsLibrary.CombatControls.lowKick[
                types.ControllingTypes.gamepad
            ];
            KeybindsLibrary.CombatControls.lowKick[
                types.ControllingTypes.keyboard
            ];
        };
    });

    inputController:addActionToContexts(
        {
            ContextEnums.InputControllerContexts.FighterOn
        },
        action
    );
    
end;

function CombatControls.connectHighKick(
    inputController,
    dependencies
)
    local networkController = dependencies.knitControllers.NetworkController;
    local getLocalFighter:()->(any) = dependencies.getLocalFighter;
    local moveKey = MoveLibrary.MOVES.HighKick;
    local moveData = MoveLibrary.MoveData[moveKey];

    local action = BindedAction.new({
        onStart = function()
            local fighter = getLocalFighter();
            if not fighter then
                warn("Punch command ran without local fighter controller.");
                return;
            end;
            local highKickAnim = AnimationHandler.getOrCreateFromController(
                fighter,
                AnimationLibrary.COMBAT.highKick
            );

            highKickAnim:Play();

            networkController:call_channel(
                SignalNames.FighterSignal,
                {
                    context = ContextEnums.FighterStrike,
                    json = {
                        moveId = moveKey;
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
            KeybindsLibrary.CombatControls.highKick[
                types.ControllingTypes.gamepad
            ];
            KeybindsLibrary.CombatControls.highKick[
                types.ControllingTypes.keyboard
            ];
        };
    });

    inputController:addActionToContexts(
        {
            ContextEnums.InputControllerContexts.FighterOn
        },
        action
    );
    
end;

return CombatControls;
