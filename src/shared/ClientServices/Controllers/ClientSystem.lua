local Players = game:GetService("Players")

local EffectsHandler = require("@ClientServices/Modules/Handlers/EffectsHandler")
local ControllerRegistry = require("@ClientUtils/ControllerRegistry");
local SessionController = require("@Controllers/SessionController")
local Knit = require("@Packages/Knit")
local ControllerFactory = require("@ClientUtils/ControllerFactory");
local CombatController = require("@Controllers/CombatController")
local FighterController = require("@Controllers/FighterController")
local InputController = require("@Controllers/InputController")
local MovementController = require("@Controllers/MovementController")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local SignalNames = require("@Shared/Enums/SignalNames")
local types = require("@Shared/Enums/types")
local UIManager = require("@UI")
local ClientSystem = {};
ClientSystem.__index = ClientSystem;

function ClientSystem.new() : ClientSystem_Instance
    local self = setmetatable({}, ClientSystem);
    
    self.session = nil;
    self.localPlayer = Players.LocalPlayer;
    self.localFighter = nil;
    self.knitControllers = {
        NetworkController = Knit.GetController("NetworkController");
    }
    self.descendantsDependencies = {
        knitControllers = self.knitControllers;
        inputController = self.inputController;
        getLocalFighter = function()
            return self.localFighter;
        end;
    };
    self.gameplayControllers = {
        combatController = 
            CombatController.new(self.descendantsDependencies);
        movementController =
            MovementController.new(self.descendantsDependencies);
    };
    self.inputController = InputController.new(
        self.descendantsDependencies,
        self.gameplayControllers
    );
    self.uiManager = UIManager.new({
        inputController = self.inputController
    });
    self.signalRoutes = {
        [SignalNames.SessionSnapshot] = self.onSessionSnapshot;
        [SignalNames.InstanceSignal] = self.onInstanceSignal;
        [SignalNames.LivingSignal] = self.onLivingSignal;
        [SignalNames.PlayerSignal] = self.onPlayerSignal;
        [SignalNames.FighterSignal] = self.onFighterSignal;
        [SignalNames.EventSignal] = self.onEventSignal;
        [SignalNames.RagdollSignal] = self.onRagdollSignal;
    };
    self.contextRoutes = {
        [ContextEnums.InstanceCreated] = self.onInstanceCreated;
        [ContextEnums.InstanceDestroyed] = self.onInstanceDestroyed;
        [ContextEnums.InstanceStateChanged] = self.onObjectStateChanged;
        [ContextEnums.BeingDamage] = self.onBeingDamaged;
        [ContextEnums.BeingDeath] = self.onBeingDeath;
        [ContextEnums.setLocalFighter] = self.setLocalFighter;
        [ContextEnums.SetEnabled] = self.setControllerEnabled;
        [ContextEnums.StrikeImpact] = self.onStrikeImpact;
        [ContextEnums.SelfRagdoll] = self.onSelfRagdoll;
    }
    
    return self;
end;

-- LOADING
function ClientSystem.run(self:ClientSystem_Instance)
    
    self:waitForDependencies();
    local networkController = self.knitControllers.NetworkController;
    local finishedLoadingSignal = networkController:get_signal(
        SignalNames.PlayerFinishedLoading
    );
    self:loadSignalRoutes();
    self:loadStarterGui();

    -- telling the server we're ready.
    finishedLoadingSignal:Fire();
end;

function ClientSystem.loadStarterGui(self:ClientSystem_Instance) : ()

    self.uiManager:mountScreen(
        UIManager.SCREENS.movementScreen, 
        nil, 
        self.gameplayControllers.movementController
    );
    
end;

function ClientSystem.waitForDependencies(self:ClientSystem_Instance)
    local localPlayer = self.localPlayer;
    local character;

    if not localPlayer:HasAppearanceLoaded() then
        character = localPlayer.Character or localPlayer.CharacterAdded:Wait();
        character:WaitForChild("HumanoidRootPart");
    end;
end;

function ClientSystem.loadSignalRoutes(self:ClientSystem_Instance)
    local NetworkController = self.knitControllers.NetworkController;
    for signalName, callable in self.signalRoutes do
        local knitSignal = NetworkController:get_signal(signalName);
        knitSignal:Connect(function(...)
            callable(self, ...);
        end);
    end
end;
--

-- SIGNAL ANSWERS
function ClientSystem.routeToContext(self:ClientSystem_Instance, params)    
    local context = params.context;
    local json = params.json;
    local routedCallable = self.contextRoutes[context];
    
    if not routedCallable then
        warn("Couldn't find routed method for context =", context);
        return;
    end;
    routedCallable(self, json);
end;
function ClientSystem.onSessionSnapshot(self:ClientSystem_Instance, snapshot)
    print("received session snapshot =", snapshot);
    local session = ControllerFactory.create(snapshot, self.descendantsDependencies);
    self.session = session;
end;
ClientSystem.onInstanceSignal = ClientSystem.routeToContext;
ClientSystem.onLivingSignal = ClientSystem.routeToContext;
ClientSystem.onPlayerSignal = ClientSystem.routeToContext;
ClientSystem.onFighterSignal = ClientSystem.routeToContext;
ClientSystem.onEventSignal = ClientSystem.routeToContext;
ClientSystem.onRagdollSignal = ClientSystem.routeToContext;

--

-- CONTEXT ANSWERS
function ClientSystem.onInstanceCreated(self:ClientSystem_Instance, json)
    
    local session = self.session;
    -- TODO: Improve parenting system by "deserializing"
    if json._type == types.Fighter then
        session:addFighter(
            json.id, 
            ControllerFactory.create(json, self.descendantsDependencies)
        );
    end;

end;

function ClientSystem.onInstanceDestroyed(self:ClientSystem_Instance, json)

    local _type, id = json._type, json.id;
    local controller = ControllerRegistry.get(
        _type,
        id
    );
    if controller and controller['destroy'] then
        controller:destroy();
    end;

    -- TODO: improve destroying system too
    if _type == types.Fighter then
        self.session:removeFighter(id);
    end;


end;

function ClientSystem.onObjectStateChanged(self:ClientSystem_Instance, json) : ()
    local id = json.id;
    local _type = json._type;
    local newState = json.state;
    local controller = ControllerRegistry.get(
        _type,
        id
    );
    if not controller then
        return;
    end;

    if not controller['setState'] then
        warn("[SET CONTROLLER STATE]: Controller doesn't have method 'setState', _type =", _type);
        return;
    end;

    controller:setState(newState);
end;

function ClientSystem.onBeingDamaged(self:ClientSystem_Instance, json)
    
    local _type, id = json._type, json.id;
    local controller = ControllerRegistry.get(
        _type,
        id
    );
    if controller and controller['setHealth'] then
        controller:setHealth(json.health);
    end;
    
end;

function ClientSystem.onBeingDeath(self:ClientSystem_Instance, json)
    
    local _type, id = json._type, json.id;
    local controller = ControllerRegistry.get(
        _type,
        id
    );
    if controller and controller['kill'] then
        controller:kill();
    end;
    
end;

function ClientSystem.setLocalFighter(self:ClientSystem_Instance, json)

    local fighterId = json.fighterId;
    local fighterController = fighterId and ControllerRegistry.get(
        types.Fighter,
        fighterId
    );

    -- a new fighter was set in the server for this player
    -- but the controller doesn't exist yet.
    if fighterId and not fighterController then
        warn("Couldn't find Local Fighter Controller instance with ID=", fighterId);
        return;
    end;

    self:setLocalFighterController(fighterController);

end;

function ClientSystem.setControllerEnabled(self:ClientSystem_Instance, json)
    local controllerId = json.id;
    local controllerType = json._type;
    local enabled = json.enabled;
    if enabled == nil then
        return;
    end;
    local controller = ControllerRegistry.get(
        controllerType,
        controllerId
    );
    if not controller then
        warn("[SET CONTROLLER ENABLED]: Couldn't find controller with _type ="..controllerType.." and id ="..controllerId);
        return;
    end;
    if not controller['setEnabled'] then
        warn("[SET CONTROLLER ENABLED]: Controller doesn't have 'setEnabled' method. type =", controllerType);
        return;
    end;
    controller:setEnabled(enabled);
end;

function ClientSystem.onStrikeImpact(self:ClientSystem_Instance, json) : ()
    local localFighterId = self.localFighter and self.localFighter.id;
    local amInvolved = 
        localFighterId and
        (json.attackerId == localFighterId or
        json.victimId == localFighterId);
    
    json.localFighterId = localFighterId;

    if amInvolved and json.freezeEnd then
        self.gameplayControllers.movementController:freezeCharacter(
            json.freezeEnd
        );
    end;
    EffectsHandler.onStrikeImpact(json);
end;

function ClientSystem.onSelfRagdoll(self:ClientSystem_Instance, json) : ()
    local serverEndTime = json.serverEndTime;
    local delta = serverEndTime and serverEndTime - workspace:GetServerTimeNow();
    local lockRagdoll = json.lockRagdoll;
    local movementController = self.gameplayControllers.movementController;
    if delta and delta<=0 then
        return;
    end;
    if not movementController then
        return;
    end;
    movementController:setRagdollEnabled(
        true,
        lockRagdoll,
        delta
    );
end;

-- END OF CONTEXT ANSWERS

-- CLIENT SYSTEM METHODS
function ClientSystem.setLocalFighterController(self:ClientSystem_Instance, fighterController)

    local inputController = self.inputController;
    local previousFighter:FighterController.FighterController_Instance? = 
        self.localFighter;
    
    -- cleans previous fighter
    if previousFighter then
        self.uiManager:unmountScreen(previousFighter.id);
        previousFighter:setAsLocal(false);
    end

    -- starts new one
    if fighterController then
        fighterController:setAsLocal(true);
        self.uiManager:mountScreen(
            UIManager.SCREENS.combatScreen,
            fighterController.id,
            self.gameplayControllers.combatController
        );
    end;

    inputController:setContext(
        fighterController and ContextEnums.InputControllerContexts.FighterOn
        or ContextEnums.InputControllerContexts.Default
    );
    self.localFighter = fighterController;

end;
--

type ClientSystem_fields = {
    session:SessionController.SessionController_Instance;
    localPlayer:Player;
    signalRoutes:{[any]:(any)->(any)};
    knitControllers:{[string]:any};
    contextRoutes:{[string]:any};
    localFighter:FighterController.FighterController_Instance?;
    inputController:InputController.InputController_Instance;
    descendantsDependencies:{[string]:any};
    uiManager:UIManager.UIManager_Instance;
};

export type ClientSystem_Instance = ClientSystem_fields &
typeof(ClientSystem);

return ClientSystem
