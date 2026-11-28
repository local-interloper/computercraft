-- ai/schema.lua

local M = {}

local function base(type, description)
    local t = {
        type = type
    }

    if description then
        t.description = description
    end

    return t
end

function M.schema(name, schema)
    return {
        type = "json_schema",
        name = name,
        schema = schema or {},
        strict = true
    }
end

function M.tool(name, description, parameters)
    return {
        type = "function",
        name = name,
        description = description,
        parameters = parameters,
        strict = true
    }
end

function M.obj(properties, description)
    local t = base("object", description)

    t.properties = properties
    t.required = {}
    t.additionalProperties = false

    for k, _ in pairs(properties) do
        table.insert(t.required, k)
    end

    if #t.required == 0 then
        t.required = textutils.empty_json_array
    end

    return t
end

function M.number(description)
    local t = base("number", description)
    return t
end

function M.integer(description)
    local t = base("integer", description)
    return t
end

function M.string(description)
    local t = base("string", description)
    return t
end

function M.boolean(description)
    local t = base("boolean", description)
    return t
end

function M.array(items, description)
    local t = base("array", description)
    t.items = items
    return t
end

function M.enum(options, description)
    local t = base("string", description)
    t.enum = options
    return t
end

function M.anyOf(options)
    local t = {}

    t.anyOf = options

    return t
end

function M.any()
    return M.anyOf({
        M.number(),
        M.integer(),
        M.string(),
        M.boolean(),
        M.obj({})
    })
end

return M
