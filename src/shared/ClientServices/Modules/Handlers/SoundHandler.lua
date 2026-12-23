local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider");

local SoundLibrary = require("@Shared/Libraries/SoundLibrary")
local SoundHandler = {
    INITIALIZED = false;
    mainDirectory = nil ::Folder ;
    templates = {}::{[number]:Sound};
    inactivePool = {}::{[number]:{Sound}};
    activePool = {}::{[number]:{Sound}};
    destroyingTrackers = {}::{[Sound]:RBXScriptConnection};
};
local self = SoundHandler;

STARTING_POOL = {
    [SoundLibrary.Combat.Punch.impact] = 4;
    [SoundLibrary.Combat.Punch.punch01] = 4;
    [SoundLibrary.Combat.Punch.punch02] = 4;
    [SoundLibrary.Combat.blood01] = 4;
}

function SoundHandler.initialize()
    if self.INITIALIZED then
        return;
    end;
    self.INITIALIZED = true;
    
    local dir = Instance.new("Folder");
    dir.Name = "SOUNDS";
    dir.Parent = SoundService;

    self.mainDirectory = dir;

    self.startPool();
end;

function SoundHandler.startPool()

    for soundId, count in STARTING_POOL do

        local template = self.loadSound(soundId);
        for i = 1, count do
            local clone = template:Clone();
            self.setInactive(clone, soundId);
        end;
    
    end;
    
end;

function SoundHandler.loadSound(soundId:number, properties) : Sound

    local newSound = Instance.new("Sound");
    newSound.SoundId = "rbxassetid://"..tostring(soundId);
    ContentProvider:PreloadAsync({newSound});

    if properties then
        self.applyProperties(newSound, properties);
    end;

    newSound.Parent = self.mainDirectory;

    self.templates[soundId] = newSound;

    return newSound;

end;

function SoundHandler.applyProperties(sound:Sound, properties) : Sound

    local versionTag = "_version";
    local _version = properties[versionTag];
    if _version then
        if sound:GetAttribute(versionTag) == _version then
            return;
        end;
        sound:SetAttribute(versionTag, _version);
    else
        sound:SetAttribute(versionTag, nil);
    end;

    for propertyName, propertyValue in properties do
        if propertyName == versionTag then
            continue;
        end;
        local valueType = typeof(propertyValue);
        local finalValue = propertyValue;
        -- used to make randomizing easy
        if valueType == "function" then
            finalValue = propertyValue();
        end;
        sound[propertyName] = finalValue;
    end;
    return sound;

end;

function SoundHandler.getTemplateFromId(soundId) : Sound

    local templates = self.templates;
    local sound = templates[soundId];

    if not sound then
        sound = self.loadSound(soundId);
    end;

    return sound;
    
end;

function SoundHandler.getInactivePool(soundId)

    local list = self.inactivePool[soundId];

    if not list then
        list = {};
        self.inactivePool[soundId] = list;
    end;
    
    return list;
    
end;

function SoundHandler.getActivePool(soundId)

    local list = self.activePool[soundId];

    if not list then
        list = {};
        self.activePool[soundId] = list;
    end;
    
    return list;
    
end;

function SoundHandler.getSound(soundId, properties) : (Sound, ()->())

    local inactivePool = self.getInactivePool(soundId);
    local clearedUp = false;
    local sound;
    if #inactivePool <= 0 then
        sound = self.getTemplateFromId(soundId):Clone();
    else
        sound = inactivePool[1];
    end;
    self.setActive(sound, soundId);
    if properties then
        self.applyProperties(sound, properties);
    end;
    -- returns a cleanup function
    return sound, function()
        -- allows multi calling without 
        -- interrupting another allocation.
        if clearedUp or not sound:FindFirstAncestorOfClass("DataModel") then
            return;
        end;
        clearedUp = true;
        self.setInactive(sound, soundId);
    end;
    
end;

function SoundHandler.setActive(sound, soundId)
    local inactiveList = self.getInactivePool(soundId);
    local activeList = self.getActivePool(soundId);

    local foundInactive = table.find(inactiveList, sound);
    if foundInactive then
        table.remove(inactiveList, foundInactive);
    end;
    if not table.find(activeList, sound) then
        table.insert(activeList, sound);
    end;
    self.trackDestruction(sound, soundId);
end;

function SoundHandler.trackDestruction(sound:Sound, soundId)
    local activePool = self.getActivePool(soundId);
    local inactivePool = self.getInactivePool(soundId);
    local connection = sound.Destroying:Once(function()
        local foundActive = table.find(activePool, sound);
        local foundInactive = table.find(inactivePool, sound);
        if foundActive then
            table.remove(activePool, foundActive);
        end;
        if foundInactive then
            table.remove(inactivePool, foundInactive);
        end;
    end);
    self.destroyingTrackers[sound] = connection;
end;

function SoundHandler.setInactive(sound, soundId)
    local inactiveList = self.getInactivePool(soundId);
    local activeList = self.getActivePool(soundId);

    local foundActive = table.find(activeList, sound);
    if foundActive then
        table.remove(activeList, foundActive);
    end;
    if not table.find(inactiveList, sound) then
        table.insert(inactiveList, sound);
    end;
    if sound.IsPlaying then
        sound:Stop();
    end;
    sound.Parent = self.mainDirectory;
    if self.destroyingTrackers[sound] then
        self.destroyingTrackers[sound]:Disconnect();
        self.destroyingTrackers[sound] = nil;
    end;
end;

self.initialize();
return SoundHandler;
