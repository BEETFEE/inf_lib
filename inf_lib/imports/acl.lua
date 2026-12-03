-- lib.addAce(principal, ace, allow = true) / removeAce / addPrincipal(child, parent) / removePrincipal
-- Arguments are checked before being passed to the console, so player-supplied values can't inject commands.
if not IsDuplicityVersion() then
    local function no() error('ace functions are server only', 2) end
    return { addAce = no, removeAce = no, addPrincipal = no, removePrincipal = no }
end

local function safe(...)
    for i = 1, select('#', ...) do
        local v = select(i, ...)
        if type(v) ~= 'string' or not v:match('^[%w%._:%-]+$') then
            error(('invalid ace/principal value %q'):format(tostring(v)), 3)
        end
    end
end

local A = {}

function A.addAce(principal, ace, allow)
    safe(principal, ace)
    ExecuteCommand(('add_ace %s %s %s'):format(principal, ace, allow == false and 'deny' or 'allow'))
end

function A.removeAce(principal, ace, allow)
    safe(principal, ace)
    ExecuteCommand(('remove_ace %s %s %s'):format(principal, ace, allow == false and 'deny' or 'allow'))
end

function A.addPrincipal(child, parent)
    safe(child, parent)
    ExecuteCommand(('add_principal %s %s'):format(child, parent))
end

function A.removePrincipal(child, parent)
    safe(child, parent)
    ExecuteCommand(('remove_principal %s %s'):format(child, parent))
end

return A
