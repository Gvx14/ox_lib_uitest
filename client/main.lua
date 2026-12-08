local settings = {
    notifyTitle = 'ox_lib test',
    notifyDescription = 'Notifying you from ox_lib',
    textuiText = '[E] TextUI test (auto-hides in 4 seconds)',
    dialogHeader = 'Alert Dialog test',
    dialogContent = 'Press **Confirm** or **Cancel**',
    contextTitle = '**Context Menu** test',
    contextButton = 'Normal button',
    contextButtonDescription = 'Press it to pass this test',
    metadataLabel = 'Text',
    metadataValue = 'Sample value',
    progressLabel = 'Testing progressBar',
    progressDuration = 5000,
}

local tests = {}
local results = {}
local running = false
local openMenu

local STATUS = {
    pending = { emoji = '⬜', icon = 'square', color = 'gray', text = 'Not tested', tag = '[ -- ]', notify = 'inform' },
    running = { emoji = '⏳', icon = 'spinner', color = 'blue', text = 'Running...', tag = '[ .. ]', notify = 'inform' },
    pass = { emoji = '✅', icon = 'circle-check', color = 'green', text = 'PASS', tag = '[PASS]', notify = 'success' },
    fail = { emoji = '❌', icon = 'circle-xmark', color = 'red', text = 'FAIL', tag = '[FAIL]', notify = 'error' },
    skip = { emoji = '➡', icon = 'forward', color = 'orange', text = 'SKIP', tag = '[SKIP]', notify = 'inform' },
}

local function log(msg)
    lib.print.info(msg)
end

local function notifyMenu(description, kind, duration)
    lib.notify({ title = 'ox_lib test', description = description, type = kind or 'inform', duration = duration })
end

local function busyNotify()
    notifyMenu('Another test is already running, wait for it to finish', 'warning')
end

local function waitUntil(fn, timeout)
    local deadline = GetGameTimer() + (timeout or 5000)

    while not fn() do
        if GetGameTimer() > deadline then
            return false
        end

        Wait(0)
    end

    return true
end

local function newWaiter()
    local state = { done = false, value = nil }

    local function complete(value)
        if state.done then return end
        state.value, state.done = value, true
    end

    function state:wait(timeout)
        timeout = timeout or 60000

        if not waitUntil(function() return self.done end, timeout) then
            error(('Timed out (%d ms) with no player input'):format(timeout), 0)
        end

        return self.value
    end

    return state, complete
end

local function countKeys(tbl)
    local n = 0

    for _ in pairs(tbl) do
        n = n + 1
    end

    return n
end

local function skip(message)
    return { skip = true, message = message }
end

local function test(name, description, run)
    tests[#tests + 1] = { name = name, description = description, run = run }
end

test('notify', 'All 4 notification types (success / error / warning / inform)', function()
    for _, kind in ipairs({ 'success', 'error', 'warning', 'inform' }) do
        lib.notify({
            title = settings.notifyTitle,
            description = ('%s - type = %s'):format(settings.notifyDescription, kind),
            type = kind,
            duration = 3500,
        })

        Wait(500)
    end

    return 'Showed all 4 notification types'
end)

test('textui', 'showTextUI / isTextUIOpen / hideTextUI', function()
    lib.showTextUI(settings.textuiText, {
        position = 'right-center',
        icon = 'hand',
    })

    Wait(400)

    local isOpen, text = lib.isTextUIOpen()

    if not isOpen then
        error('isTextUIOpen() returned false right after showTextUI', 0)
    end

    Wait(4000)
    lib.hideTextUI()
    Wait(400)

    if lib.isTextUIOpen() then
        error('TextUI is still open after hideTextUI()', 0)
    end

    return ('Show/hide works (text read back: %s)'):format(tostring(text))
end)

test('alertDialog', 'Confirmation dialog with confirm / cancel buttons', function()
    local answer = lib.alertDialog({
        header = settings.dialogHeader,
        content = ('%s\nMarkdown is supported too'):format(settings.dialogContent),
        centered = true,
        cancel = true,
        size = 'md',
        labels = { confirm = 'Confirm', cancel = 'Cancel' },
    })

    return ('API works, player answered: %s'):format(tostring(answer))
end)

test('inputDialog', 'Every field type (input/number/checkbox/select/slider/color/date/time/textarea)', function()
    local data = lib.inputDialog('Input Dialog test', {
        { type = 'input', label = 'Text', description = 'Must be 2-32 characters', required = true, min = 2, max = 32, icon = 'font' },
        { type = 'number', label = 'Number', default = 5, min = 0, max = 100, icon = 'hashtag' },
        { type = 'checkbox', label = 'Checkbox', checked = true },
        { type = 'select', label = 'Select one', options = { { value = 'a', label = 'Option A' }, { value = 'b', label = 'Option B' } }, default = 'a', searchable = true },
        { type = 'multi-select', label = 'Select multiple (max 2)', options = { { value = '1', label = 'One' }, { value = '2', label = 'Two' }, { value = '3', label = 'Three' } }, maxSelectedValues = 2 },
        { type = 'slider', label = 'Slider', default = 50, min = 0, max = 100, step = 5 },
        { type = 'color', label = 'Color', default = '#48BB78' },
        { type = 'date', label = 'Date', default = true, format = 'DD/MM/YYYY' },
        { type = 'time', label = 'Time', format = '24' },
        { type = 'textarea', label = 'Long text', autosize = true, maxLength = 200, icon = 'align-left' },
    }, { allowCancel = true, size = 'md' })

    if not data then
        return 'Player cancelled (returns nil as expected)'
    end

    log(('inputDialog result: %s'):format(json.encode(data, { indent = true })))

    return ('Got %d fields back - full values printed to the F8 console'):format(#data)
end)

test('progressBar', 'Progress bar (cancellable with ESC)', function()
    local success = lib.progressBar({
        duration = settings.progressDuration,
        label = settings.progressLabel,
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true, car = true },
    })

    if success then
        return ('Ran the full %d ms'):format(settings.progressDuration)
    end

    return 'Cancelled (returns false as expected)'
end)

test('progressCircle', 'Progress circle', function()
    local success = lib.progressCircle({
        duration = 3000,
        label = settings.progressLabel,
        canCancel = true,
        disable = { move = true, combat = true },
    })

    if success then
        return 'Ran the full 3 seconds'
    end

    return 'Cancelled (returns false as expected)'
end)

test('skillCheck', 'skillCheck minigame (press the prompts)', function()
    local success = lib.skillCheck({ 'easy', 'medium', 'hard' }, { 'w', 'a', 's', 'd' })

    return ('API works, result: %s'):format(success and 'all steps cleared' or 'missed a step (not a bug)')
end)

test('context menu', 'registerContext / showContext / hideContext + sub-menu', function()
    local waiter, complete = newWaiter()

    lib.registerContext({
        id = 'oxtest_context_sub',
        title = 'Sub menu',
        menu = 'oxtest_context',
        options = {
            { title = 'Button inside the sub menu', description = 'Use the back arrow to return to the main menu', icon = 'turn-left' },
        },
    })

    lib.registerContext({
        id = 'oxtest_context',
        title = settings.contextTitle,
        position = 'top-right',
        options = {
            {
                title = settings.contextButton,
                description = settings.contextButtonDescription,
                icon = 'check',
                onSelect = function() complete(('pressed "%s"'):format(settings.contextButton)) end,
            },
            { title = 'Disabled button', description = 'This one should not be clickable', icon = 'ban', disabled = true },
            {
                title = 'Button with metadata',
                description = 'Hover it and read the panel on the right',
                icon = 'circle-info',
                metadata = {
                    { label = settings.metadataLabel, value = settings.metadataValue },
                    { label = 'Progress', value = 60, progress = 60, colorScheme = 'teal' },
                },
            },
            { title = 'Go to sub menu', description = 'Tests the back arrow', menu = 'oxtest_context_sub', icon = 'bars' },
            { title = 'Button with a progress bar', progress = 45, colorScheme = 'blue', icon = 'spinner' },
        },
        onExit = function() log('context: onExit was called') end,
    })

    lib.showContext('oxtest_context')

    local value = waiter:wait(60000)
    lib.hideContext()

    return ('onSelect works: %s'):format(tostring(value))
end)

test('menu (keyboard)', 'registerMenu / showMenu - checkbox, scroll, onSelected', function()
    local waiter, complete = newWaiter()

    lib.registerMenu({
        id = 'oxtest_menu',
        title = 'Menu test',
        position = 'top-left',
        options = {
            { label = 'First button', icon = 'check', description = 'Press E / Enter to pass this test' },
            { label = 'checkbox', checked = true },
            { label = 'scroll', values = { 'Option 1', 'Option 2', 'Option 3' }, icon = 'arrows-up-down-left-right' },
        },
        onCheck = function(selected, checked)
            log(('menu onCheck: index=%s checked=%s'):format(selected, tostring(checked)))
        end,
        onSideScroll = function(selected, scrollIndex)
            log(('menu onSideScroll: index=%s value=%s'):format(selected, scrollIndex))
        end,
    }, function(selected, scrollIndex)
        complete(('index %s, scroll %s'):format(selected, scrollIndex))
    end)

    lib.showMenu('oxtest_menu')

    local value = waiter:wait(60000)
    lib.hideMenu()

    return ('callback works: %s'):format(tostring(value))
end)

test('radial menu', 'addRadialItem / registerRadial / removeRadialItem via the radial menu', function()
    local waiter, complete = newWaiter()
    local pickId, subId = 'oxtest_radial_pick', 'oxtest_radial_open_sub'

    if not lib.addRadialItem or not lib.removeRadialItem or not lib.registerRadial then
        error('This ox_lib version has no radial menu API (lib.addRadialItem / lib.registerRadial)', 0)
    end

    local function onSelect(menu, index)
        complete(('menu=%s index=%s'):format(tostring(menu), tostring(index)))
    end

    lib.registerRadial({
        id = 'oxtest_radial_sub',
        items = {
            { label = 'Sub item', icon = 'turn-left', onSelect = onSelect },
        },
    })

    lib.addRadialItem({
        { id = pickId, label = 'Test', icon = 'check', onSelect = onSelect },
        { id = subId, label = 'Sub', icon = 'bars', menu = 'oxtest_radial_sub' },
    })

    lib.showTextUI('Open the radial menu and pick an item', { position = 'right-center', icon = 'circle-dot' })

    local selected = waitUntil(function() return waiter.done end, 60000)

    lib.hideTextUI()
    lib.removeRadialItem(pickId)
    lib.removeRadialItem(subId)

    if not selected then
        error('No item was selected (press the ox_lib radial key, default Z, and make sure the radial is not disabled by another resource)', 0)
    end

    return ('onSelect works: %s'):format(tostring(waiter.value))
end)

test('points', 'lib.points.new + onEnter + remove', function()
    local entered = false

    local point = lib.points.new({
        coords = GetEntityCoords(cache.ped),
        distance = 50.0,
        onEnter = function() entered = true end,
        onExit = function() end,
    })

    local ok = waitUntil(function() return entered end, 4000)

    if point and point.remove then
        point:remove()
    end

    if not ok then
        error('onEnter was not called within 4 seconds', 0)
    end

    return 'onEnter fired and remove() succeeded'
end)

test('zones', 'lib.zones.box + onEnter + remove', function()
    local entered = false

    local zone = lib.zones.box({
        coords = GetEntityCoords(cache.ped),
        size = vec3(20.0, 20.0, 20.0),
        rotation = 0.0,
        debug = true,
        onEnter = function() entered = true end,
        onExit = function() end,
    })

    local ok = waitUntil(function() return entered end, 4000)

    if zone and zone.remove then
        zone:remove()
    end

    if not ok then
        error('onEnter was not called within 4 seconds', 0)
    end

    return 'onEnter fired, zone removed'
end)

test('streaming', 'requestModel / requestAnimDict', function()
    local model = lib.requestModel('adder', 15000)

    if not model or not HasModelLoaded(model) then
        error('requestModel("adder") failed', 0)
    end

    SetModelAsNoLongerNeeded(model)

    local dict = lib.requestAnimDict('amb@world_human_stand_guard@male@base', 15000)

    if not dict or not HasAnimDictLoaded(dict) then
        error('requestAnimDict failed', 0)
    end

    RemoveAnimDict(dict)

    return 'Model and anim dict loaded successfully'
end)

test('callback', 'lib.callback.await round trip client <-> server', function()
    local reply = lib.callback.await('oxtest:ping', false, 'hello from client')

    if not reply then
        error('No reply from the server (callback rejected or server script not running)', 0)
    end

    return ('server replied: %s'):format(tostring(reply))
end)

test('server (ox_lib)', 'server-side ox_lib: callback, print, resource state/version', function()
    local info = lib.callback.await('oxtest:serverInfo', false)

    if type(info) ~= 'table' then
        error('No reply from the server (server script not running?)', 0)
    end

    if info.state ~= 'started' then
        error(('ox_lib state on the server is "%s", expected "started"'):format(tostring(info.state)), 0)
    end

    return ('server sees ox_lib %s (v%s)'):format(info.state, tostring(info.version))
end)

test('timer', 'lib.timer fires a callback after a delay', function()
    local fired = false

    lib.timer(500, function() fired = true end)

    if not waitUntil(function() return fired end, 4000) then
        error('lib.timer did not fire its callback within 4 seconds', 0)
    end

    return 'callback fired after ~500ms'
end)

test('math / table', 'lib.math.round and lib.table.contains', function()
    local rounded = lib.math.round(2.5678, 2)

    if rounded ~= 2.57 then
        error(('lib.math.round returned %s (expected 2.57)'):format(tostring(rounded)), 0)
    end

    if not lib.table.contains({ 'a', 'b' }, 'b') then
        error('lib.table.contains did not find an existing value', 0)
    end

    return 'Computed values are correct'
end)

test('vehicleProperties', 'lib.getVehicleProperties on the vehicle you are in', function()
    local vehicle = cache.vehicle or GetVehiclePedIsIn(cache.ped, false)

    if not vehicle or vehicle == 0 then
        return skip('Not in a vehicle - sit in one and run this test again')
    end

    local props = lib.getVehicleProperties(vehicle)

    if type(props) ~= 'table' then
        error('getVehicleProperties did not return a table', 0)
    end

    return ('Got %d property fields (model = %s)'):format(countKeys(props), tostring(props.model))
end)

local CATEGORIES = {
    { id = 'notify_textui', title = 'Notifications & Text UI', icon = 'comment-dots', color = '#63B3ED', tests = { 'notify', 'textui' } },
    { id = 'dialogs', title = 'Dialogs & Input', icon = 'keyboard', color = '#B794F4', tests = { 'alertDialog', 'inputDialog', 'skillCheck' } },
    { id = 'progress', title = 'Progress bars', icon = 'hourglass-half', color = '#F6AD55', tests = { 'progressBar', 'progressCircle' } },
    { id = 'menus', title = 'Menus', icon = 'bars-staggered', color = '#68D391', tests = { 'context menu', 'menu (keyboard)', 'radial menu' } },
    { id = 'world', title = 'World & Utility', icon = 'globe', color = '#4FD1C5', tests = { 'points', 'zones', 'streaming', 'callback', 'server (ox_lib)', 'timer', 'math / table', 'vehicleProperties' } },
}

local testByName = {}
local testNames = {}

for _, entry in ipairs(tests) do
    testByName[entry.name] = entry
    testNames[#testNames + 1] = entry.name
end

local categoryOf = {}

for _, cat in ipairs(CATEGORIES) do
    cat.entries = {}

    for _, name in ipairs(cat.tests) do
        local entry = testByName[name]

        if entry then
            cat.entries[#cat.entries + 1] = entry
            categoryOf[name] = cat.id
        end
    end
end

local function statusOf(name)
    return results[name] and results[name].status or 'pending'
end

local function countStatuses(names)
    local passed, failed, skipped, tested = 0, 0, 0, 0

    for _, name in ipairs(names) do
        local status = statusOf(name)

        if status == 'pass' then
            passed = passed + 1
            tested = tested + 1
        elseif status == 'fail' then
            failed = failed + 1
            tested = tested + 1
        elseif status == 'skip' then
            skipped = skipped + 1
            tested = tested + 1
        end
    end

    return passed, failed, skipped, tested
end

local function statusLine(name)
    local result = results[name]
    local info = STATUS[statusOf(name)]

    if not result or not result.message then
        return ('%s %s'):format(info.emoji, info.text)
    end

    return ('%s %s - %s'):format(info.emoji, info.text, result.message)
end

local function report(name)
    local result = results[name]
    local info = STATUS[result.status]

    lib.notify({
        title = ('%s %s'):format(info.emoji, name),
        description = ('%s - %s'):format(info.text, result.message or ''),
        type = info.notify,
        duration = result.status == 'fail' and 9000 or 6000,
    })
end

local function execute(entry)
    log(('[test] >>> %s'):format(entry.name))

    local ok, result = pcall(entry.run)

    if not ok then
        return 'fail', tostring(result)
    end

    if type(result) == 'table' and result.skip then
        return 'skip', tostring(result.message)
    end

    return 'pass', tostring(result or 'Works as expected')
end

local function runEntry(entry)
    results[entry.name] = { status = 'running' }

    local status, message = execute(entry)

    results[entry.name] = { status = status, message = message }

    log(('[test] %s %s: %s'):format(STATUS[status].tag, entry.name, message))
    report(entry.name)
end

local function canRun()
    if running then
        busyNotify()
        return false
    end

    return true
end

local function runTest(entry)
    if not entry or not canRun() then return end

    running = true

    CreateThread(function()
        runEntry(entry)
        running = false

        Wait(300)
        openMenu(categoryOf[entry.name])
    end)
end

local function runEntries(entries, finishedMessage, catId)
    if not canRun() then return end

    CreateThread(function()
        running = true

        for _, entry in ipairs(entries) do
            runEntry(entry)
            Wait(600)
        end

        running = false

        notifyMenu(finishedMessage, 'inform', 8000)

        Wait(300)
        openMenu(catId)
    end)
end

local function resetResults()
    results = {}

    notifyMenu('Results cleared')
end

local function editOptions()
    local data = lib.inputDialog('Test options', {
        { type = 'input', label = 'Notification title', default = settings.notifyTitle, required = true, icon = 'bell', max = 64 },
        { type = 'input', label = 'Notification description', default = settings.notifyDescription, required = true, icon = 'comment', max = 96 },
        { type = 'input', label = 'TextUI text', default = settings.textuiText, required = true, icon = 'hand', max = 64 },
        { type = 'input', label = 'Alert dialog header', default = settings.dialogHeader, required = true, icon = 'window-maximize', max = 64 },
        { type = 'textarea', label = 'Alert dialog content', default = settings.dialogContent, required = true, maxLength = 200, icon = 'align-left' },
        { type = 'input', label = 'Context menu title', default = settings.contextTitle, required = true, icon = 'bars', max = 64 },
        { type = 'input', label = 'Context first button', default = settings.contextButton, required = true, icon = 'check', max = 64 },
        { type = 'input', label = 'Context button description', default = settings.contextButtonDescription, required = true, icon = 'circle-info', max = 96 },
        { type = 'input', label = 'Metadata label', default = settings.metadataLabel, required = true, icon = 'tag', max = 32 },
        { type = 'input', label = 'Metadata value', default = settings.metadataValue, required = true, icon = 'pen', max = 64 },
        { type = 'input', label = 'Progress bar label', default = settings.progressLabel, required = true, icon = 'hourglass-half', max = 64 },
        { type = 'number', label = 'Progress bar duration (ms)', default = settings.progressDuration, min = 1000, max = 20000, step = 500, icon = 'stopwatch' },
    }, { allowCancel = true, size = 'md' })

    if not data then
        notifyMenu('Options unchanged')
        return
    end

    settings.notifyTitle = data[1]
    settings.notifyDescription = data[2]
    settings.textuiText = data[3]
    settings.dialogHeader = data[4]
    settings.dialogContent = data[5]
    settings.contextTitle = data[6]
    settings.contextButton = data[7]
    settings.contextButtonDescription = data[8]
    settings.metadataLabel = data[9]
    settings.metadataValue = data[10]
    settings.progressLabel = data[11]
    settings.progressDuration = math.floor(data[12])

    log(('options saved: notify="%s" contextButton="%s" progress=%dms'):format(settings.notifyTitle, settings.contextButton, settings.progressDuration))

    notifyMenu('Options saved', 'success')

    Wait(200)
    openMenu()
end

local function categorySummary(cat)
    local passed, failed, skipped, tested = countStatuses(cat.tests)
    local parts = { ('%d/%d tested'):format(tested, #cat.tests) }

    if passed > 0 then parts[#parts + 1] = ('%d pass'):format(passed) end
    if failed > 0 then parts[#parts + 1] = ('%d fail'):format(failed) end
    if skipped > 0 then parts[#parts + 1] = ('%d skip'):format(skipped) end

    return table.concat(parts, ' · ')
end

local function summaryOption(names, total)
    local passed, failed, skipped, tested = countStatuses(names)

    return {
        title = ('Summary: %d pass / %d fail / %d skip'):format(passed, failed, skipped),
        description = ('%d of %d tests have a result%s'):format(tested, total, tested == 0 and ' - run something to fill this in' or ''),
        icon = failed > 0 and 'triangle-exclamation' or (tested == total and 'circle-check') or 'chart-simple',
        iconColor = failed > 0 and '#F56565' or (tested == total and '#48BB78') or '#A0AEC0',
        readOnly = true,
    }
end

openMenu = function(catId)
    local options = {
        summaryOption(testNames, #tests),
        {
            title = '▶ Run all tests',
            description = 'Runs every test in order (dialogs and minigames will need input)',
            icon = 'play',
            iconColor = '#48BB78',
            onSelect = function() runEntries(tests, 'All tests finished - summary below') end,
        },
        {
            title = '✏ Test options',
            description = 'Edit the text and duration the tests use (notification, dialog, context menu, progress bar)',
            icon = 'sliders',
            iconColor = '#B794F4',
            onSelect = editOptions,
        },
        {
            title = '🧹 Clear results',
            description = 'Resets every status back to "Not tested"',
            icon = 'broom',
            onSelect = resetResults,
        },
    }

    for _, cat in ipairs(CATEGORIES) do
        local _, failedInCat = countStatuses(cat.tests)

        options[#options + 1] = {
            title = ('%s (%d)'):format(cat.title, #cat.tests),
            description = categorySummary(cat),
            icon = cat.icon,
            iconColor = failedInCat > 0 and '#F56565' or cat.color,
            menu = ('oxtest_cat_%s'):format(cat.id),
        }
    end

    lib.registerContext({
        id = 'oxtest_main',
        title = 'ox_lib - Function tests',
        options = options,
    })

    for _, cat in ipairs(CATEGORIES) do
        local catOptions = {
            summaryOption(cat.tests, #cat.tests),
            {
                title = '▶ Run all in this category',
                description = ('Runs all %d tests in %s in order'):format(#cat.tests, cat.title),
                icon = 'play',
                iconColor = '#48BB78',
                onSelect = function() runEntries(cat.entries, ('%s finished - summary below'):format(cat.title), cat.id) end,
            },
        }

        for _, entry in ipairs(cat.entries) do
            local info = STATUS[statusOf(entry.name)]

            catOptions[#catOptions + 1] = {
                title = ('%s %s'):format(info.emoji, entry.name),
                description = ('%s\n%s'):format(entry.description, statusLine(entry.name)),
                icon = info.icon,
                iconColor = info.color,
                onSelect = function() runTest(entry) end,
            }
        end

        lib.registerContext({
            id = ('oxtest_cat_%s'):format(cat.id),
            title = cat.title,
            menu = 'oxtest_main',
            options = catOptions,
        })
    end

    local target = catId and ('oxtest_cat_%s'):format(catId) or 'oxtest_main'
    local ok, err = pcall(lib.showContext, target)

    if not ok then
        log(('showContext failed: %s'):format(tostring(err)))
        notifyMenu('Could not open the menu, check the F8 console', 'error')
    end
end

RegisterNetEvent('ox_lib_uitest:openMenu', function()
    log('openMenu event received')
    openMenu()
end)

lib.addKeybind({
    name = 'oxtest_menu',
    description = 'Open the ox_lib test menu',
    defaultKey = 'F7',
    onPressed = function()
        openMenu()
    end,
})

CreateThread(function()
    Wait(1500)

    local state = GetResourceState('ox_lib')
    local version = GetResourceMetadata('ox_lib', 'version', 0) or 'unknown version'

    log(('Loaded - ox_lib state=%s version=%s - %d categories, %d tests'):format(state, tostring(version), #CATEGORIES, #tests))
    log('Type /oxtest or press F7 to open the test menu')

    lib.notify({
        title = 'ox_lib test ready',
        description = ('ox_lib: %s (v%s)\nType /oxtest or press F7'):format(state, tostring(version)),
        type = 'inform',
        duration = 10000,
    })
end)
