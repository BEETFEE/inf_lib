-- lib.math.groupdigits(number, separator = ',')  /  round(value, places)  /  tonumber(value, base)  /  clamp(value, min, max)
local M = {}

function M.groupdigits(number, separator)
    separator = separator or ','
    local sign, int, dec = tostring(number):match('^(-?)(%d+)(%.?%d*)$')
    if not int then return tostring(number) end
    local parts = {}
    while #int > 3 do
        table.insert(parts, 1, int:sub(-3))
        int = int:sub(1, -4)
    end
    table.insert(parts, 1, int)
    return sign .. table.concat(parts, separator) .. dec
end

function M.round(value, places)
    if not places or places == 0 then
        return value >= 0 and math.floor(value + 0.5) or math.ceil(value - 0.5)
    end
    local m = 10 ^ places
    return (value >= 0 and math.floor(value * m + 0.5) or math.ceil(value * m - 0.5)) / m
end

function M.tonumber(value, base)
    if type(value) == 'string' and not base and value:match('^%s*0[xX]') then base = 16; value = value:gsub('^%s*0[xX]', '') end
    return tonumber(value, base)
end

function M.clamp(value, min, max)
    return math.max(min, math.min(max, value))
end

return M
