local dadColor = 0xFFFFFF
local bfColor = 0xFFFFFF

-- Helper function to convert the engine's RGB array to a hex color value
function RGBToHex(rgbArray)
    if rgbArray ~= nil and #rgbArray == 3 then
        local hexStr = string.format("%02X%02X%02X", rgbArray[1], rgbArray[2], rgbArray[3])
        return getColorFromHex(hexStr)
    end
    return 0xFFFFFF
end

-- Custom function to grab the latest colors and apply them
function updateCharacterColors()
    -- If the setting is disabled, stop the function immediately so colors aren't changed
    if not getModSetting('notecolor') then return end

    local dadRGB = getProperty('dad.healthColorArray')
    local bfRGB = getProperty('boyfriend.healthColorArray')

    dadColor = RGBToHex(dadRGB)
    bfColor = RGBToHex(bfRGB)

    -- Update the Receptors (Strums)
    for i = 0, 7 do
        local targetColor = (i < 4) and dadColor or bfColor
        setPropertyFromGroup('strumLineNotes', i, 'rgbShader.r', targetColor)
    end
    
    -- Update existing notes
    local notesLength = getProperty('notes.length')
    for i = 0, notesLength - 1 do
        local mustPress = getPropertyFromGroup('notes', i, 'mustPress')
        local targetColor = mustPress and bfColor or dadColor
        
        setPropertyFromGroup('notes', i, 'rgbShader.r', targetColor)
    end
end

function onCreatePost()
    updateCharacterColors()
end

function onEvent(eventName, value1, value2)
    if eventName == 'Change Character' then
        runTimer('colorUpdateTimer', 0.05)
    end
end

function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'colorUpdateTimer' then
        updateCharacterColors()
    end
end

function onSpawnNote(id, noteData, noteType, isSustainNote)
    -- If setting is off, do nothing and let the engine handle the note color
    if not getModSetting('notecolor') then return end

    local mustPress = getPropertyFromGroup('notes', id, 'mustPress')
    local targetColor = mustPress and bfColor or dadColor

    setPropertyFromGroup('notes', id, 'rgbShader.r', targetColor)
end