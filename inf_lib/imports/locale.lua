-- lib.locale()  loads locales/<lang>.json from the calling resource and
-- defines a global locale(key, ...) helper. Nested keys become "a.b.c".
local dict = {}

local function flatten(t, prefix, out)
    for k, v in pairs(t) do
        local key = prefix and (prefix .. '.' .. k) or k
        if type(v) == 'table' then flatten(v, key, out) else out[key] = tostring(v) end
    end
    return out
end

local function t(key, ...)
    local s = dict[key]
    if not s then return key end
    local first = ...
    if type(first) == 'table' then
        return (s:gsub('%${(.-)}', function(k)
            local v = first[k]
            return v ~= nil and tostring(v) or ('${' .. k .. '}')
        end))
    elseif select('#', ...) > 0 then
        return s:format(...)
    end
    return s
end

return function(lang)
    lang = lang or GetConvar('inf:locale', GetConvar('ox:locale', 'en'))
    local res = GetCurrentResourceName()
    local raw = LoadResourceFile(res, ('locales/%s.json'):format(lang))
        or LoadResourceFile(res, 'locales/en.json')
    if not raw then
        print(('^3[inf_lib] %s has no locales/%s.json^0'):format(res, lang))
        return t
    end
    dict = flatten(json.decode(raw), nil, {})
    _ENV.locale = t
    return t
end
