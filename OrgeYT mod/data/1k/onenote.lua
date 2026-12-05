function onCreatePost()
    -- Opponent strums: 0 = Left, 1 = Down, 2 = Up, 3 = Right
    -- Player strums:   4 = Left, 5 = Down, 6 = Up, 7 = Right

    -- Move opponent LEFT, UP, RIGHT off screen
    setPropertyFromGroup('strumLineNotes', 0, 'x', -5000) -- Opp Left
    setPropertyFromGroup('strumLineNotes', 2, 'x', -5000) -- Opp Up
    setPropertyFromGroup('strumLineNotes', 3, 'x', -5000) -- Opp Right

    -- Move player LEFT, UP, RIGHT off screen
    setPropertyFromGroup('strumLineNotes', 4, 'x', -5000) -- Player Left
    setPropertyFromGroup('strumLineNotes', 6, 'x', -5000) -- Player Up
    setPropertyFromGroup('strumLineNotes', 7, 'x', -5000) -- Player Right
end
