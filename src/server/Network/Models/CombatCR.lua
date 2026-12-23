local Fighter = require("@CombatApp/Classes/Fighter")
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
		        [ContextEnums.FighterBlock] = self.onFighterBlock;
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

    local fighter:Fighter.Fighter_Instance? = player.fighter;
    local moveId = json.moveId;
    if not fighter then
        warn("Player \""..player.name.."\" has no fighter instance associated with it.");
        return;
    elseif not moveId then
        warn("onFighterStrike call didn't provide a moveId. Json =", json);
        return;
    end;
    
    return fighter:attack(moveId);
end;

function CombatCR.onFighterBlock(
        self:CombatCR_Instance, 
        player:PlayerObject.PlayerObject_Instance, 
        json
    )

    local fighter:Fighter.Fighter_Instance? = player.fighter;
    local moveId = json.moveId;
    if not fighter then
        warn("Player \""..player.name.."\" has no fighter instance associated with it.");
        return;
    elseif not moveId then
        warn("onFighterBlock call didn't provide a moveId. Json =", json);
        return;
    end;
    
    return fighter:block(moveId);
end;


type CombatCR_fields = {};

export type CombatCR_Instance = CombatCR_fields &
typeof(CombatCR)&
CommandRouter.CommandRouter_Instance;

return CombatCR
