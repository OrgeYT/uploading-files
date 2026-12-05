local shaderMode = 0
local pulseValue = 0

function onCreatePost()

    initLuaShader("SmoothWaveShader")
    initLuaShader("CloneShader")
    initLuaShader("PulseShader")
    initLuaShader("LavaShader")
    initLuaShader("TrippyMeltShader")
    initLuaShader("OldScrollShader")
    -- Initialize the 3 new shaders
    initLuaShader("SmoothShader")
    initLuaShader("PixelateShader")
    initLuaShader("HeavenShader")

    makeLuaSprite("shaderSprite")
    makeGraphic("shaderSprite", screenWidth, screenHeight)

    updateShader()
    
    debugPrint("Press '6' to toggle Shaders!")
end

function onUpdate(elapsed)

    -- Detect 6 key (Haxe input)
    runHaxeCode([[
        if (FlxG.keys.justPressed.SIX)
        {
            game.callOnLuas("toggleShader", []);
        }
    ]])

    -- Update iTime for shaders that require animation (Wave, Lava, Trippy Melt, Old Scroll, and Heaven)
    if shaderMode == 1 or shaderMode == 4 or shaderMode == 5 or shaderMode == 6 or shaderMode == 9 then
        setShaderFloat("shaderSprite", "iTime", os.clock())
    end

    -- Pulse beat effect
    if shaderMode == 3 then

        pulseValue = pulseValue - (elapsed * 2)
        if pulseValue < 0 then pulseValue = 0 end

        setShaderFloat("shaderSprite", "pulse", pulseValue)
    end
end

function onBeatHit()
    if shaderMode == 3 then
        pulseValue = 0.08
    end
end

function toggleShader()

    shaderMode = shaderMode + 1
    -- Increased max limit to 9 to account for all additions
    if shaderMode > 9 then shaderMode = 0 end

    updateShader()
end

function updateShader()

    -- Clear filters first
    runHaxeCode([[
        game.camGame.filters = [];
        game.camHUD.filters = [];
    ]])

    -------------------------------------------------
    -- OFF (Mode 0)
    -------------------------------------------------
    if shaderMode == 0 then
        debugPrint("Shaders Off")
    end

    -------------------------------------------------
    -- WAVE (Mode 1)
    -------------------------------------------------
    if shaderMode == 1 then

        setSpriteShader("shaderSprite", "SmoothWaveShader")

        setShaderFloat("shaderSprite", "strength", 0.01)
        setShaderFloat("shaderSprite", "speed", 2.0)
        setShaderFloat("shaderSprite", "zoom", 15.0)

        runHaxeCode([[
            var shader = game.getLuaObject("shaderSprite").shader;
            game.camGame.filters = [new ShaderFilter(shader)];
            game.camHUD.filters = [new ShaderFilter(shader)];
        ]])

        debugPrint("Wave Shader")
    end

    -------------------------------------------------
    -- CLONE (Mode 2)
    -------------------------------------------------
    if shaderMode == 2 then

        setSpriteShader("shaderSprite", "CloneShader")

        setShaderFloat("shaderSprite", "intensity", 0.01)

        runHaxeCode([[
            var shader = game.getLuaObject("shaderSprite").shader;
            game.camGame.filters = [new ShaderFilter(shader)];
            game.camHUD.filters = [new ShaderFilter(shader)];
        ]])

        debugPrint("Clone Shader")
    end

    -------------------------------------------------
    -- PULSE (Mode 3)
    -------------------------------------------------
    if shaderMode == 3 then

        setSpriteShader("shaderSprite", "PulseShader")

        setShaderFloat("shaderSprite", "pulse", 0)

        runHaxeCode([[
            var shader = game.getLuaObject("shaderSprite").shader;
            game.camGame.filters = [new ShaderFilter(shader)];
            game.camHUD.filters = [new ShaderFilter(shader)];
        ]])

        debugPrint("Pulse Shader")
    end

    -------------------------------------------------
    -- LAVA (Mode 4)
    -------------------------------------------------
    if shaderMode == 4 then

        setSpriteShader("shaderSprite", "LavaShader")

        runHaxeCode([[
            var shader = game.getLuaObject("shaderSprite").shader;
            game.camGame.filters = [new ShaderFilter(shader)];
            game.camHUD.filters = [new ShaderFilter(shader)];
        ]])

        debugPrint("Lava Shader")
    end

    -------------------------------------------------
    -- TRIPPY MELT (Mode 5)
    -------------------------------------------------
    if shaderMode == 5 then

        setSpriteShader("shaderSprite", "TrippyMeltShader")

        runHaxeCode([[
            var shader = game.getLuaObject("shaderSprite").shader;
            game.camGame.filters = [new ShaderFilter(shader)];
            game.camHUD.filters = [new ShaderFilter(shader)];
        ]])

        debugPrint("Trippy Melt Shader")
    end

    -------------------------------------------------
    -- OLD SCROLL (Mode 6)
    -------------------------------------------------
    if shaderMode == 6 then

        setSpriteShader("shaderSprite", "OldScrollShader")

        runHaxeCode([[
            var shader = game.getLuaObject("shaderSprite").shader;
            game.camGame.filters = [new ShaderFilter(shader)];
            game.camHUD.filters = [new ShaderFilter(shader)];
        ]])

        debugPrint("Old Scroll Shader")
    end

    -------------------------------------------------
    -- SMOOTH (Mode 7)
    -------------------------------------------------
    if shaderMode == 7 then

        setSpriteShader("shaderSprite", "SmoothShader")

        runHaxeCode([[
            var shader = game.getLuaObject("shaderSprite").shader;
            game.camGame.filters = [new ShaderFilter(shader)];
            game.camHUD.filters = [new ShaderFilter(shader)];
        ]])

        debugPrint("Smooth Shader")
    end

    -------------------------------------------------
    -- PIXELATE (Mode 8)
    -------------------------------------------------
    if shaderMode == 8 then

        setSpriteShader("shaderSprite", "PixelateShader")

        runHaxeCode([[
            var shader = game.getLuaObject("shaderSprite").shader;
            game.camGame.filters = [new ShaderFilter(shader)];
            game.camHUD.filters = [new ShaderFilter(shader)];
        ]])

        debugPrint("Pixelate Shader")
    end

    -------------------------------------------------
    -- HEAVEN (Mode 9)
    -------------------------------------------------
    if shaderMode == 9 then

        setSpriteShader("shaderSprite", "HeavenShader")

        runHaxeCode([[
            var shader = game.getLuaObject("shaderSprite").shader;
            game.camGame.filters = [new ShaderFilter(shader)];
            game.camHUD.filters = [new ShaderFilter(shader)];
        ]])

        debugPrint("Heaven Shader")
    end
end