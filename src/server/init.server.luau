local Core = require("@CoreApp")
local System = require("@CoreApp/Classes/System")
local Knit = require("@Packages/Knit")
Knit.AddServices(Core.KnitServices);
Knit.Start():andThen(function()
    
    print("Knit started on server!");
    local system = System.new();
    system:run();
    print("System ended!");

end)
