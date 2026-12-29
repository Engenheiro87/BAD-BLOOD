local BindedAction = require("@Modules/Input/BindedAction")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local KeybindsLibrary = require("@Shared/Libraries/KeybindsLibrary")
local PythonImported = require("@Shared/Systems/PythonImported")
local MovementControls = {};

function MovementControls.connect(
    inputController,
    dependencies,
    gameplayControllers
)

    MovementControls.connectShiftLock(
        inputController, 
        dependencies, 
        gameplayControllers.movementController
    );

end;

function MovementControls.connectShiftLock(
    inputController,
    dependencies,
    movementController
)

    local action = BindedAction.new({
        onStart = function()
            movementController:toggleShiftLock()
        end;
        keyCodes = PythonImported.get_values(
            KeybindsLibrary.ShiftLockToggle.keyCodes
        );
    });

    inputController:addActionToContexts(
        ContextEnums.InputControllerContexts,
        action
    );
end;

return MovementControls;