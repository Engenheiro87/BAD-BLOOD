--!strict
local DataTemplate = require("@DataStoreApp/DataTemplate")

const ERRORS = {
    TYPE_MISMATCH = "TYPE_MISMATCH";
    UNDER_ZERO = "UNDER_ZERO";
    ISNOT_NUMBER = "ISNOT_NUMBER";
    NOT_INTEGER = "NOT_INTEGER";
};

const CONSTRAINTS = {
    -- return TRUE if it's CORRECT.
    notUnder0 = function(value)
        return if value >=0 then true else false, ERRORS.UNDER_ZERO;
    end;
    isNumber = function(value)
        return 
            if typeof(value)=="number" then
                true
            else
                false, ERRORS.ISNOT_NUMBER;
    end;
    isInteger = function(value)
        return 
            if value == math.round(value) then
                true
            else 
                false, ERRORS.NOT_INTEGER;
    end;
}

local Validators = {
    ERRORS  = ERRORS;
    CONSTRAINTS = CONSTRAINTS;
};

const VALIDATORS = {
    [DataTemplate.VERSIONS.version1] = Validators.validate_version1;
};

function Validators.validateChange(newData, dataVersion:number) : boolean
    local validator = VALIDATORS[dataVersion];
    if not validator then
        warn(`Couldn't find validator for version \"{dataVersion}\"`);
        return false;
    end;
    return validator(newData);
end;

-- VALIDATORS
function Validators.validate_version1(newData) : (boolean, any)

    local numbers = {
        newData.kills;
        newData.deaths;
        newData.dataVersion
    };
    for _, number in numbers do
        if not CONSTRAINTS.isNumber(number) then
            return false, ERRORS.ISNOT_NUMBER;
        end;
    end;
    
    return true;
    
end;
--

return Validators;
