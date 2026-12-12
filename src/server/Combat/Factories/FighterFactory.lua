local Fighter = require("@CombatApp/Classes/Fighter")
local PlayerObject = require("@PlayersApp/Classes/PlayerObject")
local FighterFactory = {
    DEFAULTS = {
        power = 15;
        resistance = 0;
    }
};

function FighterFactory.createFighter(model:Model, params:fighterParams) : Fighter.Fighter_Instance
    
    -- TODO: implement hitboxes
    return Fighter.new(
        model, 
        params.power or FighterFactory.DEFAULTS.power, 
        params.resistance or FighterFactory.DEFAULTS.resistance
    );    

end;

export type fighterParams = {
    player:PlayerObject.PlayerObject_Instance?;
    power:number?;
    resistance:number?;
}

return FighterFactory;