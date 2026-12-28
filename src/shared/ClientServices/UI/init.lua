local CombatUI = require("@UI/Screens/CombatScreen")
const SCREENS = {
    combatScreen = 0;
};
const SCREEN_ROUTER = {
    [SCREENS.combatScreen] = CombatUI;
};

local UI = {
    INITIALIZED = false;
    SCREENS = SCREENS;

    Instantiated = {};
};
local self = UI;

function UI.init()
    if self.INITIALIZED then
        return;
    end;
    self.INITIALIZED = true;
end;

-- INTERNAL
function UI.getScreenModule(screenId)
    return SCREEN_ROUTER[screenId];
end;
--

-- API
function UI.getMountedScreen(screenId)
    return self.Instantiated[screenId];
end;
function UI.mountScreen(screenId, name, ...)

    local screen = self.getScreenModule(screenId);
    if not screen then
        warn(`[UI]: Could not find screen module for screen id = {screenId}`);
        return;
    end;

    local mounted = screen.mount(...);
    if name then
    	self.Instantiated[name] = mounted;
    end;
    return mounted;
    
end;
function UI.unmountScreen(instantiatedId)
    local screen = self.getMountedScreen(instantiatedId);
    if screen then
        screen.unmount();
    end;
    self.Instantiated[instantiatedId] = nil;
end;
--

return UI;
