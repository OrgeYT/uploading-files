-- =====================
-- CONFIG
-- =====================

-- HP drain
local hpDrain = 0.02

-- Normal beat
local normalGameZoom = 0.03
local normalHUDZoom  = 0.02

-- Strong beat
local strongGameZoom = 0.07
local strongHUDZoom  = 0.05

-- HUD flash (soft flashbang)
local flashAlpha = 0.25
local flashFadeTime = 0.35

-- Current beat values
local currentGameZoom = normalGameZoom
local currentHUDZoom  = normalHUDZoom
local strongBeatActive = false

-- HUD fade timing
local fadeEndTime = 4.80

-- =====================
-- HUD INTRO + FLASH
-- =====================

function onCreatePost()
    -- Hide HUD instantly
    setProperty('camHUD.alpha', 0)

    -- Flash overlay (BEHIND HUD)
    makeLuaSprite('hudFlash', '', 0, 0)
    makeGraphic('hudFlash', screenWidth, screenHeight, 'FFFFFF')
    setObjectCamera('hudFlash', 'hud')
    setProperty('hudFlash.alpha', 0)

    -- false = behind HUD elements
    addLuaSprite('hudFlash', false)
end

function onCountdownStarted()
    setProperty('camHUD.alpha', 0)
end

-- =====================
-- HP DRAIN
-- =====================

function opponentNoteHit(id, direction, noteType, isSustainNote)
    local health = getProperty('health')
    if health > 0.1 then
        setProperty('health', health - hpDrain)
    end
end

-- =====================
-- UPDATE (TIMING LOGIC)
-- =====================

function onUpdate(elapsed)
    local time = getSongPosition() / 1000

    -- HUD fade-in after GO
    if time <= fadeEndTime then
        setProperty('camHUD.alpha', math.min(time / fadeEndTime, 1))
    end

    -- Beat strength switching
    if time >= 57.60 and time < 83.20 then
        strongBeatActive = true
        currentGameZoom = strongGameZoom
        currentHUDZoom  = strongHUDZoom

    elseif time >= 83.20 and time < 134.40 then
        strongBeatActive = false
        currentGameZoom = normalGameZoom
        currentHUDZoom  = normalHUDZoom

    elseif time >= 134.40 and time < 160.00 then
        strongBeatActive = true
        currentGameZoom = strongGameZoom
        currentHUDZoom  = strongHUDZoom

    elseif time >= 160.00 then
        strongBeatActive = false
        currentGameZoom = normalGameZoom
        currentHUDZoom  = normalHUDZoom
    end
end

-- =====================
-- BEAT KICK + FLASH
-- =====================

function onBeatHit()
    if curBeat % 2 == 0 then
        -- Camera kick
        setProperty('camGame.zoom', getProperty('camGame.zoom') + currentGameZoom)
        setProperty('camHUD.zoom', getProperty('camHUD.zoom') + currentHUDZoom)
    end

    -- Flashbang every 8 beats ONLY during strong sections
    if strongBeatActive and curBeat % 8 == 0 then
        setProperty('hudFlash.alpha', flashAlpha)
        doTweenAlpha('hudFlashFade', 'hudFlash', 0, flashFadeTime, 'linear')
    end
end
