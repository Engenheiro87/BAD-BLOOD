local types = require("@Shared/Enums/types")
local controllingTypes = types.ControllingTypes;
return {
    
    CombatControls = {
        punch = {
            [controllingTypes.keyboard] = Enum.KeyCode.MouseLeftButton;
            [controllingTypes.gamepad] = Enum.KeyCode.ButtonR2;
        };
        lowKick = {
            [controllingTypes.keyboard] = Enum.KeyCode.E;
            [controllingTypes.gamepad] = Enum.KeyCode.ButtonB;
        };
        highKick = {
            [controllingTypes.keyboard] = Enum.KeyCode.Q;
            [controllingTypes.gamepad] = Enum.KeyCode.ButtonY;
        }
    }

}