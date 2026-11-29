local s = require("/lib/ai.schema")
local Tool = require("/lib/ai.tool")

return Tool.new(
    s.tool(
        "exploreperipheral",
        "Explore the functionalities of a peripheral.",
        s.obj({
            name = s.string("The name of the peripheral you wish to explore."),
        })
    ), function(params)
        local p = peripheral.wrap(params.name)

        if not p then
            return "That peripheral does not exist"
        end

        local signatures = {}

        for methodName, method in pairs(p) do
            local nparams = debug.getinfo(method).nparams
            signatures[methodName] = table.pack(debug.getlocal(method, nparams))
        end

        return textutils.serialiseJSON(signatures)
    end
)
