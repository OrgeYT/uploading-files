-- Part 2 Script: Swapping, Infinity Paths, and Final Exit
local swapPositions = false
local hudBouncingPart2 = false
local strumsSwapped = false
local infinityPath = false
local groupSpin = false

local groupRotation = 0

function onUpdate(elapsed)
    local songPos = getSongPosition() / 1000

    -- --- SECTION: Swapping Logic (1:58.85 to 3:12.00) ---
    -- Extended to stay on during the infinity pattern
    if songPos >= 118.85 and songPos < 192.00 then
        swapPositions = true
    else
        if swapPositions then
            swapPositions = false
            -- Reset handled in final exit
        end
    end

    -- --- SECTION: 2:17.14 - 2:35.42 (Initial HUD Bounce) ---
    if songPos >= 137.14 and songPos < 155.42 then
        hudBouncingPart2 = true
    elseif songPos < 173.71 then -- Turn off until the second bounce section
        hudBouncingPart2 = false
    end

    -- --- SECTION: 2:35.45 - 3:12.00 (Infinity Symbol Logic) ---
    if songPos >= 155.45 and songPos < 192.00 then
        infinityPath = true
        
        -- Infinity Symbol Math (4-beat cycle)
        local loopSpeed = (songPos * math.pi) / (stepCrochet * 16 / 1000)
        local dashX = math.cos(loopSpeed)
        local dashY = math.sin(2 * loopSpeed) / 2
        
        for i = 0, 7 do
            local isOpponent = (i < 4)
            local group = isOpponent and 'opponentStrums' or 'playerStrums'
            local id = i % 4
            
            -- We get the "Base X" from the swap logic (targetX) 
            -- and add the infinity offset on top
            local currentX = getPropertyFromGroup(group, id, 'x')
            local currentY = getPropertyFromGroup(group, id, 'y')
            
            -- If we aren't currently swapping, we use the default positions + infinity
            -- If we ARE swapping, the noteTweenX handles the base, but we add offset
            -- To prevent jerky movement, we only modify Y here and let tween handle X base
            setPropertyFromGroup(group, id, 'y', _G['default' .. (isOpponent and 'Opponent' or 'Player') .. 'StrumY' .. id] + (dashY * 150))
            
            -- If you want X to also follow infinity during the swap:
            setPropertyFromGroup(group, id, 'x', getPropertyFromGroup(group, id, 'x') + (dashX * 2)) -- Subtle X wobble
            
            if groupSpin then
                setPropertyFromGroup(group, id, 'angle', groupRotation)
            end
        end
    elseif songPos >= 192.00 and infinityPath then
        infinityPath = false
        groupSpin = false
    end

    -- --- SPINNING TOGGLES ---
    if (songPos >= 160.00 and songPos < 164.57) or (songPos >= 169.15 and songPos < 173.71) then
        groupSpin = true
    else
        groupSpin = false
    end

    -- --- HUD BOUNCE (Part 2: 2:53.71 to 3:12.00) ---
    if songPos >= 173.71 and songPos < 192.00 then
        hudBouncingPart2 = true
    end

    -- --- 3:12.00 FINAL BACKFLIP EXIT ---
    if songPos >= 192.00 and songPos < 192.10 then
        swapPositions = false
        hudBouncingPart2 = false
        resetStrumsPart2() -- Snap back before flip
        doTweenAngle('hudBackflip', 'camHUD', 360, 1, 'cubicInOut')
        doTweenY('hudExit', 'camHUD', 1000, 1.2, 'backIn')
    end
end

function onBeatHit()
    -- Swap logic every 2 beats
    if swapPositions and curBeat % 2 == 0 then
        strumsSwapped = not strumsSwapped
        for i = 0, 3 do
            local targetOppX = strumsSwapped and _G['defaultPlayerStrumX'..i] or _G['defaultOpponentStrumX'..i]
            local targetPlrX = strumsSwapped and _G['defaultOpponentStrumX'..i] or _G['defaultPlayerStrumX'..i]
            
            -- Tweens handle the smooth horizontal swap
            noteTweenX('swapOpp'..i, i, targetOppX, 0.5, 'quadInOut')
            noteTweenX('swapPlr'..i, i + 4, targetPlrX, 0.5, 'quadInOut')
        end
    end

    if groupSpin then
        groupRotation = groupRotation + 90
    end

    if hudBouncingPart2 then
        setProperty('camHUD.y', -20)
        doTweenY('hudVBackPart2', 'camHUD', 0, 0.15, 'sineOut')
        
        setProperty('camHUD.scale.x', 1.1)
        setProperty('camHUD.scale.y', 1.1)
        doTweenX('hSXPart2', 'camHUD.scale', 1, 0.2, 'sineOut')
        doTweenY('hSYPart2', 'camHUD.scale', 1, 0.2, 'sineOut')
    end
end

function resetStrumsPart2()
    strumsSwapped = false
    groupRotation = 0
    for i = 0, 7 do
        local isOpponent = (i < 4)
        local id = i % 4
        noteTweenX('backX'..i, i, _G['default' .. (isOpponent and 'Opponent' or 'Player') .. 'StrumX' .. id], 0.5, 'expoOut')
        noteTweenY('backY'..i, i, _G['default' .. (isOpponent and 'Opponent' or 'Player') .. 'StrumY' .. id], 0.5, 'expoOut')
        noteTweenAngle('backA'..i, i, 0, 0.5, 'expoOut')
    end
end