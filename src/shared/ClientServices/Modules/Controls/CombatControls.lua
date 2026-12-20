local AnimationHandler = require("@ClientServices/Modules/Handlers/AnimationHandler")
local BindedAction = require("@Controllers/BindedAction")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local ResultIds = require("@Shared/Enums/ResultIds")
local SignalNames = require("@Shared/Enums/SignalNames")
local AnimationLibrary = require("@Shared/Libraries/AnimationLibrary")
local KeybindsLibrary = require("@Shared/Libraries/KeybindsLibrary")
local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
local States = require("@Shared/Enums/States");
local PythonImported = require("@Shared/Systems/PythonImported")
local CombatControls = {};

function CombatControls.connect(
    inputController,
    dependencies
)


    CombatControls.connectPunch(inputController, dependencies);
    CombatControls.connectLowKick(inputController, dependencies);
    CombatControls.connectHighKick(inputController, dependencies);
    CombatControls.connectBlocking(inputController, dependencies);
    
end;

function CombatControls.connectMove(moveId, inputController, dependencies)

    local networkController = dependencies.knitControllers.NetworkController;
    local getLocalFighter:()->(any) = dependencies.getLocalFighter;

    local keyCodes = KeybindsLibrary.CombatControls[moveId].keyCodes;
    local inputTypes = KeybindsLibrary.CombatControls[moveId].inputTypes;

    local action = BindedAction.new({
        onStart = function(setCooldownEndTime)
            local fighter = getLocalFighter();
            if not fighter then
                warn("Strike command ran without local fighter controller.");
                return;
            end;
	        fighter:setState(States.fighterStates.Attacking);
            local moveAnimation = AnimationHandler.getOrCreateFromController(
                fighter,
                AnimationLibrary.COMBAT[moveId]
            );

            moveAnimation:Play();

            networkController:call_channel(
                SignalNames.FighterSignal,
                {
                    context = ContextEnums.FighterStrike,
                    json = {
                        moveId = moveId;
                    }
                }
            ):andThen(function(resultId, cooldownEndTime:number?)
                if resultId ~= ResultIds.AttackResultIds.success then
		            -- correction (server declined)
		            fighter:setState(States.fighterStates.Idle);
                    moveAnimation:Stop();
                    warn("Something went wrong while attacking. Result ID =", resultId);
                    return;
                end;
                setCooldownEndTime(cooldownEndTime);
            end);
        end;
        preValidation = function()
            local fighter = getLocalFighter();
            return fighter and fighter:canAttack();
        end;
        keyCodes = PythonImported.get_values(keyCodes);
        inputTypes = inputTypes and PythonImported.get_values(inputTypes);
    });

    inputController:addActionToContexts(
        {
            ContextEnums.InputControllerContexts.FighterOn
        },
        action
    );

    return action;
    
end;

function CombatControls.connectResistanceMove(moveId, inputController, dependencies)

    local networkController = dependencies.knitControllers.NetworkController;
    local getLocalFighter:()->(any) = dependencies.getLocalFighter;

    local keyCodes = KeybindsLibrary.CombatControls[moveId].keyCodes;
    local inputTypes = KeybindsLibrary.CombatControls[moveId].inputTypes;

    local action = BindedAction.new({
        onStart = function(setCooldownEndTime)
            local fighter = getLocalFighter();
            if not fighter then
                warn("Block command ran without local fighter controller.");
                return;
            end;
	        fighter:setState(States.fighterStates.Blocking);
            local moveAnimation = AnimationHandler.getOrCreateFromController(
                fighter,
                AnimationLibrary.COMBAT[moveId]
            );

            moveAnimation:Play();

            networkController:call_channel(
                SignalNames.FighterSignal,
                {
                    context = ContextEnums.FighterBlock,
                    json = {
                        moveId = moveId;
                    }
                }
            ):andThen(function(resultId, cooldownEndTime:number?)
                if resultId ~= ResultIds.AttackResultIds.success then
		            -- correction (server declined)
		            fighter:setState(States.fighterStates.Idle);
                    moveAnimation:Stop();
                    warn("Something went wrong while blocking. Result ID =", resultId);
                    return;
                end;
                setCooldownEndTime(cooldownEndTime);
            end);
        end;
        preValidation = function()
            local fighter = getLocalFighter();
            return fighter and fighter:canAttack();
        end;
        keyCodes = PythonImported.get_values(keyCodes);
        inputTypes = inputTypes and PythonImported.get_values(inputTypes);
    });

    inputController:addActionToContexts(
        {
            ContextEnums.InputControllerContexts.FighterOn
        },
        action
    );

    return action;
    
end;

function CombatControls.connectPunch(
    inputController,
    dependencies
)
    
    return CombatControls.connectMove(
        MoveLibrary.MOVES.Punch, 
        inputController, 
        dependencies
    );
    
end;

function CombatControls.connectLowKick(
    inputController,
    dependencies
)
    return CombatControls.connectMove(
        MoveLibrary.MOVES.LowKick, 
        inputController, 
        dependencies
    );
    
end;

function CombatControls.connectHighKick(
    inputController,
    dependencies
)
    return CombatControls.connectMove(
        MoveLibrary.MOVES.HighKick, 
        inputController, 
        dependencies
    );
    
end;

function CombatControls.connectBlocking(
    inputController,
    dependencies
)
    return CombatControls.connectResistanceMove(
        MoveLibrary.MOVES.Block, 
        inputController, 
        dependencies
    );
    
end;

return CombatControls;
