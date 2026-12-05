-- =========================
-- Opponent HP Drain + Screen Shake + Orbit + Always-On Stacking Pop
-- =========================

local minHP = 0.03
local hpDrain = 0.005
local allowBelowMin = false
local shakeEnabled = false

-- Screen shake
local shakeStrength = 6
local shakeReturnSpeed = 18

-- Orbit modchart
local orbitRadius = 6
local orbitSpeed = 2

-- Pop settings
local popOffset = {}             -- current pop per arrow
local popCooldowns = {}          -- cooldown timers per arrow
local popIncrement = 5           -- less height per note hit
local popMax = 50                 -- max height
local popReturnSpeed = 14
local popCooldownTime = 0.08     -- seconds before arrow can pop again

local songTime = 0
local camX = 0
local camY = 0

-- Original strum positions
local baseStrumX = {}
local baseStrumY = {}

function onCreatePost()
    camX = getProperty('camGame.x')
    camY = getProperty('camGame.y')

    for i = 0, 7 do
        baseStrumX[i] = getPropertyFromGroup('strumLineNotes', i, 'x')
        baseStrumY[i] = getPropertyFromGroup('strumLineNotes', i, 'y')
        popOffset[i] = 0
        popCooldowns[i] = 0
    end
end

function opponentNoteHit(id, direction, noteType, isSustainNote)
    local hp = getProperty('health')

    -- HP drain
    if hp > minHP or allowBelowMin then
        setProperty('health', hp - hpDrain)
    end

    -- Screen shake (only if shake section)
    if shakeEnabled then
        local dx = getRandomInt(-shakeStrength, shakeStrength)
        local dy = getRandomInt(-shakeStrength, shakeStrength)

        setProperty('camGame.x', camX + dx)
        setProperty('camGame.y', camY + dy)
    end

    -- ALWAYS-ON pop stacking with cooldown
    if popCooldowns[direction] <= 0 then
        popOffset[direction] = math.min(popOffset[direction] + popIncrement, popMax)
        popCooldowns[direction] = popCooldownTime
    end
end

function noteMiss()
    if getProperty('health') < minHP then
        allowBelowMin = true
    end
end

function resetStrums()
    for i = 0, 7 do
        setPropertyFromGroup('strumLineNotes', i, 'x', baseStrumX[i])
        setPropertyFromGroup('strumLineNotes', i, 'y', baseStrumY[i])
        popOffset[i] = 0
        popCooldowns[i] = 0
    end
end

function onUpdate(elapsed)
    songTime = getSongPosition() / 1000

    -- Shake toggle (song-time based)
    local newState =
        (songTime >= 40.85 and songTime < 81.70) or
        (songTime >= 88.08 and songTime < 89.36) or
        (songTime >= 100.85 and songTime < 102.12) or
        (songTime >= 122.55 and songTime < 162.40)

    -- Disable → reset arrows
    if shakeEnabled and not newState then
        resetStrums()
    end

    shakeEnabled = newState

    -- Smooth camera return
    setProperty('camGame.x',
        getProperty('camGame.x') + (camX - getProperty('camGame.x')) * elapsed * shakeReturnSpeed
    )
    setProperty('camGame.y',
        getProperty('camGame.y') + (camY - getProperty('camGame.y')) * elapsed * shakeReturnSpeed
    )

    -- Update cooldowns
    for i = 0, 7 do
        if popCooldowns[i] > 0 then
            popCooldowns[i] = popCooldowns[i] - elapsed
        end
    end

    -- Smooth pop return (always active)
    for i = 0, 7 do
        popOffset[i] = popOffset[i] + (0 - popOffset[i]) * elapsed * popReturnSpeed
    end

    -- Apply modchart + pop
    for i = 0, 7 do
        local x = baseStrumX[i]
        local y = baseStrumY[i] - popOffset[i] -- always-on pop

        -- Orbit only during shake
        if shakeEnabled then
            local angle = songTime * orbitSpeed + i
            x = x + math.cos(angle) * orbitRadius
            y = y + math.sin(angle) * orbitRadius - popOffset[i]
        end

        setPropertyFromGroup('strumLineNotes', i, 'x', x)
        setPropertyFromGroup('strumLineNotes', i, 'y', y)
    end
end
