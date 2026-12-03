
-- inf_lib/imports/skillCheck.lua
-- Lightweight keyboard skill check compatible with JG Mechanic.
-- Returns true when all stages are completed, false otherwise.

if IsDuplicityVersion() then
    return function()
        error('lib.skillCheck is client only', 2)
    end
end

local keyControls = {
    w = { control = 32, label = 'W' },
    a = { control = 34, label = 'A' },
    s = { control = 33, label = 'S' },
    d = { control = 35, label = 'D' },
    up = { control = 172, label = 'UP' },
    down = { control = 173, label = 'DOWN' },
    left = { control = 174, label = 'LEFT' },
    right = { control = 175, label = 'RIGHT' },
    space = { control = 22, label = 'SPACE' },
    e = { control = 38, label = 'E' },
    q = { control = 44, label = 'Q' },
}

local difficultyTimes = {
    easy = 5000,
    medium = 3500,
    hard = 2200,
    insane = 1300,
}

local function DrawText(text)
    SetTextFont(4)
    SetTextScale(0.45, 0.45)
    SetTextColour(255, 255, 255, 255)
    SetTextCentre(true)
    SetTextOutline()

    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.5, 0.82)
end

local function GetInput(input)
    if type(input) ~= 'string' then return nil end
    return keyControls[string.lower(input)]
end

return function(difficulty, inputs)
    if type(difficulty) ~= 'table' or #difficulty == 0 then
        return true
    end

    inputs = inputs or { 'w', 'a', 's', 'd' }

    local available = {}

    for _, input in ipairs(inputs) do
        local key = GetInput(input)
        if key then
            available[#available + 1] = key
        end
    end

    if #available == 0 then
        print('[inf_lib] skillCheck: No valid input keys supplied.')
        return false
    end

    for _, stage in ipairs(difficulty) do
        local selected = available[math.random(1, #available)]

        local difficultyName = type(stage) == 'string'
            and string.lower(stage)
            or 'medium'

        local timeout = difficultyTimes[difficultyName] or difficultyTimes.medium
        local deadline = GetGameTimer() + timeout
        local completed = false

        while GetGameTimer() < deadline do
            DrawText(('Press ~y~%s~s~'):format(selected.label))

            for _, key in ipairs(available) do
                if IsControlJustPressed(0, key.control) then
                    if key == selected then
                        completed = true
                    end

                    if not completed then
                        return false
                    end

                    break
                end
            end

            if completed then break end

            Wait(0)
        end

        if not completed then
            return false
        end

        Wait(250)
    end

    return true
end
