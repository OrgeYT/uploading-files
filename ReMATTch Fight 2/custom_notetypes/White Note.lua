-- White Note: white inside, cyan outline.
-- Hit it = dodge (plays sounds/dodge.ogg). Miss it = instant death.

function onCreatePost()
    -- getColorFromHex gives a proper color value (plain 0xFFFFFFFF numbers overflow in Lua and turn black)
    local white = getColorFromHex('FFFFFF')
    local cyan  = getColorFromHex('00FFFF')

    for i = 0, getProperty('unspawnNotes.length') - 1 do
        if getPropertyFromGroup('unspawnNotes', i, 'noteType') == 'White Note' then
            setPropertyFromGroup('unspawnNotes', i, 'rgbShader.r', white) -- fill
            setPropertyFromGroup('unspawnNotes', i, 'rgbShader.g', white) -- highlight
            setPropertyFromGroup('unspawnNotes', i, 'rgbShader.b', cyan)  -- outline
            setPropertyFromGroup('unspawnNotes', i, 'noteSplashData.disabled', true)
        end
    end
    precacheSound('dodge')
end

function goodNoteHit(id, direction, noteType, isSustainNote)
    if noteType == 'White Note' and not isSustainNote then
        if checkFileExists('sounds/dodge.ogg') then
            playSound('dodge', 1)
        end
    end
end

function noteMiss(id, direction, noteType, isSustainNote)
    if noteType == 'White Note' and not isSustainNote then
        setHealth(0) -- instant death
    end
end
