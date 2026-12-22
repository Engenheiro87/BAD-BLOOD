local Signal = require("@Packages/_Index/sleitnick_comm@1.0.1/Signal")

local LivingBeing = {};
LivingBeing.__index = LivingBeing;

function LivingBeing.new(health:number?, max_health:number?, immortal)
    local self = setmetatable({}, LivingBeing);

    self.health = health or 100;
    self.max_health = max_health or health or 100;
    self.immortal = immortal ~= nil and immortal or false;

    -- signals
    self.onDied = Signal.new();
    self.onDamaged = Signal.new();

    return self;
end;

function LivingBeing.setImmortal(self:LivingBeing_Instance, immortal)

    self.immortal = immortal;
    
end;

function LivingBeing.getImmortal(self:LivingBeing_Instance)

    return self.immortal;
    
end;

function LivingBeing:is_dead()
    return self.health<=0;
end;

function LivingBeing:take_damage(damage:number)
    if self.immortal or self:is_dead() then
        return 0;
    end;
    self.health = math.max(0, self.health-damage);
    self.onDamaged:Fire(damage);
    local dead = self:is_dead();
    if dead then
        self.onDied:Fire();
    end;
    return damage;
end;

function LivingBeing:heal(healing:number)
    self.health = math.min(self.max_health, self.health+healing);
end;

function LivingBeing:recover()
    --[[
        Completely recovers the LivingBeing to its MaxHealth.
    ]]
    self.health = self.max_health;
end;

function LivingBeing:update_max_health(new_max:number, recover:boolean?)
    self.max_health = new_max;
    if recover == true then
        self:recover();
    end;
end;

function LivingBeing:kill()
    self:take_damage(self.health);
end;

type LivingBeing_fields = {
    immortal:boolean;
    health:number;
    max_health:number;
    onDied:typeof(Signal.new(...));
    onDamaged:typeof(Signal.new(...));
};

export type LivingBeing_Instance = LivingBeing_fields & typeof(LivingBeing);

return LivingBeing;
