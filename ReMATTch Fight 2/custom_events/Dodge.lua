-- Dodge event
-- First run: shows the dodge icon. Second run: if you didn't press SPACE in between, you die.
-- Time skipping is safe: if the song position jumps while the icon is up, or the two events
-- fire practically at the same moment (skipped over), you are forgiven instead of killed.

local active = false
local dodged = false
local pulse = 0
local activeTime = 0        -- real time (seconds) the icon has actually been on screen
local lastSongPos = nil

local MIN_WINDOW = 0.25     -- you must have actually had this long to dodge before you can die
local JUMP = 400            -- song position jump (ms) in one frame = a time skip

function onCreatePost()
    precacheImage('dodgeIcon')
    if checkFileExists('sounds/dodgeWarning.ogg') then precacheSound('dodgeWarning') end
    if checkFileExists('sounds/dodgeSuccess.ogg') then precacheSound('dodgeSuccess') end
    makeLuaSprite('dodgeIcon', 'dodgeIcon', 0, 0)
    setObjectCamera('dodgeIcon', 'camHUD')
    screenCenter('dodgeIcon', 'xy')
    setProperty('dodgeIcon.alpha', 0)
    setProperty('dodgeIcon.color', getColorFromHex('FF2D2D'))
    addLuaSprite('dodgeIcon', true)

    makeLuaText('dodgeText', 'SPACE!', 400, 0, 0)
    setTextSize('dodgeText', 40)
    setTextAlignment('dodgeText', 'center')
    setObjectCamera('dodgeText', 'camHUD')
    screenCenter('dodgeText', 'x')
    setProperty('dodgeText.y', getProperty('dodgeIcon.y') + getProperty('dodgeIcon.height') + 8)
    setProperty('dodgeText.alpha', 0)
    addLuaText('dodgeText')
end

-- plays sounds/<name>.ogg if the file exists
local function playDodgeSound(name)
    if checkFileExists('sounds/' .. name .. '.ogg') then
        playSound(name, 1)
    end
end

local function hideIcon()
    cancelTween('dodgeIconFade')
    cancelTween('dodgeTextFade')
    doTweenAlpha('dodgeIconFade', 'dodgeIcon', 0, 0.25, 'linear')
    doTweenAlpha('dodgeTextFade', 'dodgeText', 0, 0.25, 'linear')
end

local function hideIconNow()
    cancelTween('dodgeIconFade')
    cancelTween('dodgeTextFade')
    setProperty('dodgeIcon.alpha', 0)
    setProperty('dodgeText.alpha', 0)
end

function onEvent(name, value1, value2)
    if name ~= 'Dodge' then return end

    if not active then
        -- start: show the icon
        active = true
        dodged = false
        activeTime = 0
        cancelTween('dodgeIconFade')
        cancelTween('dodgeTextFade')
        setProperty('dodgeIcon.color', getColorFromHex('FF2D2D'))
        setProperty('dodgeIcon.alpha', 1)
        setProperty('dodgeText.alpha', 1)
        setTextColor('dodgeText', 'FF2D2D')
        setTextString('dodgeText', 'SPACE!')
        playDodgeSound('dodgeWarning') -- warning sound
        if getProperty('cpuControlled') then dodged = true end -- botplay
    else
        -- check: did you dodge?
        active = false
        if dodged then
            hideIcon()
        elseif activeTime < MIN_WINDOW then
            -- you never really had a chance to press SPACE (events were skipped over) -> forgiven
            hideIconNow()
        else
            hideIconNow()
            setHealth(0) -- instant death
        end
    end
end

function onUpdate(elapsed)
    -- detect time skips
    local pos = getSongPosition()
    if lastSongPos ~= nil and math.abs(pos - lastSongPos) > JUMP and active and not dodged then
        -- the player skipped through the dodge window -> forgive it
        dodged = true
        hideIconNow()
    end
    lastSongPos = pos

    if not active then return end
    activeTime = activeTime + elapsed

    pulse = pulse + elapsed * 10
    local s = 1 + math.sin(pulse) * 0.06
    if dodged then s = 1 end
    setProperty('dodgeIcon.scale.x', s)
    setProperty('dodgeIcon.scale.y', s)

    if not dodged and keyboardJustPressed('SPACE') then
        dodged = true
        setProperty('dodgeIcon.color', getColorFromHex('33FF66'))
        setTextColor('dodgeText', '33FF66')
        setTextString('dodgeText', 'DODGED!')
        playDodgeSound('dodgeSuccess') -- successfully dodged sound
    end
end
