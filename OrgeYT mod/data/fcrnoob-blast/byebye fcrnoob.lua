-- GF steals opponent's spot and opponent flies away
-- Works better with Psych Engine timing

local stolen = false

function onUpdate(elapsed)

    -- 69190 ms = 1:09.19
    if getSongPosition() >= 69190 and not stolen then
        stolen = true

        -- Save dad position
        local dadX = getProperty('dad.x')
        local dadY = getProperty('dad.y')

        -- Move GF to dad's spot
        doTweenX('gfStealX', 'gf', dadX, 0.5, 'cubeOut')
        doTweenY('gfStealY', 'gf', dadY, 0.5, 'cubeOut')

        -- Launch dad away 💀
        doTweenX('dadFlyX', 'dad', dadX + 3000, 1.5, 'expoIn')
        doTweenY('dadFlyY', 'dad', dadY - 1000, 1.5, 'expoOut')
        doTweenAngle('dadSpin', 'dad', 1440, 1.5, 'linear')
        doTweenAlpha('dadFade', 'dad', 0, 1.5, 'linear')
    end
end