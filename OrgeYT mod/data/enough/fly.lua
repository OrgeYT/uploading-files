local fly = false
local time = 0

-- original position
local baseX = 0
local baseY = 0
local currentBaseY = 0

-- movement defaults
local radiusX = 180
local radiusY = 90
local speed = 2.5
local heightOffset = -200

-- singing offset
local singOffset = 60
local offsetX = 0
local offsetY = 0

-- rotation
local angle = 0

function onCreatePost()
    baseX = getProperty('dad.x')
    baseY = getProperty('dad.y')
    currentBaseY = baseY
end

function onUpdate(elapsed)
    local songPos = getSongPosition()

    -- Start flying
    if not fly and songPos >= 7200 and songPos < 144000 then
        fly = true
    end

    -- Power Boost at 1:45.60
    if songPos >= 105600 and songPos < 144000 then
        speed = 5.0 -- Doubled speed
        radiusX = 250 -- Wider movement
        radiusY = 130
        angleScale = 12 -- Sharper tilting
    else
        angleScale = 6 -- Default tilt
    end

    -- Stop flying at 2:24.00
    if fly and songPos >= 144000 then
        fly = false
        -- Reset character properties so they don't get stuck mid-air or tilted
        setProperty('dad.angle', 0)
        doTweenY('dadLand', 'dad', baseY, 1, 'quadOut')
    end

    if fly then
        time = time + elapsed * speed

        -- smooth upward movement
        local targetY = baseY + heightOffset
        currentBaseY = lerp(currentBaseY, targetY, 0.05)

        -- infinity motion
        local infX = radiusX * math.sin(time)
        local infY = radiusY * math.sin(time) * math.cos(time)

        -- smooth return from singing
        offsetX = lerp(offsetX, 0, 0.12)
        offsetY = lerp(offsetY, 0, 0.12)

        -- subtle rotation sway (using angleScale for power boost)
        angle = math.sin(time) * angleScale

        -- apply position
        setProperty('dad.x', baseX + infX + offsetX)
        setProperty('dad.y', currentBaseY + infY + offsetY)

        -- apply rotation
        setProperty('dad.angle', angle)
    end
end

function opponentNoteHit(id, direction, noteType, isSustainNote)
    if fly then
        if direction == 0 then
            offsetX = -singOffset
        elseif direction == 1 then
            offsetY = singOffset
        elseif direction == 2 then
            offsetY = -singOffset
        elseif direction == 3 then
            offsetX = singOffset
        end
    end
end

function lerp(a, b, t)
    return a + (b - a) * t
end