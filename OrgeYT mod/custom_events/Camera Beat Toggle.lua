-- Camera Beat Toggle (Psych Engine)
-- Value 1: include rotation? (true / false)

local camBeatEnabled = false
local rotateEnabled = false
local rotDir = 1 -- 1 = right, -1 = left

function onEvent(name, v1, v2)
    if name == 'Camera Beat Toggle' then
        camBeatEnabled = not camBeatEnabled

        -- read value1 only when enabling
        if camBeatEnabled then
            rotateEnabled = (string.lower(v1) == 'true')
        end

        debugPrint(
            'Camera Beat: ' .. tostring(camBeatEnabled) ..
            ' | Rotation: ' .. tostring(rotateEnabled)
        )

        -- reset rotation when turned off
        if not camBeatEnabled then
            doTweenAngle('resetGameRot', 'camGame', 0, 0.15, 'quadOut')
            doTweenAngle('resetHudRot', 'camHUD', 0, 0.03, 'quadOut')
        end
    end
end

function onBeatHit()
    if camBeatEnabled then
        -- zoom
        setProperty('camGame.zoom', getProperty('camGame.zoom') + 0.03)
        setProperty('camHUD.zoom', getProperty('camHUD.zoom') + 0)

        -- rotation
        if rotateEnabled then
            local angle = 3 * rotDir

            setProperty('camGame.angle', angle)
            setProperty('camHUD.angle', angle)

            rotDir = -rotDir -- flip direction each beat
        end
    end
end
