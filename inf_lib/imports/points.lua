-- lib.points.new({ coords, distance, onEnter, onExit, nearby, ...custom fields })
-- lib.points.new(coords, distance, { onEnter, onExit, nearby })
-- Callbacks receive the point as their first argument. point:remove() deletes it.
-- onEnter/onExit are checked 4x per second. nearby runs every frame while inside.
if IsDuplicityVersion() then
    return { new = function() error('lib.points is client only', 2) end }
end

local points = {}
local registry = {}
local active = {}
local running = false
local nextId = 0

local Point = {}
Point.__index = Point

function Point:remove()
    if registry[self.id] == nil then return end
    registry[self.id] = nil
    if self.inside then
        self.inside = false
        if self.onExit then self:onExit() end
    end
end

local function start()
    if running then return end
    running = true

    -- coarse pass: who is inside, enter/exit events
    CreateThread(function()
        while next(registry) do
            local me = GetEntityCoords(PlayerPedId())
            local list = {}
            for _, pt in pairs(registry) do
                local d = #(me - pt.coords)
                pt.currentDistance = d
                local inside = d <= pt.distance
                if inside and not pt.inside then
                    pt.inside = true
                    if pt.onEnter then pt:onEnter() end
                elseif not inside and pt.inside then
                    pt.inside = false
                    if pt.onExit then pt:onExit() end
                end
                if inside and pt.nearby then list[#list + 1] = pt end
            end
            active = list
            Wait(250)
        end
        active = {}
        running = false
    end)

    -- fast pass: only the points that have a nearby callback and we are inside
    CreateThread(function()
        while running do
            local list = active
            if #list == 0 then
                Wait(100)
            else
                for i = 1, #list do
                    local pt = list[i]
                    if registry[pt.id] then pt:nearby() end
                end
                Wait(0)
            end
        end
    end)
end

function points.new(a, b, c)
    local data
    if type(a) == 'table' and a.coords ~= nil then
        data = a
    else
        data = c or {}
        data.coords = a
        data.distance = b
    end
    assert(data.coords, 'lib.points.new needs coords')
    assert(data.distance, 'lib.points.new needs distance')

    local c3 = data.coords
    data.coords = vec3(c3.x, c3.y, c3.z)
    nextId = nextId + 1
    data.id = nextId
    data.inside = false
    setmetatable(data, Point)
    registry[data.id] = data
    start()
    return data
end

return points
