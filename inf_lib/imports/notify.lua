-- client: lib.notify({ title, description, type = 'inform'|'success'|'error', duration })
-- server: lib.notify(playerId, { ... })
if IsDuplicityVersion() then
    return function(target, data)
        TriggerClientEvent('inf_lib:notify', target, data)
    end
end
return function(data) exports.inf_lib:notify(data) end
