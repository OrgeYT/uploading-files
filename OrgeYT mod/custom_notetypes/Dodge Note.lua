function onCreate()
    -- Loop through all notes in the chart to find the custom note type
    for i = 0, getProperty('unspawnNotes.length') - 1 do
        if getPropertyFromGroup('unspawnNotes', i, 'noteType') == 'Dodge Note' then
            -- Points to your custom yellow/white outline texture in mods/images/
            setPropertyFromGroup('unspawnNotes', i, 'texture', '/custom_notes/dodgenote_assets')
            
            -- Prevents the default singing/miss animations from overriding our custom ones
            setPropertyFromGroup('unspawnNotes', i, 'noAnimation', true)
            setPropertyFromGroup('unspawnNotes', i, 'noMissAnimation', true)
        end
    end
end

function goodNoteHit(id, noteData, noteType, isSustainNote)
    if noteType == 'Dodge Note' then
        -- Gain extra HP (Normal notes give ~0.023, this gives an extra 0.12)
        local currentHealth = getProperty('health')
        setProperty('health', currentHealth + 0.12)
        
        -- Play the dodge animation on Boyfriend
        characterPlayAnim('boyfriend', 'dodge', true)
        setProperty('boyfriend.specialAnim', true)
    end
end

function noteMiss(id, noteData, noteType, isSustainNote)
    if noteType == 'Dodge Note' then
        -- Lose a lot of HP (Normal miss takes 0.0475, this drops an extra 0.4)
        local currentHealth = getProperty('health')
        setProperty('health', currentHealth - 0.4)
        
        -- Play the hurt animation on Boyfriend
        characterPlayAnim('boyfriend', 'hurt', true)
        setProperty('boyfriend.specialAnim', true)
    end
end