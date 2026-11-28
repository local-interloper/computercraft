---@class Tool
---@field definition table
---@field handler function
local Tool = {}
Tool.__index = Tool

---Creates a new tool
---@param definition table
---@param handler function(table): string
---@return Tool
function Tool.new(definition, handler)
    ---@type Tool
    local t = {
        definition = definition,
        handler = handler
    }

    setmetatable(t, Tool)

    return t
end

return Tool