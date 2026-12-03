-- lib.cache.ped, .vehicle (false on foot), .seat (false on foot), .playerId, .serverId, .resource, .game
-- lib.onCache('vehicle', function(value, oldValue) end)
if IsDuplicityVersion() then
    return setmetatable({}, { __index = function() error('lib.cache is client only', 2) end })
end

local data = {
    playerId = PlayerId(),
    serverId = GetPlayerServerId(PlayerId()),
    resource = GetCurrentResourceName(),
    game = 'fivem',
    vehicle = false,
    seat = false,
}
local lastPed = PlayerPedId()
local listeners = {}

local cache = setmetatable({}, {
    __index = function(_, k)
        if k == 'ped' then return PlayerPedId() end
        return data[k]
    end,
})

rawset(cache, '_listen', function(key, cb)
    listeners[key] = listeners[key] or {}
    listeners[key][#listeners[key] + 1] = cb
end)

local function update(key, value)
    local old = data[key]
    if old == value then return end
    data[key] = value
    for _, cb in ipairs(listeners[key] or {}) do cb(value, old) end
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if ped ~= lastPed then
            local old = lastPed
            lastPed = ped
            for _, cb in ipairs(listeners.ped or {}) do cb(ped, old) end
        end

        local veh = GetVehiclePedIsIn(ped, false)
        local seat = false
        if veh ~= 0 then
            for s = -1, GetVehicleModelNumberOfSeats(GetEntityModel(veh)) - 2 do
                if GetPedInVehicleSeat(veh, s) == ped then seat = s break end
            end
        end
        update('vehicle', veh ~= 0 and veh or false)
        update('seat', seat)
        Wait(100)
    end
end)

return cache
