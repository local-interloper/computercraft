local s = require("/lib/ai.schema")
local Tool = require("/lib/ai.tool")

return Tool.new(
    s.tool(
        "callperipheral",
        "Calls a method on a peripheral",
        s.obj({
            name = s.string("Name of the peripheral you wish to call."),
            methodName = s.string("Name of the method you wish to call."),
            args = s.array(s.any())
        })
    ), function(params)
        local p = peripheral.wrap(params.name)

        if not p then
            return "Could not find peripheral with name: " .. params.name
        end

        local ok, result = pcall(p[params.methodName], table.unpack(params.args))

        if not ok then
            return result
        end

        if not result then
            result = textutils.json_null
        end

        return textutils.serialiseJSON(result)
    end
)
