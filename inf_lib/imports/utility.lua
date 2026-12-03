-- lib.waitFor(cb, errMsg, timeout)   lib.checkDependency(resource, minVersion, printMessage)
-- lib.versionCheck(repository)       lib.logger(source, event, message, ...)
local U = {}
local isServer = IsDuplicityVersion()

-- Waits until cb() returns something other than nil, then returns it (must run in a thread).
-- timeout defaults to 1000 ms. Pass false to wait forever.
function U.waitFor(cb, errMsg, timeout)
    local value = cb()
    if value ~= nil then return value end

    local limit = timeout ~= false and (GetGameTimer() + (timeout or 1000)) or nil
    while value == nil do
        Wait(0)
        value = cb()
        if limit and GetGameTimer() > limit then
            error(('%s (timed out after %dms)'):format(errMsg or 'failed to resolve callback', timeout or 1000), 2)
        end
    end
    return value
end

-- ox names are mapped to our own resources, and their version numbers are not compared.
-- ox_inventory is only mapped if you run your own inventory:  set inf:inventory "inf_inventory"
local aliases = { ox_lib = 'inf_lib', ox_target = 'inf_target' }
local inventory = GetConvar('inf:inventory', '')
if inventory ~= '' then aliases.ox_inventory = inventory end

local function parse(v)
    local t = {}
    for n in tostring(v):gmatch('%d+') do t[#t + 1] = tonumber(n) end
    return t
end

local function compare(a, b)
    for i = 1, math.max(#a, #b) do
        local x, y = a[i] or 0, b[i] or 0
        if x ~= y then return x < y and -1 or 1 end
    end
    return 0
end

function U.checkDependency(resource, minimumVersion, printMessage)
    local target = aliases[resource] or resource
    local state = GetResourceState(target)
    if state ~= 'started' and state ~= 'starting' then
        if printMessage ~= false then print(('^1[inf_lib] %s requires %s, which is not started^0'):format(GetCurrentResourceName(), target)) end
        return false, 'missing'
    end
    if target ~= resource or not minimumVersion then return true end

    local op, wanted = tostring(minimumVersion):match('^([<>=]*)%s*(.+)$')
    if op == '' then op = '>=' end
    local current = GetResourceMetadata(resource, 'version', 0)
    if not current then return true end

    local c = compare(parse(current), parse(wanted))
    local ok = (op == '>=' and c >= 0) or (op == '>' and c > 0) or (op == '<=' and c <= 0)
        or (op == '<' and c < 0) or (op == '=' and c == 0) or (op == '==' and c == 0)
    if not ok and printMessage ~= false then
        print(('^1[inf_lib] %s requires %s %s %s (found %s)^0'):format(GetCurrentResourceName(), resource, op, wanted, current))
    end
    return ok, ok and nil or 'version'
end

-- We don't contact GitHub for update checks.
function U.versionCheck() return true end

-- Server only. Fires the event  inf_lib:logger(source, event, message, ...)  for any logging resource to use.
-- Set  set inf:logger:console 1  to also print every log line to the console.
function U.logger(source, event, message, ...)
    if not isServer then return end
    TriggerEvent('inf_lib:logger', source, event, message, ...)
    if GetConvarInt('inf:logger:console', 0) == 1 then
        print(('^5[LOG] ^7%s | %s | %s'):format(tostring(event), tostring(source), tostring(message)))
    end
end

return U
