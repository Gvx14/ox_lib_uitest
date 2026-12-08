--[[
    ox_lib_uitest - server
    ---------------------------------------------------------------
    Provides the callbacks the menus use, including the server-side ox_lib check
    that shows up in the /oxtest menu as "server (ox_lib)".

    There is only one command:  /oxtest  (opens the client menu)
]]

-- Opens the test menu in the player's game. Registered here so /oxtest exists for every client,
-- not only for players whose client script loaded the command.
lib.addCommand('oxtest', {
    help = 'Open the ox_lib function and UI test menu (run it in game, not from the server console)',
}, function(source)
    if source == 0 then
        print('[ox_lib_uitest] /oxtest has to be run from inside the game: the test menu and the server check are both client-side menu entries.')
        return
    end

    TriggerClientEvent('ox_lib_uitest:openMenu', source)
end)

lib.callback.register('oxtest:ping', function(source, message)
    lib.print.info(('Received callback from %s: %s'):format(source, tostring(message)))

    return ('pong (%s)'):format(tostring(message))
end)

-- Server-side ox_lib check, run from the "server (ox_lib)" entry in the /oxtest menu.
-- Exercises lib.callback on the server, lib.print and the server-side state/version lookups.
lib.callback.register('oxtest:serverInfo', function(source)
    local state = GetResourceState('ox_lib')
    local version = GetResourceMetadata('ox_lib', 'version', 0) or 'unknown version'

    lib.print.info(('server info requested by %s: ox_lib state=%s version=%s'):format(tostring(source), state, tostring(version)))

    return { state = state, version = version }
end)
