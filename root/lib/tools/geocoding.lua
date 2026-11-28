local s = require("/lib/ai.schema")
local Tool = require("/lib/ai.tool")

return Tool.new(
    s.tool(
        "geocoder",
        "Obtains the longitude and latittude of a city",
        s.obj({
            cityName = s.string("Name of the city for which to obtain coordinates for.")
        }))
    , function(params)
        local URL =
            "https://geocoding-api.open-meteo.com/v1/search?name=" ..
            params.cityName .. "&count=10&language=en&format=json"

        local response, message, errResponse = http.get(URL)

        if not response then
            return message .. ": " .. (errResponse and errResponse.readAll() or "Unknown error")
        end

        return response.readAll() or "Failed to read response data"
    end
)
