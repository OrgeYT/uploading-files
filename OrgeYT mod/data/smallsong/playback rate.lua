function onCreate()
    -- This makes the entire song play at 0.25x speed
    setProperty('playbackRate', 0.25)
end

function onUpdate(elapsed)
    -- Just to make sure the rate stays at 0.25 (optional)
    if getProperty('playbackRate') ~= 0.25 then
        setProperty('playbackRate', 0.25)
    end
end
