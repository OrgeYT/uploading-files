function onCreatePost()
    -- Move opponent strums off screen
    for i = 0, 3 do
        setPropertyFromGroup('opponentStrums', i, 'x', -500) -- move off-screen
    end

    -- Move player strums to the middle
    local middleX = screenWidth / 2.2
    for i = 0, 3 do
        setPropertyFromGroup('playerStrums', i, 'x', middleX + (i-1.5) * 110) -- spread slightly
    end

    -- Move camera instantly to (0,0)
    triggerEvent('Camera Follow Pos', 240, 150)
end
