local pretty = require("cc.pretty")

local OPENAI_API = "https://api.openai.com/v1/responses"

local DEFAULT_REASONING_SETTINGS = {
    effort = "low"
}

local DEVELOPER_PROMPT = {
    role = "developer",
    content = "Only use straight (') apostrophes and ASCII characters. No UNICODE."
}

---@class ChatOpts
---@field apiKey string
---@field model string
---@field schema table?
---@field instructions string?
---@field reasoning {effort: string}?
---@field tools Tool[]?
---@field debug boolean?

---@class Chat
---@field apiKey string
---@field model string
---@field developerPrompt table
---@field reasoning { effort: string }
---@field schema table
---@field tools table[]?
---@field toolHandlerMap table<string, function>
---@field input table
---@field debug boolean
Chat = {}
Chat.__index = Chat

---Creates a new chat
---@param opts ChatOpts
---@return Chat
function Chat.new(opts)
    local developerPrompt = opts.instructions and { role = "developer", content = opts.instructions } or DEVELOPER_PROMPT

    ---@type Chat
    local t = {
        apiKey = opts.apiKey,
        model = opts.model,
        developerPrompt = developerPrompt,
        reasoning = opts.reasoning or DEFAULT_REASONING_SETTINGS,
        input = { developerPrompt },
        schema = opts.schema,
        tools = {},
        toolHandlerMap = {},
        debug = opts.debug or false
    }

    for _, entry in ipairs(opts.tools) do
        table.insert(t.tools, entry.definition)
        t.toolHandlerMap[entry.definition.name] = entry.handler
    end

    setmetatable(t, Chat)

    return t
end

--- Send a message
--- @param message string
--- @return string[]? "Textual responses"
--- @return string "Error description"
function Chat:send(message)
    table.insert(self.input, {
        role = "user",
        content = message
    })

    local reply, err = self:prompt()

    if not reply then
        return nil, err
    end

    return self:loop(reply)
end

---Prompt
---@return table? "LLM reply"
---@return string "Error description"
function Chat:prompt()
    local body = {
        model = self.model,
        input = self.input,
        reasoning = self.reasoning
    }

    if self.schema then
        body.text = {}
        body.text.format = self.schema
    end

    if self.tools then
        body.tools = self.tools
    end

    local response, err, failedResponse = http.post(
        OPENAI_API,
        textutils.serializeJSON(body),
        {
            ["Content-Type"] = "application/json",
            ["Authorization"] = "Bearer " .. self.apiKey
        }
    )

    if not response then
        local errorMessage = err .. ": " .. (failedResponse ~= nil and failedResponse.readAll() or "Unknown error")
        return nil, errorMessage
    end

    local rawResponse = response.readAll()

    if not rawResponse then
        return nil, "Failed to read response body"
    end

    local reply = textutils.unserialiseJSON(rawResponse)

    if not reply then
        return nil, "Failed to parse reply"
    end

    return reply, ""
end

---@private
---@return string[]? "Textual responses"
---@return string "Error"
function Chat:loop(reply)
    local textualResponses = {}

    while true do
        local willRePrompt = false

        for _, item in ipairs(reply.output) do
            table.insert(self.input, item)

            if self.debug then
                pretty.print(pretty.pretty(item))
            end

            local handlers = {
                ["function_call"] = function()
                    local handler = self.toolHandlerMap[item.name]

                    if not handler then
                        return nil, "Failed to find tool called: " .. item.name
                    end

                    local args , err = textutils.unserialiseJSON(item.arguments)

                    if not args then
                        return nil, err
                    end

                    local result = handler(args)

                    table.insert(self.input, {
                        type = "function_call_output",
                        call_id = item.call_id,
                        output = textutils.serialiseJSON(result)
                    })

                    willRePrompt = true
                end,
                ["message"] = function()
                    for _, part in ipairs(item.content) do
                        if part.type == "output_text" then
                            table.insert(textualResponses, part.text)
                        end
                    end
                end
            }

            local handler = handlers[item.type]
            if handler then
                handler()
            end
        end

        if not willRePrompt then
            break
        end

        local nextReply, err = self:prompt()

        if not nextReply then
            return nil, err
        end

        reply = nextReply
    end

    return textualResponses, ""
end

--- Clears the context
function Chat:clearContext()
    self.input = { self.developerPrompt }
end

return Chat
