local Fusion = require("@Packages/Fusion")

function createContract()
    local scope= Fusion.scoped({
        New = Fusion.New;
        Value = Fusion.Value;
        Spring = Fusion.Spring;
        doCleanup = Fusion.doCleanup;
        Computed = Fusion.Computed;
    });
    return {
        scope = scope;
        children = Fusion.Children;
        OnEvent = Fusion.OnEvent;
    }
end;

export type fusionContract = typeof(createContract(...));

return {
    createContract = createContract;
}