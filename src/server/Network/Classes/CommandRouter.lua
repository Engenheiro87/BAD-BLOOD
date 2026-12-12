local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local types = require("@Shared/Enums/types")
local CommandRouter = {};
CommandRouter.__index = CommandRouter;

function CommandRouter.new(match, dependencies)
    local self = setmetatable({}, CommandRouter);

    self.match = match;
    self.dependencies = dependencies;
    self.enabled = true;

    self.routes = {
        -- [SignalNames.FireArtillery] = {
        --     name = "match_fire";
	    --     onCall = "fire_artillery";
        -- }
    };

    self:_connect_routers();
    
    return self;
end;

function CommandRouter._connect_routers(self:CommandRouter_Instance)
    local routes = self.routes;
    for signalName, callDetail in routes do

        local channel = ObjectRegistry.get(types.Channel, signalName);
        if not channel then
            warn("Couldn't find channel \""..signalName.."\"!");
            continue;
        end;

        if callDetail.onSignal then
            channel:connect(
                callDetail.name,
                function(player, props)

                    if not self.enabled then
                        return;
                    end;

                    return self[callDetail.onSignal](self, player, props);
            
                end
            );
        elseif callDetail.onCall then
                channel:set_route(function(player, props)
                    
                    if not self.enabled then
                        return;
                    end;

                    return self[callDetail.onCall](self, player, props);
                end);
            end;
    end;
        
end;

function CommandRouter:set_enabled(enabled:boolean)
    self.enabled = enabled;
end;

type CommandRouter_fields = {
    match:any;
    dependencies:{};
    enabled:boolean;
    routes:{[any]:{any}}
};

export type CommandRouter_Instance = CommandRouter_fields & typeof(CommandRouter);

return CommandRouter
