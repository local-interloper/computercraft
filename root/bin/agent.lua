local ai = require("/lib/ai")

local tools =
{
    require("/lib/tools.geocoding"),
    require("/lib/tools.forecast"),
    require("/lib/tools.peripherals"),
    require("/lib/tools.exploreperipheral"),
    require("/lib/tools.callperipheral"),
}

local chat = ai.Chat.new({
    apiKey = require("/home/.secret/apikey"),
    model = "gpt-6-luna",
    tools = tools,
})

while true do
    term.write("USER > ")
    local text = read()

    if text == "/clear" then
        chat:clearContext()
        print("Context cleared!")
        goto continue
    end

    local responses, err = chat:send(text)

    if not responses then
        print(err)
        return
    end

    for _, response in ipairs(responses) do
        print("AI: " .. response)
    end

    ::continue::
end
