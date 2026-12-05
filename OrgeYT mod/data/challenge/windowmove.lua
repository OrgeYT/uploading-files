-- Array of possible window effects
local windowEffects = {
    'moveOnNote',      -- 1
    'moveLeftRight',   -- 2
    'moveUpDown',      -- 3
    'moveBoth',        -- 4
    'teleport',        -- 5
    'smallRandom',     -- 6
    'bigRandom'        -- 7
}

-- Variables to track state
local currentEffect = ''
local timer = 0
local effectDuration = 30 -- 30 beats duration
local isEffectActive = false

function onCreate()
    -- Initialize window position
    setPropertyFromClass('openfl.Lib', 'application.window.x', 300)
    setPropertyFromClass('openfl.Lib', 'application.window.y', 200)
end

function onSongStart()
    -- Trigger first random effect after countdown
    runTimer('initialEffect', crochet / 1000 * 4) -- Wait for 4 beats (countdown)
end

function onTimerCompleted(tag)
    if tag == 'initialEffect' then
        chooseRandomEffect()
    elseif tag == 'effectTimer' then
        chooseRandomEffect()
    end
end

function onBeatHit()
    -- Update timer
    if isEffectActive then
        timer = timer + 1
        if timer >= effectDuration then
            isEffectActive = false
            timer = 0
            runTimer('effectTimer', 0.1) -- Small delay before next effect
        end
    end

    -- Move window on note detection for moveOnNote effect
    if currentEffect == 'moveOnNote' and getProperty('mustHit') then
        local windowX = getPropertyFromClass('openfl.Lib', 'application.window.x')
        setPropertyFromClass('openfl.Lib', 'application.window.x', windowX + math.random(-20, 20))
        setPropertyFromClass('openfl.Lib', 'application.window.y', 200 + math.random(-20, 20))
    end
end

function onUpdate(elapsed)
    -- Handle continuous movement effects
    if isEffectActive then
        local windowX = getPropertyFromClass('openfl.Lib', 'application.window.x')
        local windowY = getPropertyFromClass('openfl.Lib', 'application.window.y')
        
        if currentEffect == 'moveLeftRight' then
            setPropertyFromClass('openfl.Lib', 'application.window.x', windowX + math.sin(getSongPosition() * 0.01) * 5)
        
        elseif currentEffect == 'moveUpDown' then
            setPropertyFromClass('openfl.Lib', 'application.window.y', windowY + math.sin(getSongPosition() * 0.01) * 5)
        
        elseif currentEffect == 'moveBoth' then
            setPropertyFromClass('openfl.Lib', 'application.window.x', windowX + math.sin(getSongPosition() * 0.01) * 5)
            setPropertyFromClass('openfl.Lib', 'application.window.y', windowY + math.cos(getSongPosition() * 0.01) * 5)
        end
    end
end

function onCameraMove(event)
    -- Trigger random effect when camera switches
    if not isEffectActive then
        chooseRandomEffect()
    end
end

function chooseRandomEffect()
    local newEffect = windowEffects[math.random(1, #windowEffects)]
    currentEffect = newEffect
    isEffectActive = true
    timer = 0

    -- Handle effect-specific setup
    if newEffect == 'teleport' then
        setPropertyFromClass('openfl.Lib', 'application.window.x', math.random(0, 1000))
        setPropertyFromClass('openfl.Lib', 'application.window.y', math.random(0, 600))
    
    elseif newEffect == 'smallRandom' then
        setPropertyFromClass('openfl.Lib', 'application.window.width', 640)
        setPropertyFromClass('openfl.Lib', 'application.window.height', 360)
        currentEffect = windowEffects[math.random(1, 4)] -- Choose from movement effects
    
    elseif newEffect == 'bigRandom' then
        setPropertyFromClass('openfl.Lib', 'application.window.width', 1280)
        setPropertyFromClass('openfl.Lib', 'application.window.height', 720)
        currentEffect = windowEffects[math.random(1, 4)] -- Choose from movement effects
    end
end

-- Hook into camera movement (might need adjustment based on Psych Engine version)
function onEvent(name, value1, value2)
    if name == 'Change Character' or name == 'Camera Follow Pos' then
        onCameraMove()
    end
end