local s = require("/lib/ai.schema")
local Tool = require("/lib/ai.tool")

return Tool.new(
    s.tool(
        "listperipherals",
        "Obtains a list of peripherals",
        s.obj({})
    ), function(params)
        local peripherals = {}

        local peripheralNames = peripheral.getNames()

        for _, name in ipairs(peripheralNames) do
            table.insert(peripherals, {
                name = name,
                type = peripheral.getType(name)
            })
        end

        return textutils.serialiseJSON(peripherals)
    end
)
