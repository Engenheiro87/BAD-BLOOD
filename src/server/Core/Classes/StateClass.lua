local StateClass = {};
StateClass.__index = StateClass;

function StateClass.new(defaultState, stateRoutes) : StateClass_Instance
    local self = setmetatable({}, StateClass);
    
    self.state = defaultState;
    self.stateRoutes = stateRoutes;
    
    return self;
end;

function StateClass.getState(self:StateClass_Instance)

    return self.state;
    
end;

function StateClass.setState(self:StateClass_Instance, newState, ...)

    self.state = newState;
    self:routeFromState(newState, ...);
    
end;

function StateClass.routeFromState(self:StateClass_Instance, state, ...) : ()
    local stateRoutes = self.stateRoutes;
    if not stateRoutes then
        return;
    end;
    local routedMethod = stateRoutes[state];
    if not routedMethod then
        return;
    end;
    routedMethod(self, ...);
end;

function StateClass.getStateEnum(self:StateClass_Instance)

    error("Abstract method StateClass:getStateEnum() wasn't implemented for StateObject = "..tostring(self));
    return;
    
end;


type StateClass_fields = {
    state:any;
    stateRoutes:{[any]:(self:StateClass_Instance)->()}?
};

export type StateClass_Instance = StateClass_fields &
typeof(StateClass);

return StateClass