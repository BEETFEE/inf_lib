-- lib.print.error / warn / info / verbose / debug (...)   tables are printed as JSON
-- Level is set with the convar  inf:printlevel  (error, warn, info, verbose, debug). Default: info.
local resource = GetCurrentResourceName()
local levels = { error = 1, warn = 2, info = 3, verbose = 4, debug = 5 }
local colors = { error = '^1', warn = '^3', info = '^2', verbose = '^4', debug = '^5' }

local function current()
    return levels[GetConvar('inf:printlevel', GetConvar('ox:printlevel', 'info'))] or levels.info
end

local function fmt(...)
    local out = {}
    for i = 1, select('#', ...) do
        local v = select(i, ...)
        out[i] = type(v) == 'table' and json.encode(v, { indent = true, sort_keys = true }) or tostring(v)
    end
    return table.concat(out, '\t')
end

local P = {}
for name, level in pairs(levels) do
    P[name] = function(...)
        if level <= current() then
            print(('%s[%s] [%s]^7 %s'):format(colors[name], name:upper(), resource, fmt(...)))
        end
    end
end
return P
