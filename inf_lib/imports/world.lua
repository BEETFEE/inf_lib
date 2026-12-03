-- lib.getNearbyPlayers(coords, maxDistance, includePlayer)  -> { { id, ped, coords } }
-- lib.getClosestPlayer(coords, maxDistance, includePlayer)  -> id, ped, coords
-- lib.getNearbyVehicles(coords, maxDistance, includePlayerVehicle) -> { { vehicle, coords } }
-- lib.playAnim(wait, dict, name, blendIn, blendOut, duration, flag, playbackRate, lockX, lockY, lockZ)
if IsDuplicityVersion() then
    local function no() error('this function is client only', 2) end
    return { getNearbyPlayers = no, getClosestPlayer = no, getNearbyVehicles = no, playAnim = no }
end

local W = {}

local function v3(c) return vec3(c.x, c.y, c.z) end

function W.getNearbyPlayers(coords, maxDistance, includePlayer)
    local origin, out, me = v3(coords), {}, PlayerId()
    for _, id in ipairs(GetActivePlayers()) do
        if includePlayer or id ~= me then
            local ped = GetPlayerPed(id)
            local pc = GetEntityCoords(ped)
            if #(origin - pc) <= maxDistance then out[#out + 1] = { id = id, ped = ped, coords = pc } end
        end
    end
    return out
end

function W.getClosestPlayer(coords, maxDistance, includePlayer)
    local origin, best, bestDist = v3(coords), nil, maxDistance
    for _, p in ipairs(W.getNearbyPlayers(coords, maxDistance, includePlayer)) do
        local d = #(origin - p.coords)
        if d <= bestDist then best, bestDist = p, d end
    end
    if best then return best.id, best.ped, best.coords end
end

function W.getNearbyVehicles(coords, maxDistance, includePlayerVehicle)
    local origin, out = v3(coords), {}
    local own = not includePlayerVehicle and GetVehiclePedIsIn(PlayerPedId(), false) or 0
    for _, veh in ipairs(GetGamePool('CVehicle')) do
        if veh ~= own then
            local vc = GetEntityCoords(veh)
            if #(origin - vc) <= maxDistance then out[#out + 1] = { vehicle = veh, coords = vc } end
        end
    end
    return out
end

function W.playAnim(wait, dict, name, blendIn, blendOut, duration, flag, playbackRate, lockX, lockY, lockZ)
    lib.requestAnimDict(dict)
    TaskPlayAnim(PlayerPedId(), dict, name, blendIn or 4.0, blendOut or -1.0, duration or -1, flag or 0, playbackRate or 0.0, lockX, lockY, lockZ)
    RemoveAnimDict(dict)
    if wait and wait > 0 then Wait(wait) end
end

return W
