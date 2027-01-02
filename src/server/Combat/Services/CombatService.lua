local StarterPlayer = game:GetService("StarterPlayer")

local HitBox = require("@CombatApp/Classes/HitBox")
local SafeZoneService = require("@CombatApp/Services/SafeZoneService")
local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local Physics = require("@CoreApp/Services/Physics")
local CombatStoreAPI = require("@DataStoreApp/Models/CombatStoreAPI")
local ReplicationService = require("@NetworkApp/Services/ReplicationService")
local LoggingService = require("@Server/Logs/Services/LoggingService")
local ContextEnums = require("@Shared/Enums/ContextEnums")
local SignalNames = require("@Shared/Enums/SignalNames")
local States = require("@Shared/Enums/States")
local types = require("@Shared/Enums/types")
local Constraints = require("@Shared/Libraries/Constraints")
local MoveLibrary = require("@Shared/Libraries/MoveLibrary")
local RagdollService = require("@Shared/Systems/RagdollService")
local CombatService = {
    DEFAULT_SPEED = StarterPlayer.CharacterWalkSpeed;
    FREEZE_DURATION = 0.25;
};

function CombatService.getImpactType(impactData:impactData)

    local momentum = impactData.hitTime<=impactData.criticalEnd;
    local damageTaken = impactData.damageTaken;
    return 
        if momentum and (damageTaken and damageTaken > 5) then
            types.impactTypes.critical
        else
            types.impactTypes.normal;
    
end;

function CombatService.ragdollFighter(fighter, duration, checker)
	if not RagdollService.RAGDOLL_RELEASED then
		return;
	end;
    local isLocked = not duration;
    local endTime = not isLocked and
        workspace:GetServerTimeNow()+duration;

    local player = fighter.player;
    local isBot = not player;
    if isBot then
        local botModel = fighter:get_model();
        local ragdoll = botModel and 
            RagdollService.getRig(fighter:get_model());
        if ragdoll then
            RagdollService.setRagdollEnabled(ragdoll, true, isLocked);
            if duration then
                task.delay(duration, function()
                    if checker and not checker() then
                        return;
                    end;
                    RagdollService.setRagdollEnabled(ragdoll, false);
                end);
            end;
        end;
        return;
    end;
    ReplicationService.fireTo(
        player,
        SignalNames.RagdollSignal,
        {
            context = ContextEnums.SelfRagdoll,
            json = {
                serverEndTime = endTime;
                lockRagdoll = isLocked;
            }
        }
    );
end;

function CombatService.hitFreeze(
        attacker,
        victim,
        params
    ) : number

    local impactForce = params.impactForce;
    local totalDuration = impactForce*CombatService.FREEZE_DURATION;
    local freezeEnd = workspace:GetServerTimeNow()+totalDuration;

    CombatService.freezeFighter(attacker, true);
    CombatService.freezeFighter(victim, true);
    task.delay(totalDuration, function()
        CombatService.freezeFighter(attacker, false);
        CombatService.freezeFighter(victim, false);
    end);

    return freezeEnd;

end;

function CombatService.freezeFighter(fighter, frozen:boolean)
    fighter:setImmortal(frozen);
    -- REMOVED DUE TO NETWORK PROBLEMS: 
    -- fighter:set_anchored(frozen);
end;

function CombatService.onFighterHit(hitboxCallbackParams:HitBox.hitboxParams)
    
    -- constants
    local headshotDamage = Constraints.MULTIPLIERS.HEADSHOT_DAMAGE;

    -- variables from hitbox
    local part = hitboxCallbackParams.part;
    local otherFighter = hitboxCallbackParams.object;
    local activateCallParams = hitboxCallbackParams.activateCallParams;
    local collisionCFrame = hitboxCallbackParams.roughCollisionCFrame;

    -- variables evaluated here
    local otherRoot:BasePart? = otherFighter and otherFighter:get_root();

    local moveId = activateCallParams.moveId;
    local moveData:MoveLibrary.moveData? = moveId and MoveLibrary.MoveData[moveId];
    local attacker = activateCallParams.attacker;
    local attackerRoot = attacker and attacker:get_root();
    local direction = attackerRoot and attackerRoot.CFrame.LookVector;

    local criticalEnd = activateCallParams.criticalEnd;

    -- pre initialized
    local damageTaken;
    local impactForce;
    local freezeEnd;

    -- validation
    if not otherFighter or 
        otherFighter:getImmortal() or 
        otherFighter:getState() == States.fighterStates.Stunned or
        not otherRoot or
        SafeZoneService.getSafeZoneInPosition(otherRoot.Position) then
        return;
    end;
    if not activateCallParams then
        warn("no activate call parameters received during damage application. hitboxCallbackParams =", hitboxCallbackParams);
        return;
    end;

    -- calls
    damageTaken = otherFighter:take_damage(
        activateCallParams.damage*(part and part.Name == "Head" and headshotDamage or 1)
    );
    impactForce = damageTaken/attacker:getPower();
    freezeEnd = CombatService.hitFreeze(
        attacker,
        otherFighter,
        {
            impactForce = impactForce;
        }
    );
    task.delay(freezeEnd - workspace:GetServerTimeNow(), function()
        Physics.apply_part_impulse(
            otherRoot,
            direction+(moveData and moveData.additionalPush or Vector3.zero),
            impactForce*50
        );
    end);

    LoggingService.logFighterHit(
        attacker,
        otherFighter,
        damageTaken
    );
    
    ReplicationService.fireWithinRadius(
        SignalNames.EventSignal,
        {
            origin = collisionCFrame.Position
        },
        {
            context = ContextEnums.StrikeImpact,
            json = {
                freezeEnd = freezeEnd;
                impactType = CombatService.getImpactType({
                    damageTaken = damageTaken;
                    criticalEnd = criticalEnd;
                    hitTime = hitboxCallbackParams.hitTime
                });
                impactCFrame = collisionCFrame;
                impactForce = .5*impactForce;
                attackerId = attacker.id;
                victimId = otherFighter.id;
            }
        }
    );

end;

function CombatService.applyBalanceSpeed(
        fighter, 
        actionVersion:number, 
        moveId:any
    )

    local moveData = MoveLibrary.MoveData[moveId];
    local speedDecrease = moveData.walkSpeedDecrease;
    local humanoid = fighter:get_humanoid()::Humanoid?;
    
    if not humanoid or 
        not speedDecrease or 
        fighter:getActionVersion()~=actionVersion then
        return;
    end;

    fighter:setWalkSpeed((1-speedDecrease)*CombatService.DEFAULT_SPEED);
    
    task.delay(
        moveData.windUpTime+
        (moveData.damageWindowDuration or moveData.blockWindowDuration) +
        moveData.recoilTime,
        function()
            if not humanoid or fighter:getActionVersion()~=actionVersion then
                return;
            end;
            fighter:setWalkSpeed(CombatService.DEFAULT_SPEED);
        end
    );
    
end;

function CombatService.getFighterById(fighterId)

    return ObjectRegistry.get(
        types.Fighter,
        fighterId
    );
    
end;

function CombatService.onFighterDied(deadFigther)

    local hitLog = deadFigther.lastHitLogId;
    if not hitLog then
        return;
    end;

    local log = LoggingService.getLog(hitLog);
    local logData = log and log:getData();
    
    if not logData then
        return;
    end;

    local killerFighter = CombatService.getFighterById(
        logData.attackerId
    );
    if killerFighter and killerFighter.player then
        CombatService.giveKillsToPlayer(killerFighter.player, 1);
    end;

end;

-- TODO: give death to player.

function CombatService.giveKillsToPlayer(playerObject, killCount)

    CombatStoreAPI.incrementKills(playerObject, killCount);
    
end;



export type impactData = {
    hitTime:number;
    criticalEnd:number;
    damageTaken:number?;
}

return CombatService;
