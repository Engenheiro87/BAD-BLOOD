local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ControllerRegistry = require("@ClientUtils/ControllerRegistry");
local types = require("@Shared/Enums/types");
local ControllerFactory = {};

local MODULES = {
    [types.Session] = ReplicatedStorage.Shared.ClientServices.Controllers.SessionController;
    [types.Fighter] = ReplicatedStorage.Shared.ClientServices.Controllers.FighterController;
};
local LOADED = {};

function ControllerFactory.create(json, parent_properties:{any}?)

    local constructor_class = ControllerFactory.get_class(json);

    if not constructor_class then
        return warn("FATAL ERROR (MISSING CONSTRUCTOR): Couldn't create object with serialized data =", json);
    end;

    local controller = constructor_class.new(json, ControllerFactory.create, parent_properties);

    local _type = json._type or controller._type;
    local id = json.id or controller.id;
    if _type and id then
        ControllerRegistry.register(
            _type,
            id,
            controller
        );
    end;

    return controller;
end;

function ControllerFactory.get_class(json)

    local _type = json._type;
    local variant = json.model_name or json.variant;

    local prime_module = ControllerFactory.get_module(
        MODULES[_type]
    );

    if not variant then
        return prime_module;
    end;

    if not prime_module['get_variant'] then
        return warn("Forgot to implement \"get_variant()\" for controller typed \"".._type.."\"?");
    end;

    local variant_module = prime_module.get_variant(variant);

    local loaded_module = ControllerFactory.get_module(variant_module);

    return loaded_module;

end;

function ControllerFactory.get_module(script:ModuleScript)

    if not LOADED[script] then
        LOADED[script] = require(script);
    end;

    return LOADED[script];

end;

return ControllerFactory;
