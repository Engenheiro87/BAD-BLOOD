local ProfileService = require("@DataStoreApp/Services/ProfileService")
local Validators = require("@DataStoreApp/Validators")

const ERRORS = {
    NO_PROFILE = 0;
};

local ProfileAPI = {
    CONSTRAINTS = Validators.CONSTRAINTS;
    ERRORS = ERRORS;
};
local self  = ProfileAPI

-- HELPERS
local function getFromAddress(starting:{[string]:any}?, address:string): (any, any, any)
    if not starting then
        error("[PROFILE API]: No starting point given in local getFromAddress()");
        return nil, nil, nil;
    end;
    local segments = {};
    for segment in address:gmatch("[^/]+") do
        table.insert(segments, segment);
    end;

    local count = #segments;
    if count<=0 then
        warn(`[PROFILE API] 0 segments found in address {address}`);
        return;
    end;

    local currentParent = starting;
    for i = 1, count - 1 do
        local currentSeg = segments[i];
        if typeof(currentParent) ~= "table" then
            error(`[PROFILE API]: Attempt to index {currentSeg} in a non table value = {currentParent}`);
        end;
        currentParent = currentParent[currentSeg];
    end;


    local lastIndex = segments[count];
    if typeof(currentParent) ~= "table" then
        error(`[PROFILE API]: Attempt to index {lastIndex} in a non table value = {currentParent}`);
    end;

    local value = currentParent[lastIndex];

    return value, currentParent, lastIndex;
    -- you can then simply do currentParent[lastIndex] = something else
    
end;
--

-- API EXCLUSIVE

-- TODO: Make atomic transactions using 
-- the validators in Validators.lua

function ProfileAPI._getUserData(userId:number) : ({[string]:any}?, any)
    -- IMPORTANT: You're not allowed to change this table
    -- directly. Use the API for setters.
    local profile = ProfileService.getProfile(userId);
    local data = profile and profile.Data;
    if not data then
        return nil, ERRORS.NO_PROFILE;
    end;

    return data;
end;

function ProfileAPI._updateLeaderstats(userId:number, statName:string, newValue:any)

    local statData = ProfileService.leaderstatsValues[statName];
    if not statData then
        return;
    end;
    
    local leaderstats = ProfileService.getLeaderStats(userId);
    if not leaderstats then
        warn(`[PROFILE API]: Could not find leaderstats folder for userId = {userId}`);
        return;
    end;

    local statInstance = leaderstats:FindFirstChild(statData.name);
    if not statInstance then
        warn(`[PROFILE API]: Could not find leaderstats instance \"{statData.name}\"`);
        return;
    end;

    statInstance.Value = newValue;

end;

--

-- API

function ProfileAPI.getDataFromUser(userId:number, address:string) : (boolean, any)

    local userData, err = self._getUserData(userId);
    if not userData then
        return false, err;
    end;

    local value = getFromAddress(
        userData, 
        address
    );

    return true, value;
    
end;

function ProfileAPI.checkConstraints(newValue:any, constraints:{(any)->(boolean, any)}): (boolean, any)

    for _, check in constraints do
        local sucess, err = check(newValue);
        if not sucess then
            return false, err;
        end;
    end;

    return true;
    
end;

function ProfileAPI.increment(
        userId:number, 
        address:string, 
        quantity:number,
        constraints
    ): (boolean, any?)

    local userData = self._getUserData(userId);
    local currentValue, parent, index = getFromAddress(
        userData, 
        address
    );

    local oldIsNumber = self.CONSTRAINTS.isNumber(currentValue);
    local newIsNumber = self.CONSTRAINTS.isNumber(quantity);
    if not oldIsNumber or not newIsNumber then
        return false, Validators.ERRORS.ISNOT_NUMBER;
    end;

    local newValue = currentValue+quantity;

    if constraints then
	    local sucess, cErr = self.checkConstraints(newValue, constraints);
	    if not sucess then
		    return false, cErr;
	    end;
    end;

    parent[index] = newValue;
    self._updateLeaderstats(userId, address, newValue);

    return true, nil;

end;

--

return ProfileAPI;
