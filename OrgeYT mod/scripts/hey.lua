function onUpdate(elapsed)
    if getPropertyFromClass('flixel.FlxG', 'keys.justPressed.SPACE') then
        characterPlayAnim('boyfriend', 'hey', true)
    end

    if getPropertyFromClass('flixel.FlxG', 'keys.justPressed.space') then
        characterPlayAnim('boyfriend', 'hey', true)
    end
end