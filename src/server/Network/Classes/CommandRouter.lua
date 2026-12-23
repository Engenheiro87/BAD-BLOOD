local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local Channel = require("@NetworkApp/Classes/Channel")
local PlayerObject = require("@PlayersApp/Classes/PlayerObject")
local types = require("@Shared/Enums/types")
local CommandRouter = {};
CommandRouter.__index = CommandRouter;

function CommandRouter.new(routes:{[any]:route}, enabled:boolean?) : CommandRouter_Instance
    local self = setmetatable({}, CommandRouter);
    
    self.enabled = if enabled ~= nil then enabled else true;
    self.routes = routes or {}::{[any]:route};
    
    return self;
end;

function CommandRouter._init(self:CommandRouter_Instance)
    
    local routes = self.routes;
    for signalName, route in routes do

        local respectiveChannel = ObjectRegistry.get(
            types.Channel,
            signalName
        )::Channel.Channel_Instance?;
        local contextRouter = route.contextRouter;

        if not respectiveChannel then
            warn("Couldn't find routed channel \""..signalName.."\"!");
            continue;
        end;

        respectiveChannel:connect(
            "signalAnswer", 
            function(player:PlayerObject.PlayerObject_Instance, params)
                return self:routeConfiguration(signalName, route, player, params, contextRouter);
            end
        );

        respectiveChannel:set_route(
            function(player:PlayerObject.PlayerObject_Instance, params:params)
                return self:routeConfiguration(signalName, route, player, params, contextRouter);
            end 
        );
        
    end;

end;

function CommandRouter.setEnabled(self:CommandRouter_Instance, enabled)
    self.enabled = enabled;
end;

function CommandRouter.getEnabled(self:CommandRouter_Instance)
    return self.enabled;
end;

function CommandRouter.routeConfiguration(
        self:CommandRouter_Instance,
        signalName,
        route:route, 
        player:PlayerObject.PlayerObject_Instance, 
        params:params, 
        contextRouter
    )

    if not self:getEnabled() then
        return;
    end;

    local method;
    local context = params.context;
    if contextRouter then
        method = contextRouter(params);
    else
        method = route.contexts[context];
    end;

    if not method then
        warn("Couldn't find method for context = "..tostring(context).." in signal = "..tostring(signalName));
        return;
    end;

    return method(self, player, params.json);
                
end;

export type json = {[string]:any};
export type params = {
    context:any;
    json:json;
};
export type route = {
    contexts:{[any]:(PlayerObject.PlayerObject_Instance, json)->(any)};
    contextRouter:((params:params)->((player:PlayerObject.PlayerObject_Instance, json:json)->(any)))?;
};

type CommandRouter_fields = {
    enabled:boolean;
    routes:{[any]:route};
};

export type CommandRouter_Instance = CommandRouter_fields &
typeof(CommandRouter);

return CommandRouter
