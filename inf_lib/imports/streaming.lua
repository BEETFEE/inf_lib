-- lib.requestModel / requestAnimDict / requestAnimSet / requestNamedPtfxAsset (name, timeout = 500)
-- Each waits (must run in a thread) and raises an error on timeout. Returns what it was given.
if IsDuplicityVersion() then
    local function no() error('streaming functions are client only', 2) end
    return { requestModel = no, requestAnimDict = no, requestAnimSet = no, requestNamedPtfxAsset = no }
end

local function waitUntil(isLoaded, request, what, timeout)
    if isLoaded() then return end
    timeout = timeout or 500
    request()
    local limit = GetGameTimer() + timeout
    while not isLoaded() do
        if GetGameTimer() > limit then
            error(('failed to load %s (timed out after %dms)'):format(what, timeout), 3)
        end
        Wait(0)
    end
end

local S = {}

function S.requestModel(model, timeout)
    if type(model) == 'string' then model = GetHashKey(model) end
    if not IsModelValid(model) and not IsModelInCdimage(model) then
        error(('model %s is not valid'):format(tostring(model)), 2)
    end
    waitUntil(function() return HasModelLoaded(model) end, function() RequestModel(model) end, 'model ' .. tostring(model), timeout)
    return model
end

function S.requestAnimDict(dict, timeout)
    if not DoesAnimDictExist(dict) then error(('animation dict %q does not exist'):format(tostring(dict)), 2) end
    waitUntil(function() return HasAnimDictLoaded(dict) end, function() RequestAnimDict(dict) end, 'anim dict ' .. dict, timeout)
    return dict
end

function S.requestAnimSet(set, timeout)
    waitUntil(function() return HasAnimSetLoaded(set) end, function() RequestAnimSet(set) end, 'anim set ' .. set, timeout)
    return set
end

function S.requestNamedPtfxAsset(name, timeout)
    waitUntil(function() return HasNamedPtfxAssetLoaded(name) end, function() RequestNamedPtfxAsset(name) end, 'ptfx asset ' .. name, timeout)
    return name
end

return S
