-- HUD Snake Game for Psych Engine
-- Snake head visible (bright green), snaps instantly
-- Apple uses 'appleimageee' asset
-- When you die, leftover snake sprites are placed at the top-left for storage

math.randomseed(os.time())

-- Grid
local gridW, gridH = 25, 14
local cellSize = 50
local offsetX, offsetY = 15, 10

-- Directions (1 = left, 2 = right, 3 = up, 4 = down)
local directions = {
    {dx = -1, dy = 0}, -- left
    {dx = 1,  dy = 0}, -- right
    {dx = 0,  dy = -1}, -- up
    {dx = 0,  dy = 1}  -- down
}

-- Game state
local snake = {}
local extraSegments = {} -- store sprite names for tail segments
local headSprite = nil
local currentDir = 1
local queuedDir = 1
local appleX, appleY = 0, 0
local moveTimer = 0
local moveInterval = 0.18
local isBot = true
local gameActive = false

local menuIndex = 1
local menuOptions = {"Human", "Bot"}
local menuTexts = {}
local controlsTexts = {}
local gridSquares = {}
local screenWidth = 1280 -- default; overwritten in onCreatePost if available

-- Storage (graveyard) variables
local storageSprites = {} -- names of storage sprites currently present
local storageCounter = 0
local storageOffsetX, storageOffsetY = 5, 5
local storageGap = 5

-- Helpers
local function makeColorHex(hex)
    if not hex then return "000000" end
    hex = tostring(hex)
    hex = hex:gsub("^0x", ""):gsub("^#", "")
    return hex:upper()
end

-- Create
function onCreate()
    setProperty('skipCountdown', true)
end

function onCreatePost()
    -- Try to get true screen width from FlxG if present
    pcall(function() screenWidth = getPropertyFromClass('flixel.FlxG', 'width') end)

    -- Hide arrows
    for i = 0, 7 do
        pcall(function() setProperty('strumLineNotes.members[' .. i .. '].visible', false) end)
    end

    -- Hide HP and time bars
    pcall(function()
        setProperty('healthBar.visible', false)
        setProperty('healthBarBG.visible', false)
        setProperty('iconP1.visible', false)
        setProperty('iconP2.visible', false)
        setProperty('timeBar.visible', false)
        setProperty('timeBarBG.visible', false)
        setProperty('timeTxt.visible', false)
        setProperty('scoreTxt.visible', false)
    end)

    -- Grid (visual squares)
    for x = 0, gridW - 1 do
        for y = 0, gridH - 1 do
            local name = 'grid' .. x .. '_' .. y
            makeLuaSprite(name, '', offsetX + x * cellSize, offsetY + y * cellSize)
            local color = ((x + y) % 2 == 0) and makeColorHex('FFFFFF') or makeColorHex('DDDDDD')
            makeGraphic(name, cellSize, cellSize, color)
            setObjectCamera(name, 'hud')
            addLuaSprite(name, false)
            table.insert(gridSquares, name)
        end
    end

    -- Apple using 'appleimageee'
    makeLuaSprite('apple', 'appleimageee', offsetX, offsetY)
    setObjectCamera('apple', 'hud')
    addLuaSprite('apple', false)
    setProperty('apple.visible', false)

    -- Menu text
    for i = 1, #menuOptions do
        local tName = 'menu' .. i
        makeLuaText(tName, menuOptions[i], 200, 0, 150 + i * 40)
        setTextSize(tName, 30)
        setTextAlignment(tName, 'center')
        setObjectCamera(tName, 'hud')
        addLuaText(tName)
        table.insert(menuTexts, tName)
    end

    -- Controls text
    makeLuaText('ctrl1', 'Use your keybinds to play', 400, 0, 50)
    setTextSize('ctrl1', 24)
    setTextAlignment('ctrl1', 'center')
    setObjectCamera('ctrl1', 'hud')
    addLuaText('ctrl1')
    table.insert(controlsTexts, 'ctrl1')

    makeLuaText('ctrl2', 'Press Left arrow for Accept', 400, 0, 80)
    setTextSize('ctrl2', 24)
    setTextAlignment('ctrl2', 'center')
    setObjectCamera('ctrl2', 'hud')
    addLuaText('ctrl2')
    table.insert(controlsTexts, 'ctrl2')

    -- Instructions (hidden by default)
    local instrX = (screenWidth - 600) / 2
    makeLuaText('instr', 'Use arrow keys to move the snake.\nEat the apple to grow.\nAvoid hitting walls or yourself.', 600, instrX, offsetY + gridH * cellSize + 20)
    setTextSize('instr', 24)
    setTextAlignment('instr', 'center')
    setObjectCamera('instr', 'hud')
    addLuaText('instr')
    setProperty('instr.visible', false)
end

-- Utility: safe removal of a lua sprite if it exists
local function safeRemoveSprite(name)
    if not name then return end
    pcall(function() removeLuaSprite(name, true) end)
end

-- Remove previous storage sprites (to avoid clutter)
local function clearStorageSprites()
    for _, name in ipairs(storageSprites) do
        safeRemoveSprite(name)
    end
    storageSprites = {}
end

-- Reset snake to a random start (with storage of leftover visuals)
function resetSnake()
    -- If there's an existing snake, create storage sprites at top-left for each segment (head + tail)
    if #snake > 0 then
        -- Clear old storage visuals first
        clearStorageSprites()

        for i, seg in ipairs(snake) do
            storageCounter = storageCounter + 1
            local sName = 'stor_' .. storageCounter
            makeLuaSprite(sName, '', storageOffsetX + ((i - 1) * (cellSize + storageGap)), storageOffsetY)
            makeGraphic(sName, cellSize, cellSize, makeColorHex('00FF00'))
            setObjectCamera(sName, 'hud')
            addLuaSprite(sName, false)
            table.insert(storageSprites, sName)
        end
    end

    -- Remove existing head & tail sprites so we can spawn fresh ones
    if headSprite then
        safeRemoveSprite(headSprite)
        headSprite = nil
    end
    for _, name in ipairs(extraSegments) do
        safeRemoveSprite(name)
    end
    extraSegments = {}

    -- Reset snake data
    snake = {}
    local startX = math.random(2, gridW - 3)
    local startY = math.random(2, gridH - 3)

    snake[1] = {x = startX, y = startY}         -- head
    snake[2] = {x = startX + 1, y = startY}     -- tail (initial length = 2)

    currentDir = 1
    queuedDir = 1

    -- Head sprite (fresh)
    if headSprite == nil then
        makeLuaSprite('head', '', offsetX, offsetY)
        makeGraphic('head', cellSize, cellSize, makeColorHex('00FF00')) -- bright green
        setObjectCamera('head', 'hud')
        addLuaSprite('head', false)
        headSprite = 'head'
    end

    -- Create initial tail sprite (fresh)
    local name = 'seg1'
    makeLuaSprite(name, '', offsetX, offsetY)
    makeGraphic(name, cellSize, cellSize, makeColorHex('00FF00'))
    setObjectCamera(name, 'hud')
    addLuaSprite(name, false)
    table.insert(extraSegments, name)

    spawnApple()
    updateVisuals()
end

-- Spawn apple in a random free grid cell
function spawnApple()
    local tries = 0
    local maxTries = 10000
    local onSnake = true

    while onSnake and tries < maxTries do
        appleX = math.random(0, gridW - 1)
        appleY = math.random(0, gridH - 1)
        onSnake = false
        for _, seg in ipairs(snake) do
            if seg.x == appleX and seg.y == appleY then
                onSnake = true
                break
            end
        end
        tries = tries + 1
    end

    setProperty('apple.x', offsetX + appleX * cellSize)
    setProperty('apple.y', offsetY + appleY * cellSize)
    setProperty('apple.visible', true)
end

-- Grow snake (adds a new tail segment at the current tail position)
function growSnake()
    local tail = snake[#snake]
    local newSeg = {x = tail.x, y = tail.y}
    table.insert(snake, newSeg)

    local id = #extraSegments + 1
    local name = 'seg' .. id
    makeLuaSprite(name, '', offsetX, offsetY)
    makeGraphic(name, cellSize, cellSize, makeColorHex('00FF00'))
    setObjectCamera(name, 'hud')
    addLuaSprite(name, false)
    table.insert(extraSegments, name)
end

-- Update visuals: head and tail sprites positions; create any missing tail sprites
function updateVisuals()
    -- Ensure we have sprite for head
    if headSprite and snake[1] then
        local head = snake[1]
        setProperty(headSprite .. '.x', offsetX + head.x * cellSize)
        setProperty(headSprite .. '.y', offsetY + head.y * cellSize)
    end

    -- Ensure there are enough segment sprites for the current tail length
    for i = 2, #snake do
        local segIndex = i - 1
        if not extraSegments[segIndex] then
            local name = 'seg' .. segIndex
            makeLuaSprite(name, '', offsetX, offsetY)
            makeGraphic(name, cellSize, cellSize, makeColorHex('00FF00'))
            setObjectCamera(name, 'hud')
            addLuaSprite(name, false)
            extraSegments[segIndex] = name
        end
    end

    -- Update tail sprite positions
    for i = 2, #snake do
        local name = extraSegments[i - 1]
        if name and snake[i] then
            setProperty(name .. '.x', offsetX + snake[i].x * cellSize)
            setProperty(name .. '.y', offsetY + snake[i].y * cellSize)
        end
    end
end

-- Utility: checks collision of a position with the snake body (optionally ignore last index)
local function positionCollidesWithSnake(px, py, ignoreTailIndex)
    for i = 1, #snake do
        if i ~= ignoreTailIndex and snake[i].x == px and snake[i].y == py then
            return true
        end
    end
    return false
end

-- Main update (called every frame)
function onUpdatePost(elapsed)
    if not gameActive then
        -- Menu navigation
        if keyJustPressed('up') then
            menuIndex = menuIndex - 1
            if menuIndex < 1 then menuIndex = #menuOptions end
        elseif keyJustPressed('down') then
            menuIndex = menuIndex + 1
            if menuIndex > #menuOptions then menuIndex = 1 end
        elseif keyJustPressed('left') then
            -- start game with selection
            isBot = (menuOptions[menuIndex] == 'Bot')
            gameActive = true
            resetSnake()

            -- clear menu and controls texts
            for _, t in ipairs(menuTexts) do setTextString(t, "") end
            for _, t in ipairs(controlsTexts) do setTextString(t, "") end

            if not isBot then
                setProperty('instr.visible', true)
            end
        end

        -- Menu highlight positioning
        local centerX = screenWidth / 2
        for i, t in ipairs(menuTexts) do
            setProperty(t .. '.x', centerX - 100)
            if i == menuIndex then
                setTextColor(t, makeColorHex('FF0000'))
            else
                setTextColor(t, makeColorHex('FFFFFF'))
            end
        end

        for _, t in ipairs(controlsTexts) do
            setProperty(t .. '.x', centerX - 200)
        end

        return
    end

    -- Player input queued (if human)
    if not isBot then
        if keyJustPressed('left') and currentDir ~= 2 then
            queuedDir = 1
        elseif keyJustPressed('right') and currentDir ~= 1 then
            queuedDir = 2
        elseif keyJustPressed('up') and currentDir ~= 4 then
            queuedDir = 3
        elseif keyJustPressed('down') and currentDir ~= 3 then
            queuedDir = 4
        end
    end

    -- Simple Bot AI: greedy Manhattan distance, avoid collisions
    if isBot then
        local head = snake[1]
        local bestDir = currentDir
        local bestDist = math.huge

        for d = 1, 4 do
            local dir = directions[d]
            local nx, ny = head.x + dir.dx, head.y + dir.dy

            -- check inside grid
            if nx >= 0 and nx < gridW and ny >= 0 and ny < gridH then
                -- check collision with body (ignore tail cell because it may move away next step)
                local collides = positionCollidesWithSnake(nx, ny, #snake)
                if not collides then
                    local dist = math.abs(nx - appleX) + math.abs(ny - appleY)
                    if dist < bestDist then
                        bestDist = dist
                        bestDir = d
                    end
                end
            end
        end

        if bestDir then
            currentDir = bestDir
        end
    end

    -- Movement timer
    moveTimer = moveTimer + elapsed
    if moveTimer >= moveInterval then
        moveTimer = 0

        if not isBot then
            currentDir = queuedDir
        end

        local head = snake[1]
        local dir = directions[currentDir]
        local newHead = {x = head.x + dir.dx, y = head.y + dir.dy}

        -- Collision checks
        local hit = false

        -- wall collision
        if newHead.x < 0 or newHead.x >= gridW or newHead.y < 0 or newHead.y >= gridH then
            hit = true
        end

        -- body collision (we check all segments)
        if not hit then
            for i = 1, #snake do
                if snake[i].x == newHead.x and snake[i].y == newHead.y then
                    hit = true
                    break
                end
            end
        end

        if hit then
            -- On death, store leftover visuals at top-left and respawn fresh snake
            resetSnake()
            return
        end

        -- move: insert new head
        table.insert(snake, 1, newHead)

        -- apple eaten?
        if newHead.x == appleX and newHead.y == appleY then
            -- play a confirmation sound if available
            pcall(function() playSound('confirmMenu') end)
            spawnApple()
            growSnake()
        else
            -- remove last tail element to keep length
            table.remove(snake)
        end

        -- update visuals
        updateVisuals()
    end
end
