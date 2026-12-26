local lookup = require("lookup")
local cjson  = require("json")

---@ffi
--- HDR support of a game, as a JSON object string: { status, source, url, notes }.
---@param appid number
---@param name string used to find non-Steam games
---@param is_steam boolean
---@return string
function hdrLookup(appid, name, is_steam)
    return cjson.encode(lookup.get(appid, name, is_steam))
end
