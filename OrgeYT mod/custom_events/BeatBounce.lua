local hudBounceEnabled = false
local defaultHUDY = 0
local defaultHUDAngle = 0

function onCreatePost()
    defaultHUDY = getProperty('camHUD.y')
    defaultHUDAngle = getProperty('camHUD.angle')
end

function onEvent(name, value1, value2)
    if name == 'BeatBounce' then
        hudBounceEnabled = not hudBounceEnabled

        -- Reset HUD when disabled
        if not hudBounceEnabled then
            doTweenY('hudResetY', 'camHUD', defaultHUDY, 0.3, 'cubeOut')
            doTweenAngle('hudResetAngle', 'camHUD', defaultHUDAngle, 0.3, 'cubeOut')
        end
    end
end

function onBeatHit()
    if hudBounceEnabled then

        -- Bigger bounce
        setProperty('camHUD.y', defaultHUDY - 35)

        -- Tilt side to side
        if curBeat % 2 == 0 then
            setProperty('camHUD.angle', -4)
        else
            setProperty('camHUD.angle', 4)
        end

        -- Smooth return
        doTweenY('hudBounceBackY', 'camHUD', defaultHUDY, 0.22, 'bounceOut')
        doTweenAngle('hudBounceBackAngle', 'camHUD', defaultHUDAngle, 0.22, 'cubeOut')
    end
end