local python = {};

function python.list_comprehension(original:{any}, lambda:(any, any)->(any)) : {}
    --[[
        returns the equivalent of
        [
            lambda(index, original[index])
            for index in range(len(original))
        ]
    ]]
    local parsed = {};
    for index, value in pairs(original) do
	table.insert(parsed, lambda(index, value));
        --parsed[index] = lambda(index, value); [This made it become a dict]
    end;
    return parsed;
end;

function python.len(dict) : number
    local len = 0;
    for _, _ in pairs(dict) do
        len+=1;
    end;

    return len;
end;

function python.dict_comprehension(original, lambda)
    --[[
        returns the equivalent of
        {
            lambda(index, value)[0]:lambda(index,value)[1]
            for index value in original.items()
        }
    ]]
    local parsed = {};
    for index, value in pairs(original) do
        local new_index, new_value = lambda(index, value);
        parsed[new_index] = new_value;
    end;
    return parsed;
end;

function python.get_keys(dictionary:{}) : {any}
    local parsed = {};
    for key, _ in pairs(dictionary) do
        table.insert(parsed, key);
    end;
    return parsed;
end;

function python.get_values(dictionary:{}) : {any}
    local parsed = {};
    for _, value in pairs(dictionary) do
        table.insert(parsed, value);
    end;
    return parsed;
end;

function python.dict_merge(original:dict, override:dict) : dict
    local result = table.clone(override);

    for key, original_value in pairs(original) do
        local overriden = override[key];

        result[key] = overriden or original_value;
    end;

    return result;
end

export type dict = { [any] : any };


return python;
