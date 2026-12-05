-- Put this in a Lua script inside mods/scripts/

local shown = false
local hidden = false

function onCreate()
    makeLuaText('lyricText', 'Can i slap boyfriends a#s?', 1280, 0, 500)
    setTextSize('lyricText', 40)
    setTextAlignment('lyricText', 'center')
    screenCenter('lyricText', 'x')
    setObjectCamera('lyricText', 'hud')
    addLuaText('lyricText')
    setProperty('lyricText.visible', false)
end

function onUpdate(elapsed)
    local songPos = getSongPosition() / 1000

    -- Show at 1:05.45
    if songPos >= 65.45 and not shown then
        shown = true
        setProperty('lyricText.visible', true)
    end

    -- Hide at 1:07.63
    if songPos >= 67.63 and not hidden then
        hidden = true
        setProperty('lyricText.visible', false)
    end
end