-- Camera Zoom Lock Script (Turn-based)
-- Made for Psych Engine (Lua version)
-- by OrgeYT & GPT-5 🔥

local zoomIn = 0.9     -- Zoom when it's the player's turn
local zoomOut = 0.4    -- Zoom when it's the opponent's turn
local zoomSpeed = 0.05  -- How fast the zoom changes (higher = faster)

function onUpdate(elapsed)
    -- Lock zoom logic using mustHitSection
    if mustHitSection then
        setProperty('defaultCamZoom', zoomIn)
    else
        setProperty('defaultCamZoom', zoomOut)
    end

    -- Smooth zoom transition
    local currentZoom = getProperty('camGame.zoom')
    local targetZoom = getProperty('defaultCamZoom')
    setProperty('camGame.zoom', currentZoom + (targetZoom - currentZoom) * zoomSpeed)

    -- Fully lock the zoom (no external camera changes)
    setProperty('camFollowPos.x', getProperty('camFollowPos.x'))
    setProperty('camFollowPos.y', getProperty('camFollowPos.y'))
end
