function onCreatePost()
    local centerX = (screenWidth / 2) - 223

    -- opponent strums
    for i = 0,3 do
        setPropertyFromGroup('opponentStrums', i, 'x', centerX + (112 * i))
        setPropertyFromGroup('opponentStrums', i, 'alpha', 0.25)
    end

    -- player strums
    for i = 0,3 do
        setPropertyFromGroup('playerStrums', i, 'x', centerX + (112 * i))
    end
end

function onUpdatePost()
    -- make opponent notes transparent too
    for i = 0, getProperty('notes.length')-1 do
        if not getPropertyFromGroup('notes', i, 'mustPress') then
            setPropertyFromGroup('notes', i, 'alpha', 0.25)
        end
    end
end
