local TextChatService = game:GetService("TextChatService")
local chatInputBarConfig = TextChatService:WaitForChild("ChatInputBarConfiguration")

local UserInputService = game:GetService("UserInputService")
local CombatControls = require("@Modules/Input/Controls/CombatControls");
local MovementControls = require("@Modules/Input/Controls/MovementControls");
local BindedAction = require("@Modules/Input/BindedAction");
local Signal = require("@Packages/_Index/sleitnick_comm@1.0.1/Signal")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local InputController = {};
InputController.__index = InputController;

function InputController.new(dependencies, gameplayControllers) : InputController_Instance
    local self = setmetatable({}, InputController);
    
    self.context = ContextEnums.InputControllerContexts.Default;
    self.bindedActions = {};
    self.connections = {};
    self.dependencies = dependencies;
    self.gameplayControllers = gameplayControllers;
    self.preferredInput = UserInputService.PreferredInput;

    self.onInputSwitch = Signal.new();

    self:_init();

    return self;
end;

function InputController._init(self:InputController_Instance)

    self:_connectEvents();
    CombatControls.connect(
        self, 
        self.dependencies,
        self.gameplayControllers
    );
    MovementControls.connect(
	    self,
	    self.dependencies,
	    self.gameplayControllers
    );

end;

function InputController._connectEvents(self:InputController_Instance)
    local connections = self.connections;

    connections["preferredInputWatch"] = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function(...)
        self.preferredInput = UserInputService.PreferredInput;
        self.onInputSwitch:Fire(self.preferredInput);
    end);
    
    -- KEY CODE BASED INPUT
    connections["inputBegan"] = UserInputService.InputBegan:Connect(function(inputObject: InputObject, processed: boolean)
    
        if processed or InputController.isFocusedOnChat() then
            return;
        end;
    
        local currentContext = self:getContext();
        local actionList = self:getBindedActionsFromContext(
            currentContext
        );
    
        for _, action:BindedAction.BindedAction_Instance in actionList do
    
            local ignore = self:shouldIgnoreAction(
                action, 
                inputObject, 
                "onStart", 
                true
            );
    
            if ignore then
                continue;
            end;
    
            task.spawn(function()
                action:runStart();
            end)
            
        end;
        
    end);
    
    connections["inputEnded"] = UserInputService.InputEnded:Connect(function(inputObject: InputObject, processed: boolean)
    
        if processed or InputController.isFocusedOnChat() then
            return;
        end;
    
        local currentContext = self:getContext();
        local actionList = self:getBindedActionsFromContext(
            currentContext
        );
    
        for _, action:BindedAction.BindedAction_Instance in actionList do 
    
            local ignore = self:shouldIgnoreAction(
                action, 
                inputObject, 
                "onEnd", 
                false
            );
    
            if ignore then
                continue;
            end;
    
            task.spawn(function()
                action:runEnd();
            end)
            
        end;
        
        
    end);
    
end;

function InputController.getPreferredInput(self:InputController_Instance) : (Enum.PreferredInput)
    return self.preferredInput;
end;

function InputController.shouldIgnoreAction(
        self:InputController_Instance,
        action:BindedAction.BindedAction_Instance,
        inputObject:InputObject, 
        necessaryMethod:string,
        considerCooldown:boolean
    )
    local preValidation = action.preValidation;
    return
        (considerCooldown and action:isOnCooldown()) or
        not action:isInputConnected(inputObject) or
        not action[necessaryMethod] or
        (preValidation and not preValidation());
end;

function InputController.isFocusedOnChat()

    return chatInputBarConfig.IsFocused or
        UserInputService:GetFocusedTextBox()~=nil;

end;

function InputController.getBindedActionsFromContext(
        self:InputController_Instance, 
        context
    ):{[string]:{BindedAction.BindedAction_Instance}}
    return self.bindedActions[context] or self:createContext(context);
end;

function InputController.setContext(self:InputController_Instance, newContext)
    self.context = newContext;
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
		    continue;
	    end;

	    local found = table.find(bindedContexts, bindedAction);
	    if not found then
		    continue;
	    end;
	    table.remove(bindedContexts, found);
    end;
end;

type InputController_fields = {
    context:any;
    bindedActions:{[any]:{[Enum.KeyCode]:BindedAction.BindedAction_Instance}};
    connections:{[string]:RBXScriptConnection};
    dependencies:{any};
    gameplayControllers:{[string]:any};
    preferredInput:Enum.PreferredInput;
    onInputSwitch:typeof(Signal.new(...));
};

export type InputController_Instance = InputController_fields &
typeof(InputController);

return InputController
