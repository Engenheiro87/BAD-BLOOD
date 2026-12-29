local Players = game:GetService("Players")

local UIContract = require("@UI/Libraries/UIContract")
local MobileControls = require("@UI/Screens/CombatScreen/MobileControls")
local CombatScreen = {};

function CombatScreen.createRoot(contract:UIContract.fusionContract)
    
    local scope = contract.scope;
    return scope:New"ScreenGui"{
        Parent = Players.LocalPlayer.PlayerGui;
        ResetOnSpawn = false;
        IgnoreGuiInset = false;
        Name = "CombatUI";
    }    
    
end;

function CombatScreen.mount(
        dependencies,
        combatController
    )

    local newContract = UIContract.createContract();

    local root = CombatScreen.createRoot(newContract);

    local mobileControls = MobileControls(
        newContract,
        {
            managerDependencies = dependencies;
            combatController = combatController;
        }
    );
    mobileControls.Parent = root;

    return {
        unmount = function()
            -- unmounting function.
            newContract.scope:doCleanup();
        end;
    };
    
end;

return CombatScreen;
