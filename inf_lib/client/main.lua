local function notify(data)
    if type(data) == 'string' then data = { description = data } end
    SendNUIMessage({ type = 'notify', data = data })
end

exports('notify', notify)
RegisterNetEvent('inf_lib:notify', notify)

-- ---------- progress bar ----------
local active = false

local function progressBar(data)
    if active then return false end
    active = true

    local duration = data.duration or 3000
    local disable = data.disable or {}
    local cancelled = false
    local ped = PlayerPedId()
    local anim = data.anim

    SendNUIMessage({
        type = 'progress', show = true,
        label = data.label or '', duration = duration, canCancel = data.canCancel and true or false,
    })

    if anim and anim.dict then
        RequestAnimDict(anim.dict)
        while not HasAnimDictLoaded(anim.dict) do Wait(0) end
        TaskPlayAnim(ped, anim.dict, anim.clip, 3.0, 3.0, -1, anim.flag or 49, 0, false, false, false)
    end

    local endAt = GetGameTimer() + duration
    while GetGameTimer() < endAt do
        if disable.move then
            DisableControlAction(0, 30, true); DisableControlAction(0, 31, true)
            DisableControlAction(0, 21, true); DisableControlAction(0, 22, true)
        end
        if disable.car then
            DisableControlAction(0, 63, true); DisableControlAction(0, 64, true)
            DisableControlAction(0, 71, true); DisableControlAction(0, 72, true)
        end
        if disable.combat then
            DisablePlayerFiring(PlayerId(), true)
            DisableControlAction(0, 24, true); DisableControlAction(0, 25, true)
        end
        if IsEntityDead(ped) or (data.canCancel and IsControlJustPressed(0, 73)) then
            cancelled = true
            break
        end
        Wait(0)
    end

    SendNUIMessage({ type = 'progress', show = false })
    if anim and anim.dict then StopAnimTask(ped, anim.dict, anim.clip, 1.0) end
    active = false
    return not cancelled
end

exports('progressBar', progressBar)

-- ---------- input dialog ----------
local inputPromise

local function inputDialog(heading, rows, options)
    if inputPromise then return nil end
    inputPromise = promise.new()
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'input',
        heading = heading,
        rows = rows,
        allowCancel = not options or options.allowCancel ~= false,
    })
    local result = Citizen.Await(inputPromise)
    inputPromise = nil
    SetNuiFocus(false, false)
    return result
end

RegisterNUICallback('inputResult', function(data, cb)
    cb({})
    if inputPromise then inputPromise:resolve(data.values) end
end)

exports('inputDialog', inputDialog)

-- ---------- alert dialog ----------
local alertPromise

local function alertDialog(data)
    if alertPromise then return 'cancel' end
    alertPromise = promise.new()
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'alert',
        header = data.header,
        content = data.content,
        cancel = data.cancel and true or false,
        labels = data.labels,
    })
    local result = Citizen.Await(alertPromise)
    alertPromise = nil
    SetNuiFocus(false, false)
    return result
end

RegisterNUICallback('alertResult', function(data, cb)
    cb({})
    if alertPromise then alertPromise:resolve(data.result) end
end)

exports('alertDialog', alertDialog)

-- ---------- context menus ----------
local contexts = {}
local openId

local function registerContext(ctx)
    if type(ctx) ~= 'table' or not ctx.id then error('registerContext needs a table with an id', 2) end
    contexts[ctx.id] = ctx
end

local function showContext(id)
    local ctx = contexts[id]
    if not ctx then error(('context %q is not registered'):format(tostring(id)), 2) end
    openId = id

    local opts = {}
    for i, o in ipairs(ctx.options or {}) do
        opts[i] = {
            title = o.title,
            description = o.description,
            disabled = o.disabled,
            readOnly = o.readOnly,
            arrow = (o.menu ~= nil) or nil,
            metadata = o.metadata,
            progress = o.progress,
        }
    end

    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'context',
        title = ctx.title,
        menu = ctx.menu,
        canClose = ctx.canClose ~= false,
        options = opts,
    })
end

local function hideContext(runExit)
    if not openId then return end
    local ctx = contexts[openId]
    openId = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'context', hide = true })
    if runExit and ctx and ctx.onExit then ctx.onExit() end
end

RegisterNUICallback('contextSelect', function(data, cb)
    cb({})
    local ctx = openId and contexts[openId]
    local o = ctx and ctx.options and ctx.options[tonumber(data.index)]
    if not o or o.disabled or o.readOnly then return end

    if o.menu then return showContext(o.menu) end

    hideContext(false)
    if o.onSelect then o.onSelect(o.args) end
    if o.event then TriggerEvent(o.event, o.args) end
    if o.serverEvent then TriggerServerEvent(o.serverEvent, o.args) end
end)

RegisterNUICallback('contextBack', function(_, cb)
    cb({})
    local ctx = openId and contexts[openId]
    if ctx and ctx.menu then showContext(ctx.menu) end
end)

RegisterNUICallback('contextClose', function(_, cb)
    cb({})
    hideContext(true)
end)

exports('registerContext', registerContext)
exports('showContext', showContext)
exports('hideContext', hideContext)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if openId or inputPromise or alertPromise then SetNuiFocus(false, false) end
end)

-- ---------- text UI ----------
local textUI = { open = false, text = nil }

local function showTextUI(text, options)
    textUI.open, textUI.text = true, text
    SendNUIMessage({
        type = 'textui', show = true, text = tostring(text),
        position = options and options.position or 'right-center',
    })
end

local function hideTextUI()
    if not textUI.open then return end
    textUI.open, textUI.text = false, nil
    SendNUIMessage({ type = 'textui', show = false })
end

exports('showTextUI', showTextUI)
exports('hideTextUI', hideTextUI)
exports('isTextUIOpen', function() return textUI.open, textUI.text end)

-- ---------- self-test (F8 console) ----------
--   inflibping        checks that inf_lib callbacks work between client and server
--   inflibping core   checks that qbx_core answers through inf_lib
RegisterCommand('inflibping', function(_, args)
    CreateThread(function()
        if args[1] == 'core' then
            local characters, amount = lib.callback.await('qbx_core:server:getCharacters', false)
            if characters == nil then
                print('^1[inf_lib] qbx_core did not answer. It is not registering its callbacks through inf_lib (run infcheck in the server console).^0')
            else
                print(('^2[inf_lib] qbx_core answered: %d character(s), server allows %s^0'):format(#characters, tostring(amount)))
            end
            return
        end

        local reply = lib.callback.await('inf_lib:ping', false)
        if reply then
            print('^2[inf_lib] callbacks work: ' .. reply .. '^0')
        else
            print('^1[inf_lib] no reply from the server. Check inf_lib is started and the server console for errors.^0')
        end
    end)
end, false)
