function onCountdownTick(counter)
    if counter == 3 then -- "Go!"
        doHeyOrFallback('boyfriend', 'hey')
        doHeyOrFallback('dad', 'hey')
        doHeyOrFallback('gf', 'cheer') -- GF's hey anim is cheer
    end
end

function doHeyOrFallback(char, anim)
    -- Try playing the main anim
    characterPlayAnim(char, anim, true)
    runTimer(char .. '_fallback', 0.01, 1)
end

function onTimerCompleted(tag)
    if tag == 'boyfriend_fallback' then
        if getProperty('boyfriend.animation.curAnim.name') == 'hey' then
            setProperty('boyfriend.specialAnim', true) -- hold hey
        else
            characterPlayAnim('boyfriend', 'singUP', true) -- fallback, no hold
        end
    elseif tag == 'dad_fallback' then
        if getProperty('dad.animation.curAnim.name') == 'hey' then
            setProperty('dad.specialAnim', true) -- hold hey
        else
            characterPlayAnim('dad', 'singUP', true) -- fallback, no hold
        end
    elseif tag == 'gf_fallback' then
        if getProperty('gf.animation.curAnim.name') == 'cheer' then
            setProperty('gf.specialAnim', true) -- hold cheer
        else
            characterPlayAnim('gf', 'singUP', true) -- fallback, no hold
        end
    end
end
