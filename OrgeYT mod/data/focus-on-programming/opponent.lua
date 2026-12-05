function onCreatePost()
    for i = 0, 3 do
        setPropertyFromGroup('strumLineNotes', i, 'visible', false)
    end
end
function onSpawnNote(id, data, type, isSustainNote)
    if not getPropertyFromGroup('notes', id, 'mustPress') then
        setPropertyFromGroup('notes', id, 'visible', false)
    end
end