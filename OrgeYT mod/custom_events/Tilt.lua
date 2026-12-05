function onEvent(name, value1, value2)
    if name == 'Tilt' then
        local angle = tonumber(value1) or 0
        local speed = tonumber(value2) or 0.1

        cancelTween('camGameTilt')
        cancelTween('camHUDTilt')

        doTweenAngle('camGameTilt', 'camGame', angle, speed, 'sineOut')
        doTweenAngle('camHUDTilt', 'camHUD', angle, speed, 'sineOut')
    end
end
