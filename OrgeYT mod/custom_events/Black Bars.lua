local topBar = nil
local bottomBar = nil
local originalStrumY = {}
local barHeight = 130  -- Default height (you can change this)

function onCreatePost()
    -- Top Black Bar
    makeLuaSprite('topBlackBar', '', 0, -barHeight)
    makeGraphic('topBlackBar', screenWidth, barHeight, '000000')
    setObjectCamera('topBlackBar', 'hud')
    addLuaSprite('topBlackBar', false)
    setProperty('topBlackBar.alpha', 1)

    -- Bottom Black Bar
    makeLuaSprite('bottomBlackBar', '', 0, screenHeight)
    makeGraphic('bottomBlackBar', screenWidth, barHeight, '000000')
    setObjectCamera('bottomBlackBar', 'hud')
    addLuaSprite('bottomBlackBar', false)
    setProperty('bottomBlackBar.alpha', 1)

    -- Save original receptor positions
    for i = 0, 3 do
        originalStrumY[i] = getPropertyFromGroup('opponentStrums', i, 'y')
        originalStrumY[i+4] = getPropertyFromGroup('playerStrums', i, 'y')
    end
end

function onEvent(name, value1, value2)
    if name == "Black Bars" then
        local duration = 0.6
        local push = 65
        local customHeight = tonumber(value2)
        
        if customHeight then
            barHeight = customHeight
        end

        if value1 == "1" or value1 == 1 then
            -- Turn ON
            doTweenY('topIn', 'topBlackBar', 0, duration, 'quadOut')
            doTweenY('botIn', 'bottomBlackBar', screenHeight - barHeight, duration, 'quadOut')

            for i = 0, 3 do
                noteTweenY('opp'..i, i, originalStrumY[i] + push, duration, 'quadOut')
                noteTweenY('bf'..i, i+4, originalStrumY[i+4] + push, duration, 'quadOut')
            end

        elseif value1 == "0" or value1 == 0 then
            -- Turn OFF
            doTweenY('topOut', 'topBlackBar', -barHeight, duration, 'quadIn')
            doTweenY('botOut', 'bottomBlackBar', screenHeight, duration, 'quadIn')

            for i = 0, 3 do
                noteTweenY('oppR'..i, i, originalStrumY[i], duration, 'quadIn')
                noteTweenY('bfR'..i, i+4, originalStrumY[i+4], duration, 'quadIn')
            end
        end
    end
end