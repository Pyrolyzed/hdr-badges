-- Reads the HDR row of a PCGamingWiki page's "Video" table.
local M = {}

local STATUS = {
    ["true"] = "yes",
    ["always on"] = "yes",
    ["limited"] = "limited",
    ["hackable"] = "hackable",
    ["false"] = "no",
}

local function trim(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function field(text, name)
    return text:match("\n%s*|%s*" .. name .. "%s*=[ \t]*([^\r\n]*)")
end

--- Wiki markup to plain text.
local function plain(s)
    s = s:gsub("<ref[^>]*/>", ""):gsub("<ref.->.-</ref>", "")
    -- "Term" templates carry the words themselves, the others only decorate
    s = s:gsub("{{[Tt]erm|([^{}|]*)[^{}]*}}", "%1")
    local n
    repeat s, n = s:gsub("{{[^{}]*}}", "") until n == 0
    s = s:gsub("%[%[[^%[%]|]*|([^%[%]]*)%]%]", "%1"):gsub("%[%[([^%[%]]*)%]%]", "%1")
    s = s:gsub("%[%a+://%S+%s+([^%]]*)%]", "%1"):gsub("%[%a+://[^%]]*%]", "")
    s = s:gsub("<br%s*/?>", " "):gsub("<[^>]*>", ""):gsub("''+", "")
    s = s:gsub("%s+", " "):gsub(" ([,.;])", "%1")
    return trim(s)
end

--- Returns status ("yes", "limited", "hackable", "no" or "unknown") and notes.
function M.parse(text)
    text = "\n" .. text
    local value = trim(plain(field(text, "hdr") or "")):lower()
    return STATUS[value] or "unknown", plain(field(text, "hdr notes") or "")
end

return M
