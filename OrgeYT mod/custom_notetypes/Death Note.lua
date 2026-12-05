function onCreate()
    -- Loop through all unspawned notes to apply our custom settings
    for i = 0, getProperty('unspawnNotes.length') - 1 do
        if getPropertyFromGroup('unspawnNotes', i, 'noteType') == 'Death Note' then
            
            -- 1. Apply the custom texture
            setPropertyFromGroup('unspawnNotes', i, 'texture', 'custom_notes/death_note_assets')
            
            -- 2. Prevent combo breaking and actual miss penalties
            setPropertyFromGroup('unspawnNotes', i, 'ignoreNote', true)
            
            -- Optional: Prevents BF from doing a sing animation if botplay somehow hits it
            setPropertyFromGroup('unspawnNotes', i, 'noAnimation', true) 
        end
    end
end

-- If the player hits the note
function goodNoteHit(id, noteData, noteType, isSustainNote)
    if noteType == 'Death Note' then
        -- Instant Game Over by draining health well below 0
        setProperty('health', -500)
    end
end

-- If the player misses the note (which is the goal here)
function noteMiss(id, noteData, noteType, isSustainNote)
    if noteType == 'Death Note' then
        
        -- Gain HP (0.1 adds roughly 5% health. Change this value to heal more or less)
        local currentHealth = getProperty('health')
        if currentHealth < 2 then
            setProperty('health', currentHealth + 0.1)
        end
        
        -- Play the 'dodge' animation for Boyfriend
        characterPlayAnim('boyfriend', 'dodge', true)
        setProperty('boyfriend.specialAnim', true)
    end
end