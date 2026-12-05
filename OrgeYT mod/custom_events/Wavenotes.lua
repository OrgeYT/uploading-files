local waveEnabled = false
local waveTime = 0

-- SETTINGS
local waveSpeed = 2
local waveHeight = 25
local waveOffset = 0.35

local defaultNoteY = {}

function onCreatePost()
    -- Save default receptor positions
    for i = 0, 7 do
        defaultNoteY[i] = getPropertyFromGroup('strumLineNotes', i, 'y')
    end
end

function onEvent(name, value1, value2)
    if name == 'Wavenotes' then
        waveEnabled = not waveEnabled

        -- Reset receptors when disabling
        if not waveEnabled then
            for i = 0, 7 do
                noteTweenY(
                    'waveReset'..i,
                    i,
                    defaultNoteY[i],
                    0.3,
                    'quadOut'
                )
            end
        end
    end
end

function onUpdate(elapsed)
    if waveEnabled then
        waveTime = waveTime + elapsed * waveSpeed

        for i = 0, 7 do
            local offset = math.sin(waveTime + (i * waveOffset)) * waveHeight

            setPropertyFromGroup(
                'strumLineNotes',
                i,
                'y',
                defaultNoteY[i] + offset
            )
        end
    end
end