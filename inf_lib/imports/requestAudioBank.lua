
-- lib.requestAudioBank(audioBank, timeout)
-- Requests a script audio bank and waits for it to load.
-- Returns true when loaded, errors if it times out.

if IsDuplicityVersion() then
    return function()
        error('lib.requestAudioBank is client only', 2)
    end
end

return function(audioBank, timeout)
    assert(type(audioBank) == 'string', 'Audio bank name must be a string')

    timeout = timeout or 500

    if HasScriptAudioBankLoaded(audioBank) then
        return true
    end

    RequestScriptAudioBank(audioBank, false, -1)

    local deadline = GetGameTimer() + timeout

    while not HasScriptAudioBankLoaded(audioBank) do
        if GetGameTimer() >= deadline then
            return false
        end

        Wait(0)
    end

    return true
end
