local CommandRouter = require("@NetworkApp/Classes/CommandRouter")
local PlayerObject = require("@PlayersApp/Classes/PlayerObject")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local SignalNames = require("@Shared/Enums/SignalNames")
local InheritanceHandler = require("@Shared/Systems/InheritanceHandler")
local CombatCR = {};
CombatCR.__index = CombatCR;
InheritanceHandler.inheritMethods(CombatCR, CombatCR, {CommandRouter});

function CombatCR.new(enabled:boolean?) : CombatCR_Instance
    local self = InheritanceHandler.inheritAttributes(
        {}, 
        CombatCR, 
        {
            CommandRouter.new()
        }
    )::CombatCR_Instance;

    self.routes = {
        [SignalNames.FighterSignal] = {
	        contexts = {
		        [ContextEnums.FighterStrike] = self.onFighterStrike;
	        }
        }
    }

    self:_init();
    
    return self;
end;

function CombatCR.onFighterStrike(
        self:CombatCR_Instance, 
        player:PlayerObject.PlayerObject_Instance, 
        json
    )
    print("received strike request, player =", player, " json =", json);
    return 67;
end;

type CombatCR_fields = {};

export type CombatCR_Instance = CombatCR_fields &
typeof(CombatCR)&
CommandRouter.CommandRouter_Instance;

return CombatCR
