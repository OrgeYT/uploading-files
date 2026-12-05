-- =====================================
-- LIMBO MEGA-SCRIPT (V8 - ADJUSTED GRID)
-- =====================================

local defaultX = {}
local lastState = -1
local isBlinking = false
local blinkTimer = 0
local hudVisible = true
local initialized = false

-- [Minigame Vars]
local keys = {'minigameKey1', 'minigameKey2', 'minigameKey3', 'minigameKey4'}
local keyPos = {} 
local selected = 1
local activePhase = 'none'
local correctSprite = ''
local minigameActive = false
local canSelect = false

-- [Layout Config - UPDATED FOR "MID-LEFT" POSITION]
local minigameLeftX = 280 -- Nudged further right from the edge
local minigameTopY = 200
local spacing = 160

-- [Timestamps]
local T_PILE, T_RESET = 48.0, 57.6
local T_MEM1_ON, T_MEM1_OFF = 67.2, 76.8
local T_BLINK1_ON, T_BLINK1_OFF = 86.4, 96.0
local T_MEM2_OFF = 115.2
local T_BLINK2_ON, T_BLINK2_OFF = 144.0, 148.8
local T_MEM3_OFF, T_BLINK3_OFF = 153.6, 158.4
local T_FINAL_OFF = 163.2

-- [Minigame Timestamps]
local MG_SHOW, MG_SHUFFLE = 177.6, 182.4
local MG_CHOOSE, MG_FAIL = 192.0, 196.17

function onCreatePost()
    for i = 0, 7 do defaultX[i] = getPropertyFromGroup('strumLineNotes', i, 'x') end
    
    for i = 1, 4 do
        local name = keys[i]
        local x = (i-1) % 2
        local y = math.floor((i-1) / 2)
        makeLuaSprite(name, 'Key', minigameLeftX + (x * spacing), minigameTopY + (y * spacing))
        setObjectCamera(name, 'hud')
        scaleObject(name, 0.6, 0.6)
        setProperty(name .. '.visible', false)
        addLuaSprite(name, true)
        keyPos[name] = i 
    end

    -- UI Text now follows the grid's X position
    makeLuaText('prompt', "", 600, minigameLeftX - 30, 80)
    setTextSize('prompt', 40)
    setTextAlignment('prompt', 'left')
    setObjectCamera('prompt', 'hud')
    addLuaText('prompt')

    makeLuaText('controls', "", 800, minigameLeftX - 30, 130)
    setTextSize('controls', 20)
    setTextAlignment('controls', 'left')
    setObjectCamera('controls', 'hud')
    addLuaText('controls')
end

function onUpdate(elapsed)
    local songTime = getSongPosition() / 1000
    if not initialized and defaultX[0] ~= 0 then initialized = true end
    if not initialized then return end

    -- 1. MODCHART STATE LADDER
    local currentState = 0
    if songTime >= T_FINAL_OFF then currentState = 11
    elseif songTime >= T_BLINK3_OFF then currentState = 10
    elseif songTime >= T_MEM3_OFF then currentState = 9
    elseif songTime >= T_BLINK2_OFF then currentState = 8
    elseif songTime >= T_BLINK2_ON then currentState = 7
    elseif songTime >= T_MEM2_OFF then currentState = 6
    elseif songTime >= T_BLINK1_OFF then currentState = 5
    elseif songTime >= T_BLINK1_ON then currentState = 4
    elseif songTime >= T_MEM1_OFF then currentState = 3
    elseif songTime >= T_MEM1_ON then currentState = 2
    elseif songTime >= T_RESET then currentState = 1
    elseif songTime >= T_PILE then currentState = 0.5
    end

    if currentState ~= lastState then
        applyModchartState(currentState)
        lastState = currentState
    end

    -- 2. MINIGAME LOGIC
    if songTime >= MG_SHOW and songTime < MG_FAIL + 5 then
        if not minigameActive then minigameActive = true startMinigame() end
        if songTime >= MG_CHOOSE and activePhase == 'shuffling' then
            startChoosingPhase()
        elseif songTime >= MG_SHUFFLE and activePhase == 'showing' then
            startShufflingPhase()
        end
        if activePhase == 'choosing' and canSelect then
            if keyJustPressed('left') and selected > 1 then selected = selected - 1 updateHighlight() end
            if keyJustPressed('right') and selected < 4 then selected = selected + 1 updateHighlight() end
            if getPropertyFromClass('flixel.FlxG', 'keys.justPressed.SPACE') then checkSelection() end
            if songTime >= MG_FAIL then finishGame(false) end
        end
    end

    -- 3. BLINKING
    if isBlinking then
        blinkTimer = blinkTimer + elapsed
        if blinkTimer >= (crochet / 1000) / 2 then
            blinkTimer = 0
            hudVisible = not hudVisible
            setProperty('camHUD.alpha', hudVisible and 1 or 0)
        end
    end
end

-- =====================================
-- MINIGAME CORE FUNCTIONS
-- =====================================

function startMinigame()
    activePhase = 'showing'
    canSelect = false
    for i = 0, 3 do noteTweenAlpha('hideOpp'..i, i, 0, 0.5, 'linear') end
    local r = getRandomInt(1, 4)
    correctSprite = keys[r]
    for i = 1, 4 do
        setProperty(keys[i]..'.visible', true)
        setProperty(keys[i]..'.alpha', 1)
        if keys[i] == correctSprite then loadGraphic(keys[i], 'Highlightedkey') end
    end
    setTextString('prompt', "WATCH THE KEY")
end

function startShufflingPhase()
    activePhase = 'shuffling'
    loadGraphic(correctSprite, 'Key')
    setTextString('prompt', "SHUFFLING...")
    runTimer('shuffleTick', 0.45, 20)
end

function startChoosingPhase()
    activePhase = 'choosing'
    cancelTimer('shuffleTick')
    
    setTextString('prompt', "WHICH ONE?")
    setTextString('controls', "LEFT / RIGHT → Move | SPACE → Select")
    
    for i = 1, 4 do
        local spriteName = keys[i]
        local currentSlot = keyPos[spriteName]
        -- Lineup X is now relative to the new grid position
        doTweenX('lineX'..i, spriteName, (minigameLeftX - 100) + (currentSlot * 180), 0.8, 'cubeOut')
        doTweenY('lineY'..i, spriteName, 350, 0.8, 'cubeOut')
    end
    runTimer('enableInput', 0.5)
end

function onTimerCompleted(tag)
    if tag == 'shuffleTick' and activePhase == 'shuffling' then
        local aIdx, bIdx = getRandomInt(1, 4), getRandomInt(1, 4)
        if aIdx ~= bIdx then
            local aName, bName = keys[aIdx], keys[bIdx]
            local tempSlot = keyPos[aName]
            keyPos[aName] = keyPos[bName]
            keyPos[bName] = tempSlot
            moveSpriteToSlot(aName)
            moveSpriteToSlot(bName)
        end
    elseif tag == 'enableInput' then
        canSelect = true
        updateHighlight()
    end
end

function moveSpriteToSlot(name)
    local slot = keyPos[name]
    local tx = minigameLeftX + ((slot-1) % 2 * spacing)
    local ty = minigameTopY + (math.floor((slot-1) / 2) * spacing)
    doTweenX('sX'..name, name, tx, 0.4, 'cubeInOut')
    doTweenY('sY'..name, name, ty, 0.4, 'cubeInOut')
end

function updateHighlight()
    for i = 1, 4 do
        local spriteName = keys[i]
        if keyPos[spriteName] == selected then 
            setProperty(spriteName..'.color', getColorFromHex('00FF00'))
            setProperty(spriteName..'.scale.x', 0.7)
            setProperty(spriteName..'.scale.y', 0.7)
        else 
            setProperty(spriteName..'.color', getColorFromHex('FFFFFF'))
            setProperty(spriteName..'.scale.x', 0.6)
            setProperty(spriteName..'.scale.y', 0.6)
        end
    end
end

function checkSelection()
    local pickedSprite = ""
    for name, slot in pairs(keyPos) do
        if slot == selected then pickedSprite = name break end
    end
    finishGame(pickedSprite == correctSprite)
end

function finishGame(win)
    canSelect = false
    activePhase = 'ended'
    setTextString('controls', "")
    if win then
        setTextString('prompt', "CORRECT!")
        for i = 0, 3 do noteTweenAlpha('showOpp'..i, i, 1, 1, 'linear') end
        for i = 1, 4 do doTweenAlpha('fade'..i, keys[i], 0, 1, 'linear') end
    else
        setTextString('prompt', "FAILED")
        setProperty('health', -1)
    end
end

-- =====================================
-- MODCHART HELPERS
-- =====================================

function applyModchartState(s)
    isBlinking = false
    setProperty('camHUD.alpha', 1)
    if s == 0 then resetNotes(true) memoryShow(true)
    elseif s == 0.5 then pileNotes()
    elseif s == 1 then resetNotes()
    elseif s == 2 then memoryHide()
    elseif s == 3 then memoryShow()
    elseif s == 4 then isBlinking = true
    elseif s == 5 then memoryHide()
    elseif s == 6 then memoryShow()
    elseif s == 7 then isBlinking = true
    elseif s == 8 then memoryHide()
    elseif s == 9 then memoryShow() isBlinking = true
    elseif s == 10 then memoryHide()
    elseif s == 11 then memoryShow() end
end

function pileNotes()
    for i = 0, 7 do
        local targetX = (i <= 3) and defaultX[1] or defaultX[6]
        noteTweenX('move'..i, i, targetX, 0.5, 'cubeInOut')
    end
end

function resetNotes(instant)
    for i = 0, 7 do
        cancelTween('move'..i)
        if instant then setPropertyFromGroup('strumLineNotes', i, 'x', defaultX[i])
        else noteTweenX('move'..i, i, defaultX[i], 0.5, 'cubeInOut') end
    end
end

function memoryHide()
    for i = 4, 7 do noteTweenAlpha('alpha'..i, i, 0, 0.3, 'cubeInOut') end
end

function memoryShow(instant)
    for i = 4, 7 do
        cancelTween('alpha'..i)
        if instant then setPropertyFromGroup('strumLineNotes', i, 'alpha', 1)
        else noteTweenAlpha('alpha'..i, i, 1, 0.3, 'cubeInOut') end
    end
end