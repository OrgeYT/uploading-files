local missesLeft = 10
local isMemoryMode = false

function onCreatePost()
    -- Create the "Misses until game over" text
    makeLuaText('missCounter', 'Misses until game over: ' .. missesLeft, 400, 0, 0)
    setObjectCamera('missCounter', 'hud')
    setTextColor('missCounter', '00FFFF') -- Cyan
    setTextSize('missCounter', 32)
    screenCenter('missCounter', 'xy')
    setProperty('missCounter.alpha', 0)
    addLuaText('missCounter')
end

function onSongStart()
    isMemoryMode = true
    
    -- 1. Move strums to center (Animation time: 2 seconds)
    for i = 0, 3 do
        -- Move Opponent Notes
        noteTweenX('oppMove'..i, i, 410 + (i * 112), 2, 'expoInOut')
        noteTweenAlpha('oppFade'..i, i, 0.5, 2, 'expoInOut')
        
        -- Move Player Notes
        noteTweenX('playMove'..i, i + 4, 410 + (i * 112), 2, 'expoInOut')
        noteTweenAlpha('playFade'..i, i + 4, 0, 2, 'expoInOut')
    end

    -- 2. Fade out Health Bar and UI
    doTweenAlpha('hpBarFade', 'healthBar', 0, 2, 'linear')
    doTweenAlpha('hpIconP1Fade', 'iconP1', 0, 2, 'linear')
    doTweenAlpha('hpIconP2Fade', 'iconP2', 0, 2, 'linear')
    doTweenAlpha('scoreFade', 'scoreTxt', 0, 2, 'linear')

    -- 3. Show the new Counter
    doTweenAlpha('counterFadeIn', 'missCounter', 1, 2, 'linear')
end

function noteMiss(id, direction, noteType, isSustainNote)
    if isMemoryMode then
        missesLeft = missesLeft - 1
        setTextString('missCounter', 'Misses until game over: ' .. missesLeft)
        
        -- Flash the text red briefly when missing
        setTextColor('missCounter', 'FF0000')
        runTimer('resetColor', 0.2)
        
        if missesLeft <= 0 then
            setProperty('health', -1) -- Trigger Game Over
        end
    end
end

function onTimerCompleted(tag)
    if tag == 'resetColor' then
        setTextColor('missCounter', '00FFFF')
    end
end