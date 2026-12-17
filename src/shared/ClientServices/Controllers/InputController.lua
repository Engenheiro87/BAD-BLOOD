local BindedAction = require("@Controllers/BindedAction")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local InputController = {};
InputController.__index = InputController;

function InputController.new() : InputController_Instance
    local self = setmetatable({}, InputController);
    
    self.context = ContextEnums.InputControllerContexts.Default;
    self.bindedActions = {};

    return self;
end;

function InputController.getBindedActionsFromContext(
        self:InputController_Instance, 
        context
    ):{[string]:{BindedAction.BindedAction_Instance}}
    return self.bindedActions[context] or self:createContext(context);
end;

function InputController.setContext(self:InputController_Instance, newContext)

    local oldContext = self:getContext();

    if oldContext == newContext then
        return;
    end;
    
    local oldActions = self:getBindedActionsFromContext(oldContext);
    local newActions = self:getBindedActionsFromContext(newContext);

    self:setActionsEnabled(oldActions, false);
    self:setActionsEnabled(newActions, true);

    self.context = newContext;

end;

function InputController.setActionsEnabled(
        self:InputController_Instance, 
        bindedList:{BindedAction.BindedAction_Instance}, 
        enabled
    )
    for _, action:BindedAction.BindedAction_Instance in bindedList do
        action:setEnabled(enabled);
    end;
end;

function InputController.getContext(self:InputController_Instance)
    return self.context;
end;

function InputController.createContext(self:InputController_Instance, context)
    local newActionsList = {};
    self.bindedActions[context] = newActionsList;
    return newActionsList;
end;

function InputController.addActionToContexts(
        self:InputController_Instance, 
        contexts:{any}, 
        bindedAction:BindedAction.BindedAction_Instance
    )
    for _, context in contexts do
	    local bindedContexts = 
		self:getBindedActionsFromContext(context);

	    -- Adds the binded action to the context list
	    table.insert(bindedContexts, bindedAction);
    end;
    
end;

function InputController.removeActionFromContexts(self:InputController_Instance, contexts:{any}, bindedAction)
    for _, context in contexts do
	    local bindedContexts = self:getBindedActionsFromContext(context);
	    if not bindedContexts then
		return;
	    end;

	    local found = table.find(bindedContexts, bindedAction);
	    if not found then
		return;
	    end;
	    table.remove(bindedContexts, found);
    end;
end;

type InputController_fields = {
    context:any;
    bindedActions:{[any]:{[Enum.KeyCode]:BindedAction.BindedAction_Instance}};
};

export type InputController_Instance = InputController_fields &
typeof(InputController);

return InputController
