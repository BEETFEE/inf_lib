-- lib.table.contains / matches / deepclone / merge / freeze
local T = {}

local function isArray(t)
    local n = 0
    for k in pairs(t) do
        if type(k) ~= 'number' then return false end
        n = n + 1
    end
    return n == #t
end

-- contains(tbl, value): true if value is one of tbl's values.
-- If value is a table, true when every one of its values is in tbl.
function T.contains(tbl, value)
    if type(value) == 'table' then
        for _, v in pairs(value) do
            if not T.contains(tbl, v) then return false end
        end
        return true
    end
    for _, v in pairs(tbl) do
        if v == value then return true end
    end
    return false
end

-- matches(a, b): deep equality
function T.matches(a, b)
    if a == b then return true end
    if type(a) ~= 'table' or type(b) ~= 'table' then return false end
    for k, v in pairs(a) do
        if not T.matches(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

function T.deepclone(tbl, seen)
    if type(tbl) ~= 'table' then return tbl end
    seen = seen or {}
    if seen[tbl] then return seen[tbl] end
    local copy = {}
    seen[tbl] = copy
    for k, v in pairs(tbl) do copy[T.deepclone(k, seen)] = T.deepclone(v, seen) end
    return setmetatable(copy, getmetatable(tbl))
end

-- merge(t1, t2, addDuplicateNumbers = true): merges t2 into t1 and returns t1.
-- Arrays are appended. Numbers under the same key are added unless addDuplicateNumbers is false.
function T.merge(t1, t2, addDuplicateNumbers)
    if addDuplicateNumbers == nil then addDuplicateNumbers = true end
    local arrays = isArray(t1) and isArray(t2)
    for k, v in pairs(t2) do
        if arrays then
            t1[#t1 + 1] = v
        elseif type(v) == 'table' and type(t1[k]) == 'table' then
            T.merge(t1[k], v, addDuplicateNumbers)
        elseif addDuplicateNumbers and type(v) == 'number' and type(t1[k]) == 'number' then
            t1[k] = t1[k] + v
        else
            t1[k] = v
        end
    end
    return t1
end

function T.freeze(tbl)
    for k, v in pairs(tbl) do
        if type(v) == 'table' then tbl[k] = T.freeze(v) end
    end
    return setmetatable({}, {
        __index = tbl,
        __newindex = function() error('attempt to modify a frozen table', 2) end,
        __len = function() return #tbl end,
        __pairs = function() return next, tbl, nil end,
    })
end

return T
