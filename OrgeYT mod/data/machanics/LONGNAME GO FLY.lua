local baseX = 0
local baseY = 0
local floatTime = 0

function onCreatePost()
    baseX = getProperty('dad.x')
    baseY = getProperty('dad.y')
end

function onUpdate(elapsed)
    floatTime = floatTime + elapsed

    -- Floating
    local floatY = math.sin(floatTime * 2) * 20

    -- Small shake
    local shakeX = (math.random() - 0.5) * 2
    local shakeY = (math.random() - 0.5) * 2

    setProperty('dad.x', baseX + shakeX)
    setProperty('dad.y', baseY + floatY + shakeY)
end

function onBeatHit()
    -- White flash
    doTweenColor('dadWhite', 'dad', 'FFFFFF', 0.05, 'linear')

    -- Fade back to normal
    runTimer('restoreColor', 0.08)
end

function onTimerCompleted(tag)
    if tag == 'restoreColor' then
        doTweenColor('dadNormal', 'dad', 'FFFFFF', 0.25, 'linear')
    end
end