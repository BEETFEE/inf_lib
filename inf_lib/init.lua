-- Usage in any resource manifest:  shared_script '@inf_lib/init.lua'
-- Optional manifest line to auto-load locales/<lang>.json:  inf_lib 'locale'
if rawget(_G, 'lib') then return end

local LIB = 'inf_lib'
local isServer = IsDuplicityVersion()

local function loadFile(resource, path, env)
    local src = LoadResourceFile(resource, path)
    if not src then return nil, ('missing file %s/%s'):format(resource, path) end
    return load(src, ('@@%s/%s'):format(resource, path), 't', env or _ENV)
end

-- Several small functions live in one file. lib.<name> loads the whole bundle once.
local bundles = {
    requestModel = 'streaming', requestAnimDict = 'streaming', requestAnimSet = 'streaming', requestNamedPtfxAsset = 'streaming',
    getClosestPlayer = 'world', getNearbyPlayers = 'world', getNearbyVehicles = 'world', playAnim = 'world',
    getVehicleProperties = 'vehicleProperties', setVehicleProperties = 'vehicleProperties',
    addAce = 'acl', removeAce = 'acl', addPrincipal = 'acl', removePrincipal = 'acl',
    waitFor = 'utility', checkDependency = 'utility', versionCheck = 'utility', logger = 'utility',
    showTextUI = 'textui', hideTextUI = 'textui', isTextUIOpen = 'textui',
}

local lib = setmetatable({
    name = LIB,
    context = isServer and 'server' or 'client',
}, {
    __index = function(self, key)
        if type(key) ~= 'string' then return nil end

        local file = bundles[key] or key
        local path = ('imports/%s.lua'):format(file)
        local fn, err = loadFile(LIB, path)
        if not fn then
            if LoadResourceFile(LIB, path) then error(err, 2) end
            return nil
        end

        local mod = fn()
        if bundles[key] then
            for k, v in pairs(mod) do rawset(self, k, v) end
            return rawget(self, key)
        end
        rawset(self, key, mod)
        return mod
    end,
})

local function resolve(modname)
    local res, rest = modname:match('^@([^.]+)%.(.+)$')
    res = res or GetCurrentResourceName()
    local path = (rest or modname):gsub('%.', '/')
    return res, path
end

-- lib.require('modules.thing')  or  lib.require('@other_resource.modules.thing')  (cached)
local required = {}
function lib.require(modname)
    local res, path = resolve(modname)
    local id = res .. ':' .. path
    if required[id] ~= nil then return required[id] end

    local fn, err = loadFile(res, path .. '.lua')
    if not fn then fn = loadFile(res, path .. '/init.lua') end
    if not fn then error(('module %q not found: %s'):format(modname, err), 2) end

    local result = fn()
    if result == nil then result = true end
    required[id] = result
    return result
end

-- lib.load('config.client')  runs a module and returns its result. Not cached.
-- Returns nil, error when the file is missing or errors.
function lib.load(modname, env)
    local res, path = resolve(modname)
    local fn, err = loadFile(res, path .. '.lua', env)
    if not fn then fn = loadFile(res, path .. '/init.lua', env) end
    if not fn then return nil, err end

    local ok, result = pcall(fn)
    if not ok then return nil, result end
    return result
end

_ENV.lib = lib

-- ox_lib replaces the global `require` so that  require 'config.server'  loads <this resource>/config/server.lua
-- (and  require '@other_resource.some.module'  loads from another resource). qbx_core depends on this.
_ENV.require = function(modname) return lib.require(modname) end

-- global `cache`. Server: cache.resource, cache.game.
-- Client: also cache.ped, cache.vehicle, cache.playerId, cache.serverId, cache.seat
if rawget(_G, 'cache') == nil then
    if isServer then
        _ENV.cache = { resource = GetCurrentResourceName(), game = GetGameName() }
    else
        _ENV.cache = setmetatable({}, {
            __index = function(_, k) return lib.cache[k] end,
        })
    end
end

-- manifest line  inf_lib 'locale'
do
    local res = GetCurrentResourceName()
    for i = 0, GetNumResourceMetadata(res, LIB) - 1 do
        if GetResourceMetadata(res, LIB, i) == 'locale' then lib.locale() end
    end
end
