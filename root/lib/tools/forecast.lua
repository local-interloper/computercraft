local s = require("/lib/ai.schema")
local Tool = require("/lib/ai.tool")

return Tool.new(
    s.tool(
        "weather-fetcher",
        "Obtains the weather forecast for given GPS coordinates.",
        s.obj({
            longitude = s.number("Longitude of the place to obtain weather forecast for."),
            latitude = s.number("Latitude of the place to obtain weather forecast for.")
        }))
    , function(params)
        local URL =
            "https://api.open-meteo.com/v1/forecast?latitude=" ..
            params.latitude ..
            "&longitude=" ..
            params.longitude ..
            "&daily=weather_code,precipitation_probability_max,precipitation_hours,temperature_2m_max,temperature_2m_min,uv_index_max&timezone=auto"
        local response, message, errResponse = http.get(URL)

        if not response then
            return message .. ": " .. (errResponse and errResponse.readAll() or "Unknown error")
        end

        return response.readAll() or "Failed to read response data"
    end
)
