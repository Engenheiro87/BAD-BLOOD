local StateClass = {};
StateClass.__index = StateClass;

function StateClass.new(defaultState) : StateClass_Instance
    local self = setmetatable({}, StateClass);
    
    self.state = defaultState;
    
    return self;
end;

function StateClass.getState(self:StateClass_Instance)

    return self.state;
    
end;

function StateClass.setState(self:StateClass_Instance, newState)

    self.state = newState;
    
end;

function StateClass.getStateEnum(self:StateClass_Instance)

    error("Abstract method StateClass:getStateEnum() wasn't implemented for StateObject = "..tostring(self));
    return;
    
end;


type StateClass_fields = {
    state:any
};

export type StateClass_Instance = StateClass_fields &
typeof(StateClass);

return StateClass