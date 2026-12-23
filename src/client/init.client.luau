local ClientSystem = require("@Controllers/ClientSystem")
local Knit = require("@Packages/Knit")
local Shared = require("@Shared")
Knit.AddControllers(Shared.ClientServices.KnitControllers);
Knit.Start():andThen(function()
    
    print("Knit started on the client!");
    local clientSystem = ClientSystem.new();
    clientSystem:run();
    
end)
