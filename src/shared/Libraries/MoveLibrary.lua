local types = require("@Shared/Enums/types")

HITBOX_TYPES = types.HITBOX_TYPES;
MOVES = {
    Punch = 1;
    HighKick = 2;
    LowKick = 3;
};
DEFAULT_TIMES = {
    cooldownTime = .5;
    longerCooldown = 1;
}

return {
    MOVES = MOVES;
    
    MoveData = {
        [MOVES.Punch] = {
             -- time it takes for the window to open
            windUpTime = .25;

             -- duration of the open damage window
            damageWindowDuration = .5;

            -- time it takes until the move is considered concluded
            recoilTime = .25;

            -- time (after full recoil) until the player can reuse the move.
            cooldownTime = DEFAULT_TIMES.cooldownTime;

            -- points at the respective hitbox to be activated
            -- during the active window of this move
            hitboxType = HITBOX_TYPES.punchHB;

            -- temporary multiplier so some moves cause more damage
            -- while damage is statis
            -- (supposed to be removed on full combat release)
            damageMultiplier = 1;

        };
        
        [MOVES.HighKick] = {
            windUpTime = .3;
            damageWindowDuration = .35;
            recoilTime = .32;
            hitboxType = HITBOX_TYPES.highKickHB;
            cooldownTime = DEFAULT_TIMES.longerCooldown;
        };

        [MOVES.LowKick] = {
            windUpTime = .2;
            damageWindowDuration = .25;
            recoilTime = .2;
            hitboxType = HITBOX_TYPES.lowKickHB;
            cooldownTime = DEFAULT_TIMES.cooldownTime;
        };
    }
}