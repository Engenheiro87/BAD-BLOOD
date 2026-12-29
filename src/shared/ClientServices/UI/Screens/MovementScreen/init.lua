local Players = game:GetService("Players")

local UIContract = require("@UI/Libraries/UIContract")
local ShiftLockButton = require("@UI/Screens/MovementScreen/ShiftLockButton")
local MovementScreen = {};

function MovementScreen.createRoot(contract:UIContract.fusionContract)
    
    local scope = contract.scope;
    return scope:New"ScreenGui"{
        Parent = Players.LocalPlayer.PlayerGui;
        ResetOnSpawn = false;
        IgnoreGuiInset = false;
        Name = "MovementScreen";
    }    
    
end;

function MovementScreen.mount(
        dependencies,
        movementController
    )

    local newContract = UIContract.createContract();

    local root = MovementScreen.createRoot(newContract);

    local shiftLockButton = ShiftLockButton(
        newContract,
        {
            managerDependencies = dependencies;
            movementController = movementController;
        }
    );
    shiftLockButton.Parent = root;

    return {
        unmount = function()
            -- unmounting function.
            newContract.scope:doCleanup();
        end;
    };
    
end;

return MovementScreen;
