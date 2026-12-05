-- custom_notes/distract_note.lua

function onCreate()
    -- Iterate through all notes to find the custom ones
    for i = 0, getProperty('unspawnNotes.length') - 1 do
        if getPropertyFromGroup('unspawnNotes', i, 'noteType') == 'distract_note' then
            setPropertyFromGroup('unspawnNotes', i, 'texture', 'custom_notes/distract_note_assets')
            setPropertyFromGroup('unspawnNotes', i, 'missHealth', 0.25) -- Custom health loss on miss
            
            -- If it's a distraction, we don't want long sustain tails causing issues
            if getPropertyFromGroup('unspawnNotes', i, 'isSustainNote') then
                setPropertyFromGroup('unspawnNotes', i, 'multAlpha', 0.6)
            end
        end
    end
end

-- Create the distraction overlay screen
function onCreatePost()
    makeLuaSprite('distractOverlay', nil, 0, 0)
    makeGraphic('distractOverlay', screenWidth, screenHeight / 2, '0000FF') -- Solid Blue
    setObjectCamera('distractOverlay', 'hud') -- Keeps it locked to the HUD layer
    setProperty('distractOverlay.alpha', 0)
    addLuaSprite('distractOverlay', true) -- Spawn on top of everything
    
    -- Adjust position based on downscroll
    if downscroll then
        setProperty('distractOverlay.y', screenHeight / 2) -- Bottom half
    else
        setProperty('distractOverlay.y', 0) -- Top half
    end
end

-- Triggered when you successfully hit the custom note
function goodNoteHit(id, noteData, noteType, isSustainNote)
    if noteType == 'distract_note' then
        -- Prevent BF's HP from moving on hit
        local currentHealth = getProperty('health')
        setProperty('health', currentHealth) 
        
        -- Force BF to do his pre-attack animation
        characterPlayAnim('boyfriend', 'pre-attack', true)
        setProperty('boyfriend.specialAnim', true) -- Prevent regular singing from overriding it
    end
end

-- Triggered when you miss the custom note
function noteMiss(id, noteData, noteType, isSustainNote)
    if noteType == 'distract_note' then
        -- Cancel any running fade-outs so the 5 seconds resets if you miss multiple
        cancelTimer('fadeDistraction')
        
        -- Instantly make the blue overlay visible
        setProperty('distractOverlay.alpha', 1)
        
        -- Start a 5-second timer to hide it
        runTimer('fadeDistraction', 5)
    end
end

-- Timer callback to hide the overlay after 5 seconds
function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'fadeDistraction' then
        doTweenAlpha('hideDistraction', 'distractOverlay', 0, 0.5, 'linear')
    end
end