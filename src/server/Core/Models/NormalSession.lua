local Fighter = require("@CombatApp/Classes/Fighter")
local FighterFactory = require("@CombatApp/Factories/FighterFactory")
local Container = require("@CoreApp/Classes/Container")
local Session = require("@CoreApp/Classes/Session")
local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry")
local Physics = require("@CoreApp/Services/Physics")
local World = require("@GameElementsApp/Classes/World")
local Channel = require("@NetworkApp/Classes/Channel")
local CommandRouter = require("@NetworkApp/Classes/CommandRouter")
local CombatCR = require("@NetworkApp/Models/CombatCR")
local PlayerObject = require("@PlayersApp/Classes/PlayerObject")
local SignalNames = require("@Shared/Enums/SignalNames")
local States = require("@Shared/Enums/States")
local types = require("@Shared/Enums/types")
local InheritanceHandler = require("@Shared/Systems/InheritanceHandler")
local PythonImported = require("@Shared/Systems/PythonImported")
local WorldConfigs = require("@SharedConfigs/WorldConfigs")
local NormalSession = {};
NormalSession.__index = NormalSession;
InheritanceHandler.inheritMethods(NormalSession, NormalSession, {Session});

function NormalSession.new() : NormalSession_Instance
    local self = InheritanceHandler.inheritAttributes(
        {}, 
        NormalSession, 
        {
            Session.new()
        }
    );
    
    self.map = World.new(
        workspace:WaitForChild("GameFolder"),
        WorldConfigs.Default
    );

    self.commandRouters = {
        combatCR = CombatCR.new();
    };

    local fightersDirectory = 
        Container.createDirectory("Fighters", workspace);
    
    self.fighters = Container.new(
        types.Fighter,
        fightersDirectory
    ):setParentingPolicy(function(fighter): Instance?
        return fighter.player and workspace or fightersDirectory;
    end);
    self:_init();

    return self;
end;

function NormalSession._init(self:NormalSession_Instance)
    self:initializeDependencies();
    local playerLoadingSignal:Channel.Channel_Instance = ObjectRegistry.get(
        types.Channel,
        SignalNames.PlayerFinishedLoading
    );
    playerLoadingSignal:connect(
        "initializePlayer",
        function(playerObject:PlayerObject.PlayerObject_Instance, ...)
            local currentState = playerObject:getState();
            if currentState ~= States.playerStates.Loading then
                return;
            end;
            playerObject:setState(States.playerStates.Idle);
            self:onPlayerJoin(playerObject);
        end
    );
end;

function NormalSession.initializeDependencies(self:NormalSession_Instance) : ()
    Physics.initialize();
end;

function NormalSession.associatePlayerFighter(
        playerObject:PlayerObject.PlayerObject_Instance, 
        fighter: Fighter.Fighter_Instance
    )    

    playerObject:setFighterObject(fighter);
    fighter:setPlayerObject(playerObject);
    
end;

function NormalSession.disassociatePlayerFighter(
        playerObject:PlayerObject.PlayerObject_Instance, 
        fighter: Fighter.Fighter_Instance
    )    

    playerObject:setFighterObject(nil);
    fighter:setPlayerObject(nil);
    
end;

function NormalSession.createFighterForPlayer(self:NormalSession_Instance, playerObject, retries)
    
    -- double checks there's no current fighter
    -- for this player.
    self:clearPlayerFighter(playerObject);

    local fighterContainer = self.fighters;
    local newFighter = FighterFactory.createFighter(
        playerObject:getCharacter(), 
        {
            player = playerObject
        }
    );
    if not newFighter then
        if retries and retries>5 then
            playerObject.player:Kick(`Unable to instantiate Fighter object ({retries} tries)`);
            return;
        end;
        task.wait(1);
        print("[NORMAL SESSION]: retrying...");
        return self:createFighterForPlayer(playerObject, retries and retries+1 or 1);
    end;

    -- association first (container uses it for parenting)
    NormalSession.associatePlayerFighter(
        playerObject,
        newFighter
    );
    fighterContainer:insert(newFighter, playerObject.user_id);
    return;

end;

function NormalSession.onPlayerJoin(self:NormalSession_Instance, playerObject:PlayerObject.PlayerObject_Instance)
    
    local currentState = playerObject:getState();
    if currentState == States.playerStates.Loading then
        return;
    end;
    self:sendSnapshot(playerObject);
    self:createFighterForPlayer(playerObject);
    
end;

function NormalSession.sendSnapshot(self:NormalSession_Instance, playerObject, serialization)
    
    local snapshotSignal:Channel.Channel_Instance = ObjectRegistry.get(
        types.Channel,
        SignalNames.SessionSnapshot
    );
    
    snapshotSignal:fire_client(
        playerObject.user_id,
        serialization or self:serialize()
    );

end;

function NormalSession.onPlayerLeaving(self:NormalSession_Instance, playerObject)
    self:clearPlayerFighter(playerObject);
end;

function NormalSession.onPlayerRespawn(self:NormalSession_Instance, playerObject, newCharacter)
    
    local currentState = playerObject:getState();
    if currentState == States.playerStates.Loading then
        warn("Loading player attempted to run player respawn");
        return;
    end;
    self:clearPlayerFighter(playerObject);
    self:createFighterForPlayer(playerObject);

end;

function NormalSession.serialize(self:NormalSession_Instance)

    local fighters = self.fighters;
    return {
        _type = types.Session;
	    world = self.map:serialize();
        fighters = PythonImported.dict_comprehension(
            fighters:getAll(), 
            function(userId, fighter:Fighter.Fighter_Instance)
                return userId, fighter:serialize()
            end
        );
    }
end;

function NormalSession.clearPlayerFighter(self:NormalSession_Instance, playerObject)
    
    local fighters = self.fighters;
    local previousFighter:Fighter.Fighter_Instance = 
        playerObject.fighter and fighters:getObject(playerObject.user_id);

    if previousFighter then
        previousFighter:destroy();
        fighters:remove(playerObject.user_id);
    end;

end;

type NormalSession_fields = {
    map:World.World_Instance;
    fighters:Container.Container_Instance;
    commandRouters:{[string]:CommandRouter.CommandRouter_Instance};
};

export type NormalSession_Instance = NormalSession_fields &
typeof(NormalSession)
&Session.Session_Instance;

return NormalSession;
