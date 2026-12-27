local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local Log = require("@Server/Logs/Classes/Log")
local types = require("@Shared/Enums/types")
local LoggingService = {};
local self = LoggingService;

function LoggingService.logFighterHit(
        attacker, 
        victim,
        damageTaken:number
    )

    local currentLogId = victim.lastHitLogId;
    local currentLog = currentLogId and self.getLog(currentLogId);
    local data = {};
    if currentLog then
        data = currentLog:getData();
    else
        local newLog = Log.new(
            Log.LOG_TYPES.FighterHit, 
            data
        );
        currentLogId = newLog.id;
    end;
    
    data.attackerId = attacker.id;
    data.victimId = victim.id;
    data.damageTaken = damageTaken;

    victim.lastHitLogId = currentLogId;
    
end;

function LoggingService.getLog(logId) : Log.Log_Instance?

    return ObjectRegistry.get(
        types.Log,
        logId
    );
    
end;

return LoggingService;
