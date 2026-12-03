
-- inf_lib/imports/zones.lua
-- Client-side box zones compatible with JG Mechanic.
--
-- Usage:
-- lib.zones.box({
--     coords = vector3(0.0, 0.0, 0.0),
--     size = vector3(5.0, 5.0, 5.0),
--     rotation = 0.0,
--     debug = false,
--     onEnter = function(self) end,
--     onExit = function(self) end
-- })
--
-- Supported methods:
-- zone:remove()
-- zone:contains(coords)
-- zone:setCoords(coords)
-- zone:setSize(size)
-- zone:setRotation(rotation)

if IsDuplicityVersion() then
    return {
        box = function()
            error('lib.zones.box is client only', 2)
        end
    }
end

local zones = {}
local registry = {}
local nextId = 0
local running = false

local BoxZone = {}
BoxZone.__index = BoxZone

local function ToVector3(value)
    assert(value and value.x and value.y and value.z,
        'Invalid coordinates or size supplied to lib.zones.box')

    return vector3(value.x, value.y, value.z)
end

local function IsInside(zone, coords)
    local dx = coords.x - zone.coords.x
    local dy = coords.y - zone.coords.y
    local dz = coords.z - zone.coords.z

    local radians = math.rad(zone.rotation)
    local cos = math.cos(radians)
    local sin = math.sin(radians)

    -- Convert world coordinates into the zone's rotated local space.
    local localX = dx * cos + dy * sin
    local localY = -dx * sin + dy * cos

    return math.abs(localX) <= zone.size.x * 0.5
        and math.abs(localY) <= zone.size.y * 0.5
        and math.abs(dz) <= zone.size.z * 0.5
end

function BoxZone:contains(coords)
    if not coords then return false end
    return IsInside(self, coords)
end

function BoxZone:remove()
    if not registry[self.id] then return end

    registry[self.id] = nil

    if self.inside then
        self.inside = false

        if self.onExit then
            self:onExit()
        end
    end
end

function BoxZone:setCoords(coords)
    self.coords = ToVector3(coords)
end

function BoxZone:setSize(size)
    self.size = ToVector3(size)
end

function BoxZone:setRotation(rotation)
    self.rotation = tonumber(rotation) or 0.0
end

local function StartZoneThread()
    if running then return end

    running = true

    CreateThread(function()
        while next(registry) do
            local ped = PlayerPedId()

            if ped ~= 0 and DoesEntityExist(ped) then
                local playerCoords = GetEntityCoords(ped)

                for _, zone in pairs(registry) do
                    if registry[zone.id] then
                        local inside = IsInside(zone, playerCoords)

                        if inside and not zone.inside then
                            zone.inside = true

                            if zone.onEnter then
                                zone:onEnter()
                            end
                        elseif not inside and zone.inside then
                            zone.inside = false

                            if zone.onExit then
                                zone:onExit()
                            end
                        end
                    end
                end
            end

            Wait(100)
        end

        running = false
    end)
end

function zones.box(data)
    assert(type(data) == 'table',
        'lib.zones.box requires a configuration table')

    assert(data.coords,
        'lib.zones.box requires coords')

    assert(data.size,
        'lib.zones.box requires size')

    nextId = nextId + 1

    local zone = {
        id = nextId,
        coords = ToVector3(data.coords),
        size = ToVector3(data.size),
        rotation = tonumber(data.rotation) or 0.0,
        debug = data.debug == true,
        onEnter = data.onEnter,
        onExit = data.onExit,
        inside = false
    }

    setmetatable(zone, BoxZone)

    registry[zone.id] = zone

    StartZoneThread()

    return zone
end

return zones
