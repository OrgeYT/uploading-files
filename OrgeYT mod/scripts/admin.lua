local flyMode = false
local flySpeed = 600
local sprintMultiplier = 2
local hasShownControls = false
local botplayStart = false
local hudTweenTime = 0.5  -- Fade duration

function onCreatePost()
    botplayStart = getPropertyFromClass('PlayState', 'isBotPlay')
end

function onUpdatePost(elapsed)
    if getPropertyFromClass('flixel.FlxG', 'keys.justPressed.TWO') then
        flyMode = not flyMode
        debugPrint('Fly mode is now ' .. (flyMode and 'ON' or 'OFF'))

        if flyMode then
            playSound('confirmMenu', 0.7)
            setProperty('boyfriend.forceLuaPos', true)
            setProperty('boyfriend.stunned', true)
            setProperty('boyfriend.skipDance', true)
            if not botplayStart then
                setPropertyFromClass('PlayState', 'isBotPlay', true)
            end

            -- Cancel any ongoing uiAlpha tween
            cancelTween('uiAlpha')

            -- Use the built-in ui fade system (tag 'uiAlpha' on camHUD)
            doTweenAlpha('uiAlpha', 'camHUD', 0, hudTweenTime, 'quadInOut')

            if not hasShownControls then
                runTimer('showControls', 0.01, 1)
                hasShownControls = true
            end
        else
            playSound('cancelMenu', 0.7)
            setProperty('boyfriend.forceLuaPos', false)
            setProperty('boyfriend.stunned', false)
            setProperty('boyfriend.skipDance', false)
            if not botplayStart then
                setPropertyFromClass('PlayState', 'isBotPlay', false)
            end

            -- Cancel any ongoing uiAlpha tween
            cancelTween('uiAlpha')

            -- Fade back in using the same system
            doTweenAlpha('uiAlpha', 'camHUD', 1, hudTweenTime, 'quadInOut')
        end
    end

    if not flyMode then return end

    local x = getProperty('boyfriend.x')
    local y = getProperty('boyfriend.y')
    local currentSpeed = flySpeed

    if getPropertyFromClass('flixel.FlxG', 'keys.pressed.SHIFT') then
        currentSpeed = currentSpeed * sprintMultiplier
    end

    if getPropertyFromClass('flixel.FlxG', 'keys.pressed.A') then
        x = x - currentSpeed * elapsed
        setProperty('boyfriend.flipX', false)
    end
    if getPropertyFromClass('flixel.FlxG', 'keys.pressed.D') then
        x = x + currentSpeed * elapsed
        setProperty('boyfriend.flipX', true)
    end
    if getPropertyFromClass('flixel.FlxG', 'keys.pressed.W') then
        y = y - currentSpeed * elapsed
    end
    if getPropertyFromClass('flixel.FlxG', 'keys.pressed.S') then
        y = y + currentSpeed * elapsed
    end

    setProperty('boyfriend.x', x)
    setProperty('boyfriend.y', y)
    setProperty('camFollow.x', x + 140)
    setProperty('camFollow.y', y + 100)
    setProperty('health', 2)
end

function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'showControls' then
        debugPrint('Controls:')
        debugPrint('WASD to move')
        debugPrint('Hold shift to sprint')
        debugPrint('Press 2 again to unfly')
    end
end