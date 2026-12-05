function onEvent(name, value1, value2)
    if name == 'Zoom' then
        local zoom = tonumber(value1)
        local duration = tonumber(value2) or 0.5 -- default 0.5 sec

        if zoom ~= nil then
            setProperty('defaultCamZoom', zoom)
            doTweenZoom('smoothZoom', 'camGame', zoom, duration, 'quadOut')
        end
    end
end