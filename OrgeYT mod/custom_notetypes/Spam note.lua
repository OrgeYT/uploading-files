-- Custom Note Type: Spam Note
-- Behavior: If you hold down the arrow key, this note hits automatically when it touches the strumline.
-- Restriction: Only affects player notes.

local keys = {'left', 'down', 'up', 'right'}

function onCreate()
    -- Left empty so Psych Engine defaults to standard arrow textures.
end

function onUpdatePost(elapsed)
    -- Loop backwards through all active notes on screen
    for i = getProperty('notes.length') - 1, 0, -1 do
        if getPropertyFromGroup('notes', i, 'noteType') == 'Spam note' then
            local noteData = getPropertyFromGroup('notes', i, 'noteData')
            local wasGoodHit = getPropertyFromGroup('notes', i, 'wasGoodHit')
            local mustPress = getPropertyFromGroup('notes', i, 'mustPress') -- Check if it's the player's note
            
            -- Only proceed if the player is holding the key, the note hasn't been hit, and it IS a player note
            if mustPress and keyPressed(keys[noteData + 1]) and not wasGoodHit then
                local strumTime = getPropertyFromGroup('notes', i, 'strumTime')
                local songPos = getSongPosition()
                
                -- Trigger the hit right as the note touches or crosses the strum line
                if songPos >= (strumTime - 15) then 
                    runHaxeCode('var daNote = game.notes.members[' .. i .. ']; if (daNote != null) { game.goodNoteHit(daNote); }')
                end
            end
        end
    end
end