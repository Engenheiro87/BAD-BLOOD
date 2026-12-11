local Knit = require("@Packages/Knit")
local Shared = require("@Shared")
Knit.AddControllers(Shared.KnitControllers);
Knit.Start():andThen(function()
    
    print("Knit started on the client!");

end)
