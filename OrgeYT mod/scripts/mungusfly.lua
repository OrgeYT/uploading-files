-- ==========================================
-- SETTINGS - Adjust these to change flight
-- ==========================================
local flyHeight = 500      -- How high to fly (higher = further up)
local bobIntensity = 30    -- How far the up/down bobbing goes
local bobSpeed = 3.0       -- How fast the bobbing is
local tiltIntensity = 5    -- How much the character tilts while hovering (0 to disable)
local transitionSpeed = 0.7 -- How many seconds it takes to lift off/land

-- ==========================================
-- INTERNAL VARIABLES
-- ==========================================
local stageGroundY = 0
local isFlying = false
local initialized = false

function onUpdate(elapsed)
    -- Capture the ground position only once
    if not initialized and getProperty('boyfriend.y') ~= 0 then
        stageGroundY = getProperty('boyfriend.y')
        initialized = true
    end

    if boyfriendName == 'mungus-parasite-player' then
        if not isFlying then
            isFlying = true
            cancelTween('mungusLand')
            doTweenY('mungusRise', 'boyfriend', stageGroundY - flyHeight, transitionSpeed, 'quadOut')
        end
        
        -- Flying Logic
        local songPos = getSongPosition() / 1000 -- Convert to seconds for easier math
        local bobbing = math.sin(songPos * bobSpeed) * bobIntensity
        
        -- Apply the bobbing
        setProperty('boyfriend.y', (stageGroundY - flyHeight) + bobbing)
        
        -- Apply a slight tilt (optional "juicy" effect)
        if tiltIntensity ~= 0 then
            local tilting = math.cos(songPos * (bobSpeed * 0.8)) * tiltIntensity
            setProperty('boyfriend.angle', tilting)
        end

    else
        -- Landing Logic
        if isFlying then
            isFlying = false
            cancelTween('mungusRise')
            
            -- Reset angle and land
            doTweenAngle('mungusStraighten', 'boyfriend', 0, transitionSpeed, 'quadIn')
            doTweenY('mungusLand', 'boyfriend', stageGroundY, transitionSpeed, 'quadIn')
        end
    end
end

function onTweenCompleted(tag)
    -- Clean up values once the character hits the floor
    if tag == 'mungusLand' then
        setProperty('boyfriend.y', stageGroundY)
        setProperty('boyfriend.angle', 0)
    end
end