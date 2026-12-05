local hudVisible = true  -- Starts with HUD visible
local fadeTime = 0.5     -- Fade duration in seconds

function onUpdatePost(elapsed)
    if getPropertyFromClass('flixel.FlxG', 'keys.justPressed.TWO') then
        hudVisible = not hudVisible

        -- Cancel any previous fade to avoid conflicts
        cancelTween('uiAlpha')

        if hudVisible then
            -- Fade HUD back in
            playSound('cancelMenu', 0.7)  -- Optional sound
            doTweenAlpha('uiAlpha', 'camHUD', 1, fadeTime, 'quadInOut')
        else
            -- Fade HUD out completely
            playSound('confirmMenu', 0.7)  -- Optional sound
            doTweenAlpha('uiAlpha', 'camHUD', 0, fadeTime, 'quadInOut')
        end

        debugPrint('HUD is now ' .. (hudVisible and 'VISIBLE' or 'HIDDEN'))
    end
end