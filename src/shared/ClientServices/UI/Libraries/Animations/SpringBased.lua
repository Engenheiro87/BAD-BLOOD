local UIContract = require("@UI/Libraries/UIContract")
local SpringBased = {};

function SpringBased.quickSpring(
        contract:UIContract.fusionContract,
        initialValue
    )

    local value = contract.scope:Value(
        initialValue
    );

    return contract.scope:Spring(
        value, 25, 1
    ), function(newValue, ...)
        value:set(newValue, ...);
    end;
    
end;

return SpringBased;