local BindedAction = {};
BindedAction.__index = BindedAction;

function BindedAction.new(params:bindedParams) : BindedAction_Instance
    local self = setmetatable({}, BindedAction);
    
    self.onStart = params.onStart;
    self.onEnd = params.onEnd;
    self.cooldown = params.cooldown;
    self.cooldownEnd = 0;
    self.lastCall = 0;
    self.connectedKeyCodes = params.keyCodes or {};
    self.connectedInputTypes = params.inputTypes or {};
    self.preValidation = params.preValidation;

    return self;
end;

function BindedAction.setCooldownEndTime(self:BindedAction_Instance, endTime)
    self.cooldownEnd = endTime;
end;

function BindedAction.runStart(self:BindedAction_Instance)
    local method = self.onStart;
    local function setCooldownTime(cTime)
	    self:setCooldownEndTime(cTime);
    end;
    if method then
        method(setCooldownTime);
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
    local cooldownEndTime = self.cooldownEnd;
    if cooldownEndTime <=0 then
        return false;
    end;
    return workspace:GetServerTimeNow()<=cooldownEndTime;
end;

export type bindedParams = {
    onStart:(any)->(any)?;
    onEnd:(any)->(any)?;
    cooldown:number?;
    preValidation:()->(boolean)?;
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
    preValidation:()->(boolean)?;
    cooldownEnd:number;
};

export type BindedAction_Instance = BindedAction_fields &
typeof(BindedAction);

return BindedAction
