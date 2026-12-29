local types = require("@Shared/Enums/types")
local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
local controllingTypes = types.ControllingTypes;
return {
    
    ShiftLockToggle = {
        keyCodes = {
            Enum.KeyCode.LeftShift;
            Enum.KeyCode.RightShift;
            Enum.KeyCode.ButtonL3;
        };
    };
    CombatControls = {
        [MoveLibrary.MOVES.Punch] = {
            keyCodes = {
                [controllingTypes.keyboard] = Enum.KeyCode.MouseLeftButton;
                [controllingTypes.gamepad] = Enum.KeyCode.ButtonR2;
            };
            inputTypes = {
                Enum.UserInputType.MouseButton1;
            };
        };
        [MoveLibrary.MOVES.LowKick] = {
            keyCodes = {
                [controllingTypes.keyboard] = Enum.KeyCode.E;
                [controllingTypes.gamepad] = Enum.KeyCode.ButtonB;
            };
        };
        [MoveLibrary.MOVES.HighKick] = {
            keyCodes = {
                [controllingTypes.keyboard] = Enum.KeyCode.Q;
                [controllingTypes.gamepad] = Enum.KeyCode.ButtonY;
            }
        };
        [MoveLibrary.MOVES.Block] = {
            keyCodes = {
                [controllingTypes.keyboard] = Enum.KeyCode.F;
                [controllingTypes.gamepad] = Enum.KeyCode.ButtonX;
            }
        }
    }::{
        [any]:{
            keyCodes:{[any]:Enum.KeyCode};
            inputTypes:{[any]:Enum.InputType}
        }
    }

}