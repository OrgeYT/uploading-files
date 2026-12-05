local fallen = false

function onUpdate(elapsed)
    if not fallen and getSongPosition() >= 221210 then -- 3:41.21 in milliseconds
        fallen = true
        
        -- stop BF animation
        characterPlayAnim('boyfriend', 'idle', true)

        -- fall movement
        doTweenY('bfFallY', 'boyfriend', getProperty('boyfriend.y') + 180, 0.8, 'quadIn')
        doTweenAngle('bfFallAngle', 'boyfriend', 90, 0.8, 'quadIn')

        -- optional: make him look like he lost control
        setProperty('boyfriend.specialAnim', true)
    end
end

function onTweenCompleted(tag)
    if tag == 'bfFallY' then
        -- keep him on the floor
        setProperty('boyfriend.y', getProperty('boyfriend.y'))
    end
end