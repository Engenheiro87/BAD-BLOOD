local HttpService = game:GetService("HttpService")

local StateClass = require("@CoreApp/Classes/StateClass")
local ContextEnums = require("@Shared/Enums/ContextEnums");
local SignalNames = require("@Shared/Enums/SignalNames");
local InheritanceHandler = require("@Shared/Systems/InheritanceHandler");
local Channel = require("@NetworkApp/Classes/Channel");
local Model3D = require(script.Parent.Model3D);
local LivingBeing = require(script.Parent.LivingBeing);
local types = require("@Shared/Enums/types");
local ObjectRegistry = require("@CoreApp/Services/ObjectRegistry");
local Signal = require("@Packages/_Index/sleitnick_comm@1.0.1/Signal")

local GameObject = {};
GameObject.__index = GameObject;
InheritanceHandler.inheritMethods(GameObject, GameObject, {Model3D, LivingBeing, StateClass});

DAMAGE_HUMANOID = true;

function GameObject.new(props:GameObject_props) : GameObject_Instance

    local self = InheritanceHandler.inheritAttributes(
        {}, 
        GameObject, 
        {
            -- StateClass
            props.defaultState and StateClass.new(props.defaultState);

            -- Model3D
            props.model and Model3D.new(props.model) or Model3D.from_empty({});
            
            -- LivingBeing
            LivingBeing.new(
                props.health or 100,
                props.max_health or 100,
                props.immortal
            )
        }
    ) :: GameObject_Instance;
    
    self._type = props._type;
    self.id = props.id or HttpService:GenerateGUID();
    self.model_name = props.model_name;
    self.__connections = {};
    self.onDestroying = Signal.new();

    self.instance_channel = ObjectRegistry.get(
        types.Channel,
        SignalNames.InstanceSignal
    );
    
    return self;
end;

function GameObject.init(self:GameObject_Instance)

    self:claim_model();

    ObjectRegistry.register(
        self._type,
        self.id,
        self
    );
    
    self:_connect_broadcast_events();

    self:broadcast_creation();
    
end;

function GameObject._connect_broadcast_events(self:GameObject_Instance)

    local connections = self.__connections;
    
    self.onDied:Once(function()
        self:broadcast_death();
    end);
    
    table.insert(connections, self.onHealthChange:Connect(function(healthDelta)
        self:broadcast_damage(self.health);
    end));
    
end;

function GameObject.take_damage(self:GameObject_Instance, damage:number)
    local damageTaken = LivingBeing.take_damage(self, damage);
    if DAMAGE_HUMANOID then
        local humanoid = self:get_humanoid();
        if humanoid then
            humanoid.Health = self.health;
        end;
    end;
    return damageTaken;
end;

function GameObject.setWalkSpeed(self:GameObject_Instance, walkspeed) : ()
    local humanoid:Humanoid? = self:get_humanoid();
    if not humanoid then
        return;
    end
    humanoid.WalkSpeed = walkspeed;
end;

function GameObject.setState(self:GameObject_Instance, new_state:number, ...)

    StateClass.setState(self, new_state, ...);

    local instanceSignal = self.instance_channel;
    local reStates = self:getAutomaticReStates();
    local autoRestate = reStates and reStates[new_state];
    
    if instanceSignal then
	    instanceSignal:fire({
            context = ContextEnums.InstanceStateChanged,
            json = {
                _type = self._type;
                id = self.id;
                state = new_state;
            }
	    });
    end;

    if autoRestate then
	    task.delay(autoRestate.duration, function()
		    if self:getState()==new_state then
		    	self:setState(autoRestate.restate);
		    end;
	    end);
    end;
    
end;

function GameObject.getAutomaticReStates(self:GameObject_Instance)
	return;
end;

function GameObject.destroy(self:GameObject_Instance)

    self.onDestroying:Fire();
    self:broadcast_destruction();

    ObjectRegistry.unregister(
        self._type,
        self.id
    );

    for _, connection in pairs(self.__connections) do
        connection:Disconnect();
    end;

    if self.model then
        Model3D.destroy(self);
    end;

end;

function GameObject.add_connection(self:GameObject_Instance, connection:RBXScriptConnection|any)
    local connections = self.__connections;

    table.insert(connections, connection);
end;

function GameObject.remove_connection(self:GameObject_Instance, connection:RBXScriptConnection|any)

    local connections = self.__connections;
    local index = table.find(connections, connection);

    if index then

        table.remove(connections, index);

    end;

end;

function GameObject.serialize(self:GameObject_Instance)
    return {
        
        _type = self._type;
        id = self.id;

        model = self.model;
        variant = self.model_name;
        state = self.state;

        health = self.health;
        max_health = self.max_health;

    }
end;

-- BROADCASTING

function GameObject.broadcast_creation(self:GameObject_Instance)
    local instance_channel = self.instance_channel;

    if instance_channel then
	    instance_channel:fire(
		{
		    context = ContextEnums.InstanceCreated;
		    
		    json = self:serialize();
		}
	    );
    end;
    
end;

function GameObject.broadcast_death(self:GameObject_Instance)
    local living_channel:Channel.Channel_Instance = ObjectRegistry.get(
        types.Channel,
        SignalNames.LivingSignal
    );

    if living_channel then
	    living_channel:fire{
		context = ContextEnums.BeingDeath;

		json = {
		    _type = self._type;
		    id = self.id
		};
	    };
    end;
end;

function GameObject.broadcast_damage(self:GameObject_Instance, health:number)
    local living_channel:Channel.Channel_Instance = ObjectRegistry.get(
        types.Channel,
        SignalNames.LivingSignal
    );

    if living_channel then
	    living_channel:fire{
		context = ContextEnums.BeingDamage;

		json = {
		    _type = self._type;
		    id = self.id;
		    health = health;
		};
	    };
    end;
end;

function GameObject.broadcast_destruction(self:GameObject_Instance)
    local instance_channel = self.instance_channel;

    ObjectRegistry.unregister(
        self._type,
        self.id
    );

    if instance_channel then
	    instance_channel:fire{
		context = ContextEnums.InstanceDestroyed;

		json = {
		    _type = self._type;
		    id = self.id;
		};
	    };
    end;
end;

type KnitSignal = typeof(Signal.new());

type GameObject_fields = {
    _type:any;
    id:string;
    __connections:{RBXScriptConnection|any};

    model_name:string?;
    onDestroying: KnitSignal;

    instance_channel:Channel.Channel_Instance;
};

type GameObject_props = {
    _type:string;
    id:string?;

    model:Model?;
    model_name:string?;

    health:number?;
    max_health:number?;
    immortal:boolean?;

    defaultState: any;
}

export type GameObject_Instance = GameObject_fields & typeof(GameObject)
&Model3D.Model3D_Instance
&LivingBeing.LivingBeing_Instance
&StateClass.StateClass_Instance

return GameObject
