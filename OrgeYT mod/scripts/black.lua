--[[ ================================
      MOD SETTINGS
=================================== ]]

local enableBlackBar = false
local barAlpha = 0.9
local barColor = '000000'
local style = 'default'

function loadBlackBarSettings()
    -- Directly access the mod settings table
    -- These keys match the "save" values provided in your settings JSON
    enableBlackBar = getModSetting('black')
    local osuMode = getModSetting('blackosu')

    if osuMode then
        style = 'osumania'
    else
        style = 'default'
    end
end


--[[ ================================
      MAIN LOGIC
=================================== ]]

function onCreatePost()
    loadBlackBarSettings()

    if not enableBlackBar then return end

    -- Get player arrow positions (4 to 7)
    local minX = math.huge
    local maxX = -math.huge
    local yStart = 0

    for i = 4, 7 do
        local x = getPropertyFromGroup('strumLineNotes', i, 'x')
        local width = getPropertyFromGroup('strumLineNotes', i, 'width')
        local y = getPropertyFromGroup('strumLineNotes', i, 'y')

        if x < minX then minX = x end
        if x + width > maxX then maxX = x + width end

        yStart = y
    end

    local barWidth = style == 'osumania' and 1280 or (maxX - minX)
    local barX = style == 'osumania' and 0 or minX
    local barY = style == 'osumania' and 0 or yStart
    local barHeight = style == 'osumania' and 720 or (720 - yStart)

    -- Create black bar
    makeLuaSprite('playerBlackBar', '', barX, barY)
    makeGraphic('playerBlackBar', barWidth, barHeight, barColor)
    setScrollFactor('playerBlackBar', 0, 0)
    setObjectCamera('playerBlackBar', 'hud')

    if style == 'osumania' then
        setProperty('playerBlackBar.alpha', 1)
    else
        setProperty('playerBlackBar.alpha', barAlpha)
    end

    addLuaSprite('playerBlackBar', false)


    if style == 'osumania' then

        -- Center player arrows
        local screenCenterX = 1280 / 2
        local totalWidth = maxX - minX
        local offset = screenCenterX - (minX + totalWidth / 2)

        for i = 4, 7 do
            local x = getPropertyFromGroup('strumLineNotes', i, 'x')
            setPropertyFromGroup('strumLineNotes', i, 'x', x + offset)
        end


        -- Add white side bars
        local sideBarWidth = 4

        makeLuaSprite('leftWhiteBar', '', minX + offset, yStart)
        makeGraphic('leftWhiteBar', sideBarWidth, barHeight, 'FFFFFF')
        setScrollFactor('leftWhiteBar', 0, 0)
        setObjectCamera('leftWhiteBar', 'hud')
        addLuaSprite('leftWhiteBar', false)


        makeLuaSprite('rightWhiteBar', '', maxX + offset - sideBarWidth, yStart)
        makeGraphic('rightWhiteBar', sideBarWidth, barHeight, 'FFFFFF')
        setScrollFactor('rightWhiteBar', 0, 0)
        setObjectCamera('rightWhiteBar', 'hud')
        addLuaSprite('rightWhiteBar', false)


        -- Hide opponent arrows
        for i = 0, 3 do
            setPropertyFromGroup('strumLineNotes', i, 'x', -1000)
        end


        -- Hide opponent unspawn notes
        for i = 0, getProperty('unspawnNotes.length') - 1 do
            if getPropertyFromGroup('unspawnNotes', i, 'mustPress') == false then
                setPropertyFromGroup('unspawnNotes', i, 'x', -1000)
            end
        end
    end
end


function onUpdate(elapsed)

    if style == 'osumania' then

        -- Keep opponent notes hidden
        for i = 0, getProperty('notes.length') - 1 do
            if getPropertyFromGroup('notes', i, 'mustPress') == false then
                setPropertyFromGroup('notes', i, 'x', -1000)
            end
        end

    end

end