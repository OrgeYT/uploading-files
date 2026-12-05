-- Automatic event
-- First run: turns botplay on and shows "AUTOMATIC / (You get a break :3)" in the middle of the screen.
-- Second run: turns botplay off again (unless botplay was already on before the event) and hides the text.

local active = false
local botplayWasOn = false

function onCreatePost()
    makeLuaText('automaticTitle', 'AUTOMATIC', 0, 0, 0)
    setTextSize('automaticTitle', 72)
    setTextBorder('automaticTitle', 4, '000000')
    setObjectCamera('automaticTitle', 'camHUD')
    screenCenter('automaticTitle', 'xy')
    setProperty('automaticTitle.y', getProperty('automaticTitle.y') - 30)
    setProperty('automaticTitle.alpha', 0)
    addLuaText('automaticTitle')

    makeLuaText('automaticSub', '(You get a break :3)', 0, 0, 0)
    setTextSize('automaticSub', 36)
    setTextBorder('automaticSub', 3, '000000')
    setObjectCamera('automaticSub', 'camHUD')
    screenCenter('automaticSub', 'x')
    setProperty('automaticSub.y', getProperty('automaticTitle.y') + getProperty('automaticTitle.height') + 6)
    setProperty('automaticSub.alpha', 0)
    addLuaText('automaticSub')
end

local function showText()
    cancelTween('automaticTitleFade')
    cancelTween('automaticSubFade')
    setProperty('automaticTitle.alpha', 1)
    setProperty('automaticSub.alpha', 1)
end

local function hideText()
    cancelTween('automaticTitleFade')
    cancelTween('automaticSubFade')
    doTweenAlpha('automaticTitleFade', 'automaticTitle', 0, 0.25, 'linear')
    doTweenAlpha('automaticSubFade', 'automaticSub', 0, 0.25, 'linear')
end

function onEvent(name, value1, value2)
    if name ~= 'Automatic' then return end

    if not active then
        active = true
        botplayWasOn = getProperty('cpuControlled') -- remember if botplay was already on
        setProperty('cpuControlled', true)
        setProperty('botplayTxt.visible', true)
        showText()
    else
        active = false
        if not botplayWasOn then
            setProperty('cpuControlled', false)
            setProperty('botplayTxt.visible', false)
        end
        hideText()
    end
end
