--===========================================--
--  Skippable Video -> Dialogue -> Song
--===========================================--

local videoPlayed = false
local dialoguePlayed = false

function onStartCountdown()

    -- Play video first
    if not videoPlayed then
        videoPlayed = true

        -- canSkip = true
        startVideo('mungus', true)

        return Function_Stop
    end

    -- Then play dialogue
    if not dialoguePlayed then
        dialoguePlayed = true

        startDialogue('dialogue', 'breakfast')

        return Function_Stop
    end

    -- Finally start song
    return Function_Continue
end