local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
local Buttons = require("@UI/Components/Buttons")
local UIConstraints = require("@UI/Components/UIConstraints")
local ArcadeStyle = require("@UI/Libraries/Styles/ArcadeStyle")
local UIContract = require("@UI/Libraries/UIContract")

const BUTTONS_DATA = {
    -- DOWN
    {
        moveId = MoveLibrary.MOVES.Punch;
        position = UDim2.fromScale(.5,.85),
        style = ArcadeStyle.gamepadButtonDown;
    };
    -- UP
    {
        moveId = MoveLibrary.MOVES.HighKick;
        position = UDim2.fromScale(.5,.15),
        style = ArcadeStyle.gamepadButtonUp;
    };
    -- RIGHT
    {
        moveId = MoveLibrary.MOVES.LowKick;
        position = UDim2.fromScale(.85, .5),
        style = ArcadeStyle.gamepadButtonRight;
    };
    -- LEFT
    {
        moveId = MoveLibrary.MOVES.Block;
        position = UDim2.fromScale(.15, .5),
        style = ArcadeStyle.gamepadButtonLeft,
        methodName = "promptDefense";
    }
};

return function(
        contract:UIContract.fusionContract,
        dependencies
    )

    local combatController = dependencies.combatController;
    local scope = contract.scope;

    local handler = scope:New("Frame"){
        AnchorPoint = UIConstraints.ANCHOR_POINTS.bottomRight;
		Position = UDim2.fromScale(1, .7);
		Name = "MobileCombat";
		Size = UDim2.fromScale(.35,.35);
		BackgroundTransparency = 1;
        Visible = contract.scope:Computed(function(use): unknown
            local preferredInput = 
                use(dependencies.managerDependencies.flags.preferredInput);
            return preferredInput == Enum.PreferredInput.Touch;
        end);
        [contract.children] = {
            UIConstraints.aspectRatio(scope);
        }
    };

    for _, data in BUTTONS_DATA do

        local btn= Buttons.gamepadStyle(
            contract, 
            data.position, 
            {
                onActivated = function()
                    combatController[data.methodName or "promptAttack"](
                        combatController,
                        data.moveId
                    )
                end
            },
            data.icon,
            data.style
        );
        btn.Parent = handler;
        
    end;

    return handler;

end;
