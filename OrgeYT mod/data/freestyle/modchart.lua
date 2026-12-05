local hudDancing = false
local isCircled = false
local slightSpin = false
local focusOpponent = false
local focusPlayer = false
local hudBouncing = false
local hudNoteFollow = false

local currentRotation = 0

function onCreate()
    makeLuaSprite('blackFlash', '', 0, 0)
    makeGraphic('blackFlash', screenWidth, screenHeight, '000000')
    setObjectCamera('blackFlash', 'other')
    setProperty('blackFlash.alpha', 0)
    addLuaSprite('blackFlash', true)
end

function onCreatePost()
    setProperty('camHUD.y', 720)
    setProperty('camHUD.alpha', 0)
end

function onSongStart()
    doTweenY('hudInY', 'camHUD', 0, 9, 'quadInOut')
    doTweenAlpha('hudInAlpha', 'camHUD', 1, 9, 'quadInOut')
end

function onUpdate(elapsed)
    local songPos = getSongPosition() / 1000 
    
    -- --- BLACKBANGS ---
    checkBlackBang(songPos, 84.57) 
    checkBlackBang(songPos, 85.00)
    checkBlackBang(songPos, 85.42)
    checkBlackBang(songPos, 89.15)
    checkBlackBang(songPos, 89.58)
    checkBlackBang(songPos, 90.00)
    checkBlackBang(songPos, 93.71)
    checkBlackBang(songPos, 94.14)
    checkBlackBang(songPos, 94.57)
    checkBlackBang(songPos, 98.28)
    checkBlackBang(songPos, 98.71)
    checkBlackBang(songPos, 99.14)

    -- --- HUD RECOIL FORCE (The "Push Back") ---
    if hudNoteFollow then
        -- This pulls the HUD back to 0,0 constantly
        local lerpSpeed = elapsed * 8 -- Adjust this to make the snap back faster/slower
        setProperty('camHUD.x', lerp(getProperty('camHUD.x'), 0, lerpSpeed))
        setProperty('camHUD.y', lerp(getProperty('camHUD.y'), 0, lerpSpeed))
    end

    -- --- SLIGHT SPIN LOGIC & RESET ---
    local shouldSpin = (songPos >= 36.57 and songPos < 45.71) or (songPos >= 100.57 and songPos < 118.85)
    
    if shouldSpin then
        slightSpin = true
        for i = 0, 3 do
            local sx = math.sin(songPos * 2 + i) * 20
            local sy = math.cos(songPos * 2 + i) * 20
            setPropertyFromGroup('opponentStrums', i, 'x', _G['defaultOpponentStrumX'..i] + sx)
            setPropertyFromGroup('opponentStrums', i, 'y', _G['defaultOpponentStrumY'..i] + sy)
            setPropertyFromGroup('playerStrums', i, 'x', _G['defaultPlayerStrumX'..i] + sx)
            setPropertyFromGroup('playerStrums', i, 'y', _G['defaultPlayerStrumY'..i] + sy)
        end
    elseif not shouldSpin and slightSpin then
        -- This ONLY triggers the moment the spin is supposed to stop
        slightSpin = false
        resetStrumsSmooth()
    end

    -- --- HUD NOTE FOLLOW TOGGLES ---
    if songPos >= 105.14 and songPos < 109.71 then
        hudNoteFollow = true
    elseif songPos >= 109.71 and songPos < 114.28 then
        hudNoteFollow = false
    elseif songPos >= 114.28 and songPos < 118.85 then
        hudNoteFollow = true
    elseif songPos >= 118.85 then
        hudNoteFollow = false
    end

    -- --- PERFORMANCE & TIMING CHECKS ---
    if (songPos >= 15.42 and songPos < 16.00) or (songPos >= 17.71 and songPos < 18.28) then
        hudDancing = true
    else
        hudDancing = false
    end

    -- Middle Scroll Circles
    if songPos >= 27.42 and songPos < 31.42 then
        circleOpponentLogic(songPos)
    elseif songPos >= 32.00 and songPos < 36.00 then
        circlePlayerLogic(songPos)
    end

    -- Focus Sections
    if songPos >= 45.71 and songPos < 54.85 then
        focusOpponent = true
        handleFocusStrums('opponentStrums', 'playerStrums', songPos)
    elseif songPos >= 54.85 and songPos < 64.00 then
        focusOpponent = false
        focusPlayer = true
        handleFocusStrums('playerStrums', 'opponentStrums', songPos)
    elseif songPos >= 64.00 and songPos < 82.28 then
        if focusPlayer then focusPlayer = false resetStrumsSmooth() end
        hudBouncing = true
    elseif songPos >= 82.28 then
        hudBouncing = false
    end
end

-- This makes the HUD move when YOU hit a note
function onGoodNoteHit(id, noteData, noteType, isSustainNote)
    if hudNoteFollow then
        local movePower = 35 -- Increased power so you can feel it
        if noteData == 0 then setProperty('camHUD.x', getProperty('camHUD.x') - movePower)
        elseif noteData == 1 then setProperty('camHUD.y', getProperty('camHUD.y') + movePower)
        elseif noteData == 2 then setProperty('camHUD.y', getProperty('camHUD.y') - movePower)
        elseif noteData == 3 then setProperty('camHUD.x', getProperty('camHUD.x') + movePower)
        end
    end
end

-- Also make the HUD move when the OPPONENT hits a note (optional, but looks cooler)
function onOpponentNoteHit(id, noteData, noteType, isSustainNote)
    if hudNoteFollow then
        local movePower = 20 -- Slightly weaker for opponent hits
        if noteData == 0 then setProperty('camHUD.x', getProperty('camHUD.x') - movePower)
        elseif noteData == 1 then setProperty('camHUD.y', getProperty('camHUD.y') + movePower)
        elseif noteData == 2 then setProperty('camHUD.y', getProperty('camHUD.y') - movePower)
        elseif noteData == 3 then setProperty('camHUD.x', getProperty('camHUD.x') + movePower)
        end
    end
end

function checkBlackBang(songPos, target)
    if songPos >= target and songPos < target + 0.05 then
        setProperty('blackFlash.alpha', 1)
        doTweenAlpha('bbFade'..target, 'blackFlash', 0, 0.3, 'linear')
    end
end

function handleFocusStrums(focusGroup, hideGroup, songPos)
    for i = 0, 3 do
        setPropertyFromGroup(hideGroup, i, 'x', -500)
        local moveX = 320 + (math.sin(songPos * 2) * 300)
        setPropertyFromGroup(focusGroup, i, 'x', moveX + (i * 110))
        setPropertyFromGroup(focusGroup, i, 'angle', currentRotation)
    end
end

function onBeatHit()
    if focusOpponent or focusPlayer then currentRotation = currentRotation + 45 end
    if hudDancing then
        setProperty('camHUD.angle', curBeat % 2 == 0 and 5 or -5)
        doTweenAngle('hudBack', 'camHUD', 0, 0.2, 'sineOut')
        bumpHUD(1.05)
    end
    if hudBouncing then
        setProperty('camHUD.y', -20)
        doTweenY('hudVBack', 'camHUD', 0, 0.15, 'sineOut')
        bumpHUD(1.1)
    end
end

function bumpHUD(s)
    setProperty('camHUD.scale.x', s)
    setProperty('camHUD.scale.y', s)
    doTweenX('hSX', 'camHUD.scale', 1, 0.2, 'sineOut')
    doTweenY('hSY', 'camHUD.scale', 1, 0.2, 'sineOut')
end

function circleOpponentLogic(songPos)
    if not isCircled then isCircled = true end
    for i = 0, 3 do
        setPropertyFromGroup('playerStrums', i, 'x', -500)
        local x = 412 + (math.sin(songPos * 5 + i) * 50)
        local y = 50 + (math.cos(songPos * 5 + i) * 50)
        setPropertyFromGroup('opponentStrums', i, 'x', x + (i - 2) * 110 + 100)
        setPropertyFromGroup('opponentStrums', i, 'y', y)
    end
end

function circlePlayerLogic(songPos)
    if not isCircled then isCircled = true end
    for i = 0, 3 do
        setPropertyFromGroup('opponentStrums', i, 'x', -500)
        local x = 412 + (math.sin(songPos * 5 + i) * 50)
        local y = 50 + (math.cos(songPos * 5 + i) * 50)
        setPropertyFromGroup('playerStrums', i, 'x', x + (i - 2) * 110 + 100)
        setPropertyFromGroup('playerStrums', i, 'y', y)
    end
end

function resetStrumsSmooth()
    currentRotation = 0
    isCircled = false
    for i = 0, 3 do
        noteTweenX('resDX'..i, i, _G['defaultOpponentStrumX'..i], 0.25, 'expoOut')
        noteTweenY('resDY'..i, i, _G['defaultOpponentStrumY'..i], 0.25, 'expoOut')
        noteTweenAngle('resDA'..i, i, 0, 0.25, 'expoOut')
        noteTweenX('resBX'..i, i + 4, _G['defaultPlayerStrumX'..i], 0.25, 'expoOut')
        noteTweenY('resBY'..i, i + 4, _G['defaultPlayerStrumY'..i], 0.25, 'expoOut')
        noteTweenAngle('resBA'..i, i + 4, 0, 0.25, 'expoOut')
    end
end

function lerp(a, b, t) return a + (b - a) * t end