local Constraints = require("@Shared/Libraries/Constraints")

HITBOX_ORIENTATIONS = {
    front = -1;
    back = 1;
}
MOVES = {
    Punch = 1;
    HighKick = 2;
    LowKick = 3;
    Block = 4;
};
DEFAULT_TIMES = {
    shortCooldown = .25;
    cooldownTime = 1;
    longerCooldown = 2.5;
}

export type moveData = {
    -- for attacking/any moves
    windUpTime:number;
    damageWindowDuration:number;
    recoilTime:number;
    cooldownTime:number;
    range:number;
    hitboxHeight:number;
    hitboxOrientation:any;
    damageMultiplier:number?;
    walkSpeedDecrease:number?;
    additionalPush:Vector3?;
    pushForceMultiplier:number?;
    -- for blocking moves
    blockWindowDuration:number;
    resistance:number;
}


return table.freeze({
    HITBOX_ORIENTATIONS = HITBOX_ORIENTATIONS;
    MOVES = MOVES;
    
    MoveData = {
        [MOVES.Punch] = {
             -- time it takes for the window to open
            windUpTime = .15;

             -- duration of the open damage window
            damageWindowDuration = .2;

            -- time it takes until the move is considered concluded
            recoilTime = .13;

            -- time (after full recoil) until the player can reuse the move.
            cooldownTime = .3;

            range = Constraints.ATTACK_RANGES.mediumRange;
            hitboxHeight = Constraints.ATTACK_HEIGHTS.punchHeight;
            hitboxOrientation = HITBOX_ORIENTATIONS.front;
            
            -- temporary multiplier so some moves cause more damage
            -- while damage is statis
            -- (supposed to be removed on full combat release)
            damageMultiplier = .5;
            pushForceMultiplier = .5;
        };
        
        [MOVES.HighKick] = {
            windUpTime = .2;
            damageWindowDuration = .2;
            recoilTime = .32;
            range = Constraints.ATTACK_RANGES.longRange;
            hitboxHeight = Constraints.ATTACK_HEIGHTS.punchHeight;
            hitboxOrientation = HITBOX_ORIENTATIONS.front;
            cooldownTime = DEFAULT_TIMES.longerCooldown;
            walkSpeedDecrease = .7;
            pushForceMultiplier = 1.5;
        };

        [MOVES.LowKick] = {
            windUpTime = .08;
            damageWindowDuration = .25;
            recoilTime = .4;
            range = Constraints.ATTACK_RANGES.mediumRange;
            hitboxHeight = Constraints.ATTACK_HEIGHTS.lowKickHeight;
            hitboxOrientation = HITBOX_ORIENTATIONS.front;
            cooldownTime = DEFAULT_TIMES.cooldownTime;
            walkSpeedDecrease = .6;
            damageMultiplier = .8;
            additionalPush = Vector3.new(0, 2, 0);
        };

        [MOVES.Block] = {
            windUpTime = .1; -- time to bring your arms up
            blockWindowDuration = 1.2; -- time a block lasts
            recoilTime = .2;
            resistance = .9;
            cooldownTime = DEFAULT_TIMES.shortCooldown;
            walkSpeedDecrease = .5;
        }
    }::{[any]:moveData}
});
