local strumSpacing = 112
local centerX = 0
local originalY = {}
local hpDone = false -- ensures we only trigger HP exit once

function onCreatePost()
    centerX = screenWidth / 2 - (strumSpacing * 2)

    -- Store original Y positions
    for i = 0, 7 do
        originalY[i] = getProperty('strumLineNotes.members['..i..'].y')
    end
end

function onSongStart()
    for i = 0, 7 do
        local strum = 'strumLineNotes.members['..i..']'
        local targetX = centerX + (i % 4) * strumSpacing

        -- Unique offsets
        local sideOffset = ((i % 2 == 0) and -1 or 1) * (120 + i * 8)
        local yOffset = ((i % 3) - 1) * 35
        local time = 1.4 + (i % 4) * 0.08

        -- Apply start offsets
        setProperty(strum .. '.x', getProperty(strum .. '.x') + sideOffset)
        setProperty(strum .. '.y', originalY[i] + yOffset)

        -- Smooth X glide
        doTweenX('strumX'..i, strum, targetX, time, 'sineOut')
        -- Smooth Y settle
        doTweenY('strumY'..i, strum, originalY[i], time, 'sineOut')

        -- Fade opponent strums
        if i < 4 then
            doTweenAlpha('fadeOpp'..i, strum, 0.15, time * 0.9, 'sineOut')
        end
    end

    -- Trigger HP rotation + exit after short delay
    runTimer('hpExit', 0.2, 1)
end

function onTimerCompleted(tag)
    if tag == 'hpExit' and not hpDone then
        hpDone = true

        local hpBar = 'healthBar' -- Psych Engine default
        local exitX = screenWidth + 200 -- off-screen right
        local exitY = getProperty(hpBar .. '.y') -- keep same Y

        -- Rotate 360 while moving out
        doTweenAngle('hpRotate', hpBar, 360, 1.5, 'sineInOut')
        doTweenX('hpMoveX', hpBar, exitX, 1.5, 'sineInOut')
        doTweenY('hpMoveY', hpBar, exitY, 1.5, 'sineInOut')
    end
end

function onUpdatePost()
    -- Keep opponent notes faded
    for i = 0, getProperty('notes.length') - 1 do
        if not getPropertyFromGroup('notes', i, 'mustPress') then
            setPropertyFromGroup('notes', i, 'alpha', 0.15)
        end
    end
end
