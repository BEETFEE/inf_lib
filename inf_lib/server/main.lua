-- Self-test for the callback system: in-game, press F8 and run  inflibping
lib.callback.register('inf_lib:ping', function()
    return ('pong from inf_lib %s'):format(GetResourceMetadata('inf_lib', 'version', 0) or '?')
end)
