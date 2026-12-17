local TextChatService = game:GetService("TextChatService")
local chatInputBarConfig = TextChatService:WaitForChild("ChatInputBarConfiguration")

local UserInputService = game:GetService("UserInputService")
local BindedAction = {};
BindedAction.__index = BindedAction;

function BindedAction.new(params:bindedParams) : BindedAction_Instance
    local self = setmetatable({}, BindedAction);
    
    self.enabled = if params.enabled == nil then true else params.enabled;
    self.onStart = params.onStart;
    self.onEnd = params.onEnd;
    self.cooldown = params.cooldown;
    self.lastCall = 0;
    self.connectedKeyCodes = params.keyCodes or {};
    self.usesTouch = params.usesTouch ~= nil and params.usesTouch or false;
    self.connectedInputTypes = params.inputTypes or {};
    self.connections = {};
    print("created bindedAction with enabled =", self.enabled);

    self:_init(params);
    
    return self;
end;

function BindedAction._init(self:BindedAction_Instance, params:bindedParams)

    local connections = self.connections;

    -- KEY CODE BASED INPUT
    connections["inputBegan"] = UserInputService.InputBegan:Connect(function(inputObject: InputObject, processed: boolean)

        local ignoreInput = self:shouldIgnoreInput(
            self.onStart,
            inputObject, 
            processed,
            true
        );
        
        if ignoreInput then
            return;
        end;

        self.lastCall = tick();
        
        self.onStart();
        
    end);

    connections["inputEnded"] = UserInputService.InputEnded:Connect(function(inputObject: InputObject, processed: boolean)

        local ignoreInput = self:shouldIgnoreInput(
            self.onEnd, 
            inputObject, 
            processed, 
            false
        );
        
        if ignoreInput then
            return;
        end;
        
        self.onEnd();
        
    end);
    -----
    
end;

function BindedAction.shouldIgnoreInput(
        self:BindedAction_Instance,
        necessaryMethod,
        inputObject:InputObject, 
        processed:boolean, 
        considerCooldown:boolean
    )
    return
	not necessaryMethod or
	processed or
	not self:getEnabled() or
	(considerCooldown and self:isOnCooldown()) or
	not self:isInputConnected(inputObject) or
	BindedAction.isFocusedOnChat() or
	UserInputService:GetFocusedTextBox();
end;

function BindedAction.isInputConnected(self:BindedAction_Instance, inputObject:InputObject)
    local connectedKeys = self.connectedKeyCodes;
    local connectedTypes = self.connectedInputTypes;
    return table.find(connectedKeys, inputObject.KeyCode) or table.find(connectedTypes, inputObject.UserInputType);
end;

function BindedAction.addKeyCode(self:BindedAction_Instance, keyCode:Enum.KeyCode)
    local connectedKeyCodes = self.connectedKeyCodes;
    if not table.find(connectedKeyCodes, keyCode) then
        table.insert(connectedKeyCodes, keyCode);
    end;
end;

function BindedAction.addInputType(self:BindedAction_Instance, inputType:Enum.UserInputType)
    local connectedInputTypes = self.connectedInputTypes;
    if not table.find(connectedInputTypes, inputType) then
        table.insert(connectedInputTypes, inputType);
    end;
end;

function BindedAction.removeKeyCode(self:BindedAction_Instance, keyCode:Enum.KeyCode)
    local connectedKeyCodes = self.connectedKeyCodes;
    local found = table.find(connectedKeyCodes, keyCode);
    if found then
        table.remove(connectedKeyCodes, found);
    end;
end;

function BindedAction.removeInputType(self:BindedAction_Instance, inputType:Enum.UserInputType)
    local connectedInputTypes = self.connectedInputTypes;
    local found = table.find(connectedInputTypes, inputType);
    if found then
        table.remove(connectedInputTypes, found);
    end;
end;

function BindedAction.isOnCooldown(self:BindedAction_Instance)
    local cooldown = self.cooldown;
    local lastCall = self.lastCall or 0;
    return cooldown and tick()-lastCall<=cooldown;
end;

function BindedAction.setEnabled(self:BindedAction_Instance, enabled:boolean)
    self.enabled = enabled;
end;

function BindedAction.getEnabled(self:BindedAction_Instance)
    return self.enabled;
end;

-- @staticmethods

function BindedAction.isFocusedOnChat()

    return chatInputBarConfig.IsFocused;

end;


export type bindedParams = {
    enabled:boolean?;
    onStart:(any)->(any)?;
    onEnd:(any)->(any)?;
    cooldown:number?;
    keyCodes:{Enum.KeyCode}?;
    inputTypes:{Enum.UserInputType}?;
}

type BindedAction_fields = {
    enabled:boolean;
    onStart:(any)->(any)?;
    onEnd:(any)->(any)?;
    cooldown:number?;
    lastCall:number;
    connectedKeyCodes:{Enum.KeyCode};
    connectedInputTypes:{Enum.UserInputType};
    connections:{[string]:RBXScriptConnection};
};

export type BindedAction_Instance = BindedAction_fields &
typeof(BindedAction);

return BindedAction
