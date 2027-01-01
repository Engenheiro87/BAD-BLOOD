local HttpService = game:GetService("HttpService")

local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local types = require("@Shared/Enums/types")
local Log = {
    LOG_TYPES = {
        FighterHit = 0;
    }
};
Log.__index = Log;

function Log.new(logType, data:{[string]:any}) : Log_Instance
    local self = setmetatable({}, Log);
    
    self._type = types.Log;
    self.id = HttpService:GenerateGUID();
    self.logType = logType;
    ObjectRegistry.register(
        self._type,
        self.id,
        self
    );
    self.data = data;
    
    return self;
end;

function Log.getData(self:Log_Instance) : ({[string]:any})
    return self.data;
end;

function Log.destroy(self:Log_Instance) : ()
    ObjectRegistry.unregister(
        self._type,
        self.id
    );
end;

type Log_fields = {
    _type:any;
    id:string;
    logType:any;
    data:{[string]:any};
};

export type Log_Instance = Log_fields &
typeof(Log);

return Log