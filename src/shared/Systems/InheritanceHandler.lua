local InheritanceHandler = {};

function InheritanceHandler.inheritMethods(object, childClass, parentClasses)

  for _, parent in ipairs(parentClasses) do
    for key, value in pairs(parent) do
      if typeof(value) == "function" then
        if key == "new" then
          continue;
        end;
      end
      if not childClass[key] then
        object[key] = value;
      end;
    end
  end
  
  return object;
  
end;

function InheritanceHandler.inheritAttributes(object, childClass, parents)

  local self = InheritanceHandler.inheritMethods(object, childClass, parents);
  setmetatable(self, childClass);

  return self;
  
end

return InheritanceHandler;