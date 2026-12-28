local BindedAction = require("@Modules/Input/BindedAction")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local KeybindsLibrary = require("@Shared/Libraries/KeybindsLibrary")
local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
local PythonImported = require("@Shared/Systems/PythonImported")
local CombatControls = {};

ANIMATION_TRACKER = {};

const ACTION_TYPES = {
    attack = 0;
    defense = 1;
};

function CombatControls.connect(
    inputController,
    dependencies,
    gameplayControllers
)

    local methods = {
        CombatControls.connectPunch;
        CombatControls.connectLowKick;
        CombatControls.connectHighKick;
        CombatControls.connectBlocking;
    };

    for _, method in methods do
        method(
            inputController,
            dependencies,
            gameplayControllers.combatController
        );
    end;

end;

function CombatControls.connectAction(
        moveId,
        actionType:number, 
        inputController,
        dependencies,
        combatController
    )

    local keyCodes = 
        KeybindsLibrary.CombatControls[moveId].keyCodes;
    local inputTypes =
        KeybindsLibrary.CombatControls[moveId].inputTypes;

    local action = BindedAction.new({
        onStart = function(setCooldownEndTime)
            local promptMethod =
                if actionType == ACTION_TYPES.attack then
                    combatController.promptAttack
                else
                    combatController.promptDefense;

            return promptMethod(
                combatController,
                moveId,
                setCooldownEndTime
            );
        end;
        preValidation = function() : (boolean?)
            return combatController:canAttack();
        end;
        keyCodes = PythonImported.get_values(keyCodes);
        inputTypes = inputTypes and PythonImported.get_values(inputTypes);
    });

    inputController:addActionToContexts(
        {
            ContextEnums.InputControllerContexts.FighterOn;
        },
        action
    );

    return action;

end;

function CombatControls.connectPunch(
    inputController,
    dependencies,
    combatController
)
    
    return CombatControls.connectAction(
        MoveLibrary.MOVES.Punch,
        ACTION_TYPES.attack,
        inputController, 
        dependencies, 
        combatController
    );
    
end;

function CombatControls.connectLowKick(
    inputController,
    dependencies,
    combatController
)
    return CombatControls.connectAction(
        MoveLibrary.MOVES.LowKick,
        ACTION_TYPES.attack,
        inputController, 
        dependencies, 
        combatController
    );
    
end;

function CombatControls.connectHighKick(
    inputController,
    dependencies,
    combatController
)
    return CombatControls.connectAction(
        MoveLibrary.MOVES.HighKick,
        ACTION_TYPES.attack,
        inputController,
        dependencies, 
        combatController
    );
    
end;

function CombatControls.connectBlocking(
    inputController,
    dependencies,
    combatController
)
    return CombatControls.connectAction(
        MoveLibrary.MOVES.Block,
        ACTION_TYPES.defense,
        inputController, 
        dependencies, 
        combatController
    );
    
end;

return CombatControls;
