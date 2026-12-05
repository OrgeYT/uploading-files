function onCreatePost()
    local screenW = getPropertyFromClass('flixel.FlxG', 'width')
    local screenH = getPropertyFromClass('flixel.FlxG', 'height')

    -- RIGHT HALF (full black)
    makeLuaSprite('blackRight', nil, screenW / 2, 0)
    makeGraphic('blackRight', screenW / 2, screenH, '000000')
    setObjectCamera('blackRight', 'hud')
    addLuaSprite('blackRight', false)

    -- LEFT TOP BAR
    makeLuaSprite('blackTop', nil, 0, 0)
    makeGraphic('blackTop', screenW / 2, screenH * 0.15, '000000') -- 15% height
    setObjectCamera('blackTop', 'hud')
    addLuaSprite('blackTop', false)

    -- LEFT BOTTOM BAR
    makeLuaSprite('blackBottom', nil, 0, screenH * 0.85)
    makeGraphic('blackBottom', screenW / 2, screenH * 0.15, '000000') -- 15% height
    setObjectCamera('blackBottom', 'hud')
    addLuaSprite('blackBottom', false)
end