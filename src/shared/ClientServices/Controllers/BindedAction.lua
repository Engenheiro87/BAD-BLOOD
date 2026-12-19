local BindedAction = {};
BindedAction.__index = BindedAction;

function BindedAction.new(params:bindedParams) : BindedAction_Instance
    local self = setmetatable({}, BindedAction);
    
    self.onStart = params.onStart;
    self.onEnd = params.onEnd;
    self.cooldown = params.cooldown;
    self.lastCall = 0;
    self.connectedKeyCodes = params.keyCodes or {};
    self.connectedInputTypes = params.inputTypes or {};

    return self;
end;

function BindedAction.registerCall(self:BindedAction_Instance)
    self.lastCall = tick();
end;

function BindedAction.runStart(self:BindedAction_Instance, omitCall:boolean?)
    if not omitCall then
	    self:registerCall();
    end;
    local method = self.onStart;
    if method then
        method();
    end;
end;

function BindedAction.runEnd(self:BindedAction_Instance)
    local method = self.onEnd;
    if method then
        method();
    end;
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

export type bindedParams = {
    onStart:(any)->(any)?;
    onEnd:(any)->(any)?;
    cooldown:number?;
    keyCodes:{Enum.KeyCode}?;
    inputTypes:{Enum.UserInputType}?;
}

type BindedAction_fields = {
    onStart:(any)->(any)?;
    onEnd:(any)->(any)?;
    cooldown:number?;
    lastCall:number;
    connectedKeyCodes:{Enum.KeyCode};
    connectedInputTypes:{Enum.UserInputType};
};

export type BindedAction_Instance = BindedAction_fields &
typeof(BindedAction);

return BindedAction
