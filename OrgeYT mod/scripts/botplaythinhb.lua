local playerHits = 0
local opponentHits = 0

local totalPlayerHits = 0
local totalOpponentHits = 0

local playerNPS = 0
local opponentNPS = 0

local playerMaxNPS = 0
local opponentMaxNPS = 0

function onCreatePost()
    makeLuaText('playerNPS', '', 300, 770, 20)
    setTextAlignment('playerNPS', 'center')
    setTextSize('playerNPS', 20)
    addLuaText('playerNPS')

    makeLuaText('opponentNPS', '', 300, 130, 20)
    setTextAlignment('opponentNPS', 'center')
    setTextSize('opponentNPS', 20)
    addLuaText('opponentNPS')

    -- 🔥 FIXED CENTER TEXT
    makeLuaText('hitCompare', '', 600, 0, 0)
    setTextSize('hitCompare', 20)
    setTextAlignment('hitCompare', 'center')
    setObjectCamera('hitCompare', 'hud')
    addLuaText('hitCompare')
    setProperty('hitCompare.width', 600)

    -- Bottom stats
    makeLuaText('totalNPS', '', 500, 0, 650)
    setTextAlignment('totalNPS', 'center')
    setTextSize('totalNPS', 20)
    addLuaText('totalNPS')

    makeLuaText('totalMaxNPS', '', 500, 0, 680)
    setTextAlignment('totalMaxNPS', 'center')
    setTextSize('totalMaxNPS', 20)
    addLuaText('totalMaxNPS')

    if botPlay then
        setProperty('scoreTxt.visible', false)
    end

    runTimer('npsUpdate', 1, 0)
end

function onUpdatePost()
    if not botPlay then
        setProperty('scoreTxt.visible', true)
        setTextString('playerNPS', '')
        setTextString('opponentNPS', '')
        setTextString('hitCompare', '')
        setTextString('totalNPS', '')
        setTextString('totalMaxNPS', '')
        return
    end

    -- 🔥 Strum-based NPS positioning
    local pX = (getPropertyFromGroup('playerStrums', 0, 'x') + getPropertyFromGroup('playerStrums', 3, 'x')) / 2 - 80
    local oX = (getPropertyFromGroup('opponentStrums', 0, 'x') + getPropertyFromGroup('opponentStrums', 3, 'x')) / 2 - 80

    setProperty('playerNPS.x', pX)
    setProperty('playerNPS.y', getPropertyFromGroup('playerStrums', 0, 'y') - 35)

    setProperty('opponentNPS.x', oX)
    setProperty('opponentNPS.y', getPropertyFromGroup('opponentStrums', 0, 'y') - 35)

    setTextString('playerNPS', 'Player NPS: '..playerNPS..' ('..playerMaxNPS..')')
    setTextString('opponentNPS', 'Opponent NPS: '..opponentNPS..' ('..opponentMaxNPS..')')

    -- 🔥 TOTAL NPS (bottom center)
    local totalNPS = playerNPS + opponentNPS
    local totalMax = playerMaxNPS + opponentMaxNPS

    setProperty('totalNPS.x', (screenWidth - 500) / 2)
    setProperty('totalMaxNPS.x', (screenWidth - 500) / 2)

    setTextString('totalNPS', 'Total NPS: ' .. totalNPS)
    setTextString('totalMaxNPS', 'Total Max NPS: ' .. totalMax)

    -- 🔥 TRUE CENTER HIT COMPARISON
    local midY = (getPropertyFromGroup('playerStrums', 0, 'y') + getPropertyFromGroup('opponentStrums', 0, 'y')) / 2

    setProperty('hitCompare.x', (screenWidth - 600) / 2)
    setProperty('hitCompare.y', midY)

    local symbol = '='
    if totalOpponentHits > totalPlayerHits then
        symbol = '>'
    elseif totalOpponentHits < totalPlayerHits then
        symbol = '<'
    end

    setTextString(
        'hitCompare',
        '' .. totalOpponentHits .. ' ' .. symbol .. ' ' .. totalPlayerHits ..
        '\nTotal: ' .. (totalOpponentHits + totalPlayerHits)
    )
end

-- 🔥 NPS system (1 second reset)
function goodNoteHit()
    if botPlay then
        playerHits = playerHits + 1
        totalPlayerHits = totalPlayerHits + 1
    end
end

function opponentNoteHit()
    if botPlay then
        opponentHits = opponentHits + 1
        totalOpponentHits = totalOpponentHits + 1

        setProperty('health', math.max(0.05, getProperty('health') - 0.02))
    end
end

function onTimerCompleted(tag)
    if tag == 'npsUpdate' then
        playerNPS = playerHits
        opponentNPS = opponentHits

        if playerNPS > playerMaxNPS then
            playerMaxNPS = playerNPS
        end

        if opponentNPS > opponentMaxNPS then
            opponentMaxNPS = opponentNPS
        end

        playerHits = 0
        opponentHits = 0
    end
end