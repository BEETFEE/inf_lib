-- lib.addCommand(name | {names}, { help, params = {{name, type, help, optional}}, restricted }, cb)
-- cb(source, args, raw). Param types: string, number, playerId, longString.
-- restricted: true (needs ace command.<name>) or an ace principal like 'group.admin'.
if not IsDuplicityVersion() then
    return function() error('lib.addCommand is server only', 2) end
end

local function fail(src, msg)
    if src == 0 then print(msg)
    else TriggerClientEvent('inf_lib:notify', src, { type = 'error', description = msg }) end
end

return function(name, props, cb)
    props = props or {}
    local params = props.params or {}
    local restricted = props.restricted
    local names = type(name) == 'table' and name or { name }

    for _, n in ipairs(names) do
        if type(restricted) == 'string' then
            ExecuteCommand(('add_ace %s command.%s allow'):format(restricted, n))
        end

        RegisterCommand(n, function(source, args, raw)
            local parsed = {}
            if #params == 0 then parsed = args end
            for i, p in ipairs(params) do
                local v = args[i]
                if p.type == 'longString' and #args >= i then v = table.concat(args, ' ', i) end

                if v == nil or v == '' then
                    if not p.optional then return fail(source, ('Missing argument: %s'):format(p.name)) end
                else
                    if p.type == 'number' then
                        v = tonumber(v)
                        if not v then return fail(source, ('%s must be a number'):format(p.name)) end
                    elseif p.type == 'playerId' then
                        v = (v == 'me' and source ~= 0) and source or tonumber(v)
                        if not v or not GetPlayerName(v) then return fail(source, 'That player is not online') end
                    end
                    parsed[p.name] = v
                end
            end
            cb(source, parsed, raw)
        end, restricted ~= nil and restricted ~= false)
    end
end
