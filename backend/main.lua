local logger     = require("logger")
local millennium = require("millennium")
local lookup     = require("lookup")

-- registers the RPC functions the frontend calls via `backend.*`
require("rpc_functions")

local function on_load()
    logger:info("HDR Badges loaded (Millennium " .. millennium.version() .. ")")
    lookup.init()
    millennium.ready()
end

local function on_unload()
    logger:info("HDR Badges unloaded")
end

return {
    on_load = on_load,
    on_unload = on_unload,
    -- The library page draws the names of a game's collections over the hero art
    -- with GetAppsCollectionList. Method names survive Steam's minifier, unlike
    -- class names, so this puts the badge first in that row.
    patches = {
        {
            find = [[children:this\.GetAppsCollectionList\(\w+\)]],
            file = [[chunk~[0-9a-f]+\.js]],
            transforms = {
                {
                    match = [[children:this\.GetAppsCollectionList\((\w+)\)]],
                    replace = [[children:[#{{self}}?.hdrBadge?.render?.(\1),this.GetAppsCollectionList(\1)] ]],
                },
            },
        },
    },
}
