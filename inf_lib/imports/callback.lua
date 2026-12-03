-- Same signatures as ox_lib, so code written for it works unchanged:
-- lib.callback.register(name, fn)                 fn(source, ...) on server, fn(...) on client
-- lib.callback.await(name, delay, ...)            client -> server. delay is false, or a minimum ms between calls
-- lib.callback.await(name, playerId, ...)         server -> client
-- lib.callback(name, delay | playerId, cb, ...)   same, but calls cb(...) instead of waiting
local isServer = IsDuplicityVersion()
local resource = GetCurrentResourceName()
local replyEvent = ('__inf_cb_reply:%s'):format(resource)

local callback = { timeout = 10000 }
local handlers, registered, pending = {}, {}, {}
local nextKey = 0

RegisterNetEvent(replyEvent, function(key, ...)
    local entry = pending[key]
    if not entry then return end
    -- on the server only accept the reply from the player we asked
    if isServer and source ~= entry.target then return end
    pending[key] = nil
    entry.p:resolve(table.pack(...))
end)

function callback.register(name, fn)
    handlers[name] = fn
    if registered[name] then return end
    registered[name] = true

    RegisterNetEvent('__inf_cb:' .. name, function(replyResource, key, ...)
        local src = source
        local handler = handlers[name]
        if not handler then return end

        local out
        if isServer then out = table.pack(pcall(handler, src, ...))
        else out = table.pack(pcall(handler, ...)) end

        if not out[1] then
            print(('^1[inf_lib] callback "%s" errored: %s^0'):format(name, out[2]))
            out = table.pack(true)
        end

        local ev = '__inf_cb_reply:' .. replyResource
        if isServer then TriggerClientEvent(ev, src, key, table.unpack(out, 2, out.n))
        else TriggerServerEvent(ev, key, table.unpack(out, 2, out.n)) end
    end)
end

local function call(name, target, ...)
    nextKey = nextKey + 1
    local key = nextKey
    local p = promise.new()
    pending[key] = { p = p, target = target }

    SetTimeout(callback.timeout, function()
        local entry = pending[key]
        if entry then
            pending[key] = nil
            print(('^3[inf_lib] callback "%s" timed out. Nothing answered it: is the resource that registers it started, and does it use inf_lib (not ox_lib)? ox_lib and inf_lib callbacks cannot talk to each other.^0'):format(name))
            entry.p:resolve(table.pack())
        end
    end)

    local ev = '__inf_cb:' .. name
    if isServer then TriggerClientEvent(ev, target, resource, key, ...)
    else TriggerServerEvent(ev, resource, key, ...) end

    local res = Citizen.Await(p)
    return table.unpack(res, 1, res.n)
end

local lastCall = {}

-- client side: delay = false means no limit, a number is the minimum ms between calls of this callback
local function tooSoon(name, delay)
    if type(delay) ~= 'number' then return false end
    local now = GetGameTimer()
    if lastCall[name] and now - lastCall[name] < delay then
        print(('^3[inf_lib] callback "%s" called too quickly (limit %dms)^0'):format(name, delay))
        return true
    end
    lastCall[name] = now
    return false
end

function callback.await(name, ...)
    if isServer then return call(name, ...) end
    local delay = ...                       -- first argument is `delay`, it is not sent to the server
    if tooSoon(name, delay) then return end
    return call(name, nil, select(2, ...))
end

setmetatable(callback, {
    __call = function(_, name, targetOrDelay, cb, ...)
        local args = table.pack(...)
        CreateThread(function()
            if isServer then
                cb(call(name, targetOrDelay, table.unpack(args, 1, args.n)))
            elseif not tooSoon(name, targetOrDelay) then
                cb(call(name, nil, table.unpack(args, 1, args.n)))
            end
        end)
    end,
})

return callback
