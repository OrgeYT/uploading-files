function onCreatePost()
    local centerX = 640 -- change this to move both groups
    local gap = 4       -- space between groups
    local arrowSize = 56 -- 178 * 0.87

    -- Force botplay
    setProperty('cpuControlled', true)

    local totalWidth = (1 * arrowSize) + gap
    local startX = centerX - (totalWidth / 2)

    -- Player strums (LEFT)
    for i = 0, 3 do
        setPropertyFromGroup('playerStrums', i, 'scale.x', 0.5)
        setPropertyFromGroup('playerStrums', i, 'scale.y', 0.5)
        updateHitboxFromGroup('playerStrums', i)

        setPropertyFromGroup('playerStrums', i, 'x',
            startX + (i * arrowSize))
    end

    -- Opponent strums (RIGHT)
    for i = 0, 3 do
        setPropertyFromGroup('opponentStrums', i, 'scale.x', 0.5)
        setPropertyFromGroup('opponentStrums', i, 'scale.y', 0.5)
        updateHitboxFromGroup('opponentStrums', i)

        setPropertyFromGroup('opponentStrums', i, 'x',
            startX + (4 * arrowSize) + gap + (i * arrowSize))
    end
end

function onSpawnNote(id)
    setPropertyFromGroup('notes', id, 'scale.x', 0.5)
    setPropertyFromGroup('notes', id, 'scale.y', 0.5)

    callMethod('notes.members[' .. id .. '].updateHitbox')
end

function opponentNoteHit(id, direction, noteType, isSustainNote)
    characterPlayAnim('gf', getSingAnim(direction), true)
    setProperty('gf.holdTimer', 0)
end

function goodNoteHit(id, direction, noteType, isSustainNote)
    characterPlayAnim('gf', getSingAnim(direction), true)
    setProperty('gf.holdTimer', 0)
end

function getSingAnim(direction)
    if direction == 0 then
        return 'singLEFT'
    elseif direction == 1 then
        return 'singDOWN'
    elseif direction == 2 then
        return 'singUP'
    elseif direction == 3 then
        return 'singRIGHT'
    end

    return 'idle'
end