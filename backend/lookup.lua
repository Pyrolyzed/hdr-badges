-- Finds out whether a game has an HDR mode.
--
-- PCGamingWiki is asked first: it tells apart full, limited and mod-only support
-- and has notes. Steam's own "HDR available" flag fills in where the wiki has no
-- HDR mode on record. Answers are kept in <Steam>/config/hdrbadges/cache.json.
local logger     = require("logger")
local millennium = require("millennium")
local http       = require("http")
local fs         = require("fs")
local utils      = require("utils")
local cjson      = require("json")
local wikitext   = require("wikitext")

local M = {}

local DAY = 24 * 60 * 60
local TTL = 14 * DAY
local TTL_UNKNOWN = 2 * DAY
local STEAM_HDR_CATEGORY = 61
local WIKI = "https://www.pcgamingwiki.com"

local cache_path
local cache = {}

local function encode(s)
    return (s:gsub("[^%w%-_.~]", function(c) return string.format("%%%02X", c:byte()) end))
end

local function get(url, follow)
    local res, err = http.get(url, {
        timeout = 10,
        follow_redirects = follow,
        user_agent = "Mozilla/5.0 (compatible; HDR-Badges Millennium plugin)",
    })
    if not res then return nil, err or "no response" end
    return res
end

local function get_json(url)
    local res, err = get(url, true)
    if not res then return nil, err end
    if res.status ~= 200 then return nil, "HTTP " .. tostring(res.status) end
    local ok, data = pcall(cjson.decode, res.body)
    if not ok or type(data) ~= "table" then return nil, "invalid JSON" end
    return data
end

local function header(res, name)
    for k, v in pairs(res.headers or {}) do
        if k:lower() == name then return v end
    end
end

--- URL-encoded title of the game's wiki page. nil without an error: no page.
local function wiki_title(appid)
    local res, err = get(WIKI .. "/api/appid.php?appid=" .. appid, false)
    if not res then return nil, err end
    if res.status >= 300 and res.status < 400 then
        local title = (header(res, "location") or ""):match("/wiki/([^?#%s]+)")
        if title then return title end
        return nil, "redirect without a page"
    end
    if res.status == 200 or res.status == 404 then return nil end
    return nil, "HTTP " .. res.status
end

--- { status, source, url, notes }, or nil plus an error. nil alone: no page.
local function from_wiki(appid, name, is_steam)
    local title, err
    if is_steam then
        title, err = wiki_title(appid)
    elseif name ~= "" then
        title = encode((name:gsub("™", ""):gsub("®", ""):gsub("©", "")))
    end
    if not title then return nil, err end

    title = title:gsub("&", "%%26"):gsub("%+", "%%2B")
    local data
    data, err = get_json(WIKI .. "/w/api.php?action=parse&format=json&prop=wikitext&redirects=1&page=" .. title)
    if not data then return nil, err end
    if type(data.parse) ~= "table" then
        local code = type(data.error) == "table" and data.error.code
        if code == "missingtitle" or code == "invalidtitle" then return nil end
        return nil, "wiki error " .. tostring(code)
    end

    local status, notes = wikitext.parse(data.parse.wikitext["*"])
    return { status = status, notes = notes, source = "PCGamingWiki", url = WIKI .. "/wiki/" .. title .. "#Video" }
end

--- Whether the store page has the "HDR available" flag, or nil plus an error.
local function steam_flag(appid)
    local data, err = get_json("https://store.steampowered.com/api/appdetails?filters=categories&appids=" .. appid)
    if not data then return nil, err end
    local app = data[tostring(appid)]
    if type(app) ~= "table" or not app.success or type(app.data) ~= "table" then return false end
    for _, category in ipairs(app.data.categories or {}) do
        if category.id == STEAM_HDR_CATEGORY then return true end
    end
    return false
end

local function find(appid, name, is_steam)
    local result, wiki_err = from_wiki(appid, name, is_steam)
    if result and (result.status == "yes" or result.status == "limited") then return result end

    local flag, steam_err
    if is_steam then flag, steam_err = steam_flag(appid) end
    if flag then
        return {
            status = "yes",
            notes = "",
            source = "Steam",
            url = "https://store.steampowered.com/app/" .. appid,
        }
    end

    if wiki_err or steam_err then
        logger:warn("HDR lookup of " .. appid .. " failed: " .. tostring(wiki_err or steam_err))
        -- a wiki answer still stands without Steam's, but is not kept
        if result then return result, true end
        return { status = "error" }, true
    end
    return result or { status = "unknown" }
end

function M.get(appid, name, is_steam)
    appid = string.format("%.0f", appid)
    -- shortcut ids can be reused for another game, so those are kept by name
    local key = is_steam and appid or ("name:" .. name)
    local hit = cache[key]
    if hit and os.time() - hit.time < (hit.result.status == "unknown" and TTL_UNKNOWN or TTL) then
        return hit.result
    end

    local result, temporary = find(appid, name, is_steam)
    if temporary then
        -- better an old answer than none
        return hit and hit.result or result
    end
    cache[key] = { time = os.time(), result = result }
    utils.write_file(cache_path, cjson.encode(cache))
    return result
end

function M.init()
    local dir = fs.join(millennium.steam_path(), "config", "hdrbadges")
    fs.create_directories(dir)
    cache_path = fs.join(dir, "cache.json")
    if not fs.exists(cache_path) then return end
    local ok, data = pcall(cjson.decode, utils.read_file(cache_path) or "")
    if ok and type(data) == "table" then cache = data end
end

return M
