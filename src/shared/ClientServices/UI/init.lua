local Fusion = require("@Packages/Fusion")
local UIContract = require("@UI/Libraries/UIContract")
local CombatUI = require("@UI/Screens/CombatScreen")
local MovementScreen = require("@UI/Screens/MovementScreen")

const SCREENS = {
    combatScreen = 0;
    movementScreen = 1;
};
const SCREEN_ROUTER = {
    [SCREENS.combatScreen] = CombatUI;
    [SCREENS.movementScreen] = MovementScreen;
};

local UIManager = {
    SCREENS = SCREENS;
};
UIManager.__index = UIManager;

function UIManager.new(dependencies) : UIManager_Instance
    local self = setmetatable({}, UIManager);
    
    self.localContract = UIContract.createContract();
    self.dependencies = dependencies;
    self.flags = {
        preferredInput = self.localContract.scope:Value(
            dependencies.inputController:getPreferredInput()
        );
    };
    self.instantiated = {};
    self.connections = {};
    
    self:_init();

    return self;
end;

function UIManager._init(self:UIManager_Instance) : ()
    self:_connectEvents();
end;

function UIManager._connectEvents(self:UIManager_Instance) : ()
    local connections = self.connections;
    connections['inputWatch'] = self.dependencies.inputController.onInputSwitch:Connect(function(newInput)
	self.flags.preferredInput:set(newInput);
    end);
end;

-- INTERNAL
function UIManager.getScreenModule(screenId)
    return SCREEN_ROUTER[screenId];
end;
--

-- API
function UIManager.getMountedScreen(self:UIManager_Instance, screenId)
    return self.instantiated[screenId];
end;

function UIManager.mountScreen(
        self:UIManager_Instance,
        screenId, 
        name, ...
    )

    local screen = UIManager.getScreenModule(screenId);
    if not screen then
        warn(`[UI]: Could not find screen module for screen id = {screenId}`);
        return;
    end;

    local mounted = screen.mount(
        {
            flags = self.flags;
        },
        ...
    );
    if name then
    	self.instantiated[name] = mounted;
    end;
    return mounted;
    
end;
function UIManager.unmountScreen(self:UIManager_Instance, instantiatedId)
    local screen = self:getMountedScreen(instantiatedId);
    if screen then
        screen.unmount();
    end;
    self.instantiated[instantiatedId] = nil;
end;
--

type UIManager_fields = {
    dependencies:{[string]:any};
    flags:{[string]:typeof(Fusion.Value(...))};
    instantiated:{[any]:any};
    connections:{[string]:RBXScriptConnection};
    localContract:UIContract.fusionContract;
};
export type UIManager_Instance = UIManager_fields &
typeof(UIManager);

return UIManager;
