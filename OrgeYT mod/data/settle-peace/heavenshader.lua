local shaderName = "heaven_shader"
local bfY = 0
local dadY = 0
local floatTimer = 0
local beatPulse = 0.0

local triggeredEndFade = false

function onCreatePost()
    bfY = getProperty('boyfriend.y')
    dadY = getProperty('dad.y')

    initLuaShader(shaderName)

    runHaxeCode([[
        var shader0 = game.createRuntimeShader(']]..shaderName..[[');
        game.camGame.setFilters([new openfl.filters.ShaderFilter(shader0)]);
        game.variables.set('heavenShader', shader0);
    ]])

    -- 2. TOTAL BLACKOUT OVERLAY (Swapped to camOther)
    makeLuaSprite('heavenBlackout', '', -200, -200)
    makeGraphic('heavenBlackout', screenWidth + 400, screenHeight + 400, '000000')
    
    -- 'other' sits entirely above camGame and camHUD, blanketing everything
    setObjectCamera('heavenBlackout', 'other') 
    addLuaSprite('heavenBlackout', true)      
    
    setProperty('heavenBlackout.alpha', 1.0)
end

function onSongStart()
    -- Smoothly fade out the blackness over exactly 30 seconds
    doTweenAlpha('heavenIntroFade', 'heavenBlackout', 0.0, 30.0, 'linear')
end

function onBeatHit()
    if curBeat % 2 == 0 then
        beatPulse = 0.45 
        triggerEvent('Add Camera Zoom', 0.04, 0.03)
    end
end

function onUpdate(elapsed)
    floatTimer = floatTimer + elapsed

    -- 1. FLOATING & ROTATION
    local dadFloat = math.sin(floatTimer * 1.5) * 30 
    local bfFloat = math.cos(floatTimer * 2.2) * 12 
    local bfRotation = math.sin(floatTimer * 1.8) * 5

    setProperty('dad.y', dadY + dadFloat)
    setProperty('boyfriend.y', bfY + bfFloat)
    setProperty('boyfriend.angle', bfRotation)

    -- 2. SHADER PULSE LERP
    if beatPulse > 0 then
        beatPulse = beatPulse - (elapsed * 2.5)
        if beatPulse < 0 then beatPulse = 0 end
    end

    -- 3. TIMED OUTRO BLACKOUT (3:33.81 -> 4:00)
    if not triggeredEndFade and getPropertyFromClass('backend.Conductor', 'songPosition') >= 213810 then
        triggeredEndFade = true
        doTweenAlpha('heavenOutroFade', 'heavenBlackout', 1.0, 26.19, 'linear')
    end

    -- 4. ENGINE SHADER UPDATE
    runHaxeCode([[
        var shader = game.variables.get('heavenShader');
        if(shader != null) {
            shader.setFloat('iTime', Conductor.songPosition / 1000.0);
            shader.setFloat('uPulse', ]]..beatPulse..[[);
        }
    ]])
end