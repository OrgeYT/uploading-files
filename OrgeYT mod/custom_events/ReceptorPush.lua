-- Put this in: mods/custom_events/ReceptorPush.lua

local pushedOut = false
local defaultX = {}

function onCreatePost()
    -- Save default receptor positions
    for i = 0, 7 do
        defaultX[i] = getPropertyFromGroup('strumLineNotes', i, 'x')
    end
end

function onEvent(name, value1, value2)
    if name == 'ReceptorPush' then

        -- Toggle mode each time the event is used
        pushedOut = not pushedOut

        for i = 0, 7 do
            local baseX = defaultX[i]
            local newX = baseX

            -- Notes 0-3 = opponent
            -- Notes 4-7 = player

            if pushedOut then
                -- PUSH OUTWARD
                if i <= 3 then
                    newX = baseX - 80
                else
                    newX = baseX + 80
                end
            else
                -- PUSH INWARD
                if i <= 3 then
                    newX = baseX + 80
                else
                    newX = baseX - 80
                end
            end

            -- Push quickly
            noteTweenX('pushTween'..i, i, newX, 0.12, 'quadOut')

            -- Slide back to normal
            runTimer('return'..i, 0.12)
        end
    end
end

function onTimerCompleted(tag)
    for i = 0, 7 do
        if tag == 'return'..i then
            noteTweenX('returnTween'..i, i, defaultX[i], 0.45, 'cubeOut')
        end
    end
end