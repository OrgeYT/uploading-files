-- SETTINGS
------------------------------------------------------------
local waveAmplitudeX = 50
local waveAmplitudeY = 30
local waveSpeed = 4
local waving = false
local waveTimer = 0
local titleTimer = 0
local titleInterval = 0.35
local orbitX = 20
local orbitY = 12
local defaultStrumX = {}
local defaultStrumY = {}
local roastMessages = {
    "Caught Cheating",
    "Skill Issue Detected",
    "Botplay User Spotted",
    "Debug Mode Warrior",
    "Try Clicking The Notes",
    "Imagine Needing Help",
    "Certified Input Baby",
    "Not Built For Rhythm"
}
local symbols = {"#", "$", "%", "&", "@", "!", "?", "+", "*"}
local function pick(list) return list[math.random(#list)] end

-- WINDOW SIZE LOCK (normal play)
local Width = 1520
local Height = 880

-- ENTITY01
local entityStartTime = 125.4   -- 2:05.40
local entityPlaying = false
local entitySoundTimer = 0
local entitySoundLength = 2.0   -- 2 seconds
local shakeTimer = 0
local shakeIntensity = 80

-- RESIZE PULSE
local baseWidth = 1520
local baseHeight = 880
local resizeAmplitudeW = 180
local resizeAmplitudeH = 120
local resizeSpeed = 18
------------------------------------------------------------
-- Disable practice mode
------------------------------------------------------------
function onCreate()
    practiceMode = false
end
------------------------------------------------------------
-- Lock window size at start
------------------------------------------------------------
function onSongStart()
    for i = 0,7 do
        defaultStrumX[i] = getPropertyFromGroup("strumLineNotes", i, "x")
        defaultStrumY[i] = getPropertyFromGroup("strumLineNotes", i, "y")
    end

    runHaxeCode(string.format([[ 
        import flixel.FlxG;
        var win = FlxG.stage.application.window;
        win.resizable = false;
        win.width = %d;
        win.height = %d;
    ]], Width, Height))
end
------------------------------------------------------------
-- Disable botplay/pause after GO!
------------------------------------------------------------
function onCountdownTick(tick)
    if tick == 3 then
        waving = true
        waveTimer = 0
        
        if botPlay then
            botPlay = false
            setProperty('cpuControlled', false)
            debugPrint("Botplay turned off. Skill issue :skull:")
        end
        setProperty("canPause", false)
    end
end
------------------------------------------------------------
-- Enforce size (only outside Entity01)
------------------------------------------------------------
function onUpdatePost(elapsed)
    if entityPlaying then return end

    runHaxeCode(string.format([[ 
        import flixel.FlxG;
        var win = FlxG.stage.application.window;
        if (win.width != %d || win.height != %d) {
            win.width = %d;
            win.height = %d;
            win.resizable = false;
        }
    ]], Width, Height, Width, Height))
end
------------------------------------------------------------
-- Main Update Loop
------------------------------------------------------------
function onUpdate(elapsed)
    local songTime = getSongPosition() / 1000
    
    -- START ENTITY01
    if not entityPlaying and songTime >= entityStartTime then
        entityPlaying = true
        shakeTimer = 0
        entitySoundTimer = 0  -- start timer
        
        -- PLAY SOUND
        runHaxeCode([[
            var snd = FlxG.sound.play(Paths.sound('Entity01'), 1.0);
            lua_Sound = snd;
            if (lua_Sound != null) {
                lua_Sound.rate = 0.1;
            }
        ]])
        
        -- SET TITLE
        runHaxeCode([[
            import flixel.FlxG;
            FlxG.stage.application.window.title = "I'LL COME BACK STRONGER!";
        ]])
        
        -- SLOW MAIN SONG
        setProperty('songSpeed', 0.1)
    end
    
    -- ENTITY01: SHAKE + RESIZE + SLOW-MO
    if entityPlaying then
        shakeTimer = shakeTimer + elapsed * resizeSpeed
        entitySoundTimer = entitySoundTimer + elapsed
        
        -- SHAKE
        local shakeX = (math.sin(shakeTimer) * shakeIntensity) + (math.random() - 0.5) * shakeIntensity * 0.5
        local shakeY = (math.cos(shakeTimer * 1.3) * shakeIntensity) + (math.random() - 0.5) * shakeIntensity * 0.5
        
        -- PULSING SIZE
        local pulseW = baseWidth + math.sin(shakeTimer * 1.7) * resizeAmplitudeW
        local pulseH = baseHeight + math.cos(shakeTimer * 1.5) * resizeAmplitudeH
        pulseW = math.max(1000, math.min(1900, pulseW))
        pulseH = math.max(600, math.min(1100, pulseH))
        
        -- APPLY SHAKE + RESIZE
        runHaxeCode(string.format([[
            import flixel.FlxG;
            var win = FlxG.stage.application.window;
            var sw = win.display.currentMode.width;
            var sh = win.display.currentMode.height;
            var gw = FlxG.width;
            var gh = FlxG.height;
            var centerX = (sw / 2) - (gw / 2);
            var centerY = (sh / 2) - (gh / 2);
            win.x = Std.int(centerX + %f);
            win.y = Std.int(centerY + %f);
            win.width = Std.int(%f);
            win.height = Std.int(%f);
            win.resizable = true;
        ]], shakeX, shakeY, pulseW, pulseH))
        
        -- CHECK IF ENTITY DURATION ENDED
        if entitySoundTimer >= entitySoundLength then
            entityPlaying = false
            waving = false
            
            -- RESTORE MAIN SONG SPEED
            setProperty('songSpeed', 1.0)
            
            -- RESET WINDOW + TITLE
            runHaxeCode([[
                import flixel.FlxG;
                var win = FlxG.stage.application.window;
                var sw = win.display.currentMode.width;
                var sh = win.display.currentMode.height;
                var gw = FlxG.width;
                var gh = FlxG.height;
                win.x = Std.int((sw / 2) - (gw / 2));
                win.y = Std.int((sh / 2) - (gh / 2));
                FlxG.stage.application.window.title = "Friday Night Funkin': Psych Engine";
            ]])
            return
        end
        
        return  -- skip other effects while Entity01 plays
    end
    
    -- =============================
    -- NORMAL CHAOS: always active
    -- =============================
    if songTime < 48.0 then
        waveTimer = waveTimer + elapsed * waveSpeed

        local offsetX = math.sin(waveTimer) * waveAmplitudeX
        local offsetY = math.sin(waveTimer + 1.0) * waveAmplitudeY
        runHaxeCode(string.format([[
            import flixel.FlxG;
            var win = FlxG.stage.application.window;
            var sw = win.display.currentMode.width;
            var sh = win.display.currentMode.height;
            var gw = FlxG.width;
            var gh = FlxG.height;
            var centerX = (sw / 2) - (gw / 2);
            var centerY = (sh / 2) - (gh / 2);
            win.x = Std.int(centerX + %f);
            win.y = Std.int(centerY + %f);
        ]], offsetX, offsetY))

        for i = 0,7 do
            local angle = waveTimer * 1.2 + i * 0.5
            local ox = math.sin(angle) * orbitX
            local oy = math.cos(angle) * orbitY
            setPropertyFromGroup("strumLineNotes", i, "x", defaultStrumX[i] + ox)
            setPropertyFromGroup("strumLineNotes", i, "y", defaultStrumY[i] + oy)
        end
    end

    -- =============================
    -- EXTRA CHAOS: starts at 0:48
    -- =============================
    if songTime >= 48.0 and songTime < 86.4 then
        waveTimer = waveTimer + elapsed * waveSpeed

        local offsetX = math.sin(waveTimer) * waveAmplitudeX
        local offsetY = math.sin(waveTimer + 1.0) * waveAmplitudeY
        runHaxeCode(string.format([[
            import flixel.FlxG;
            var win = FlxG.stage.application.window;
            var sw = win.display.currentMode.width;
            var sh = win.display.currentMode.height;
            var gw = FlxG.width;
            var gh = FlxG.height;
            var centerX = (sw / 2) - (gw / 2);
            var centerY = (sh / 2) - (gh / 2);
            win.x = Std.int(centerX + %f);
            win.y = Std.int(centerY + %f);
        ]], offsetX, offsetY))

        for i = 0,7 do
            local angle = waveTimer * 1.4 + i * 0.8
            local ox = math.sin(angle) * orbitX + (math.random() - 0.5) * 4
            local oy = math.cos(angle) * orbitY + (math.random() - 0.5) * 4
            setPropertyFromGroup("strumLineNotes", i, "x", defaultStrumX[i] + ox)
            setPropertyFromGroup("strumLineNotes", i, "y", defaultStrumY[i] + oy)

            -- Pulse
            local scalePulse = 0.1 * math.sin(waveTimer * 2 + i)
            setPropertyFromGroup("strumLineNotes", i, "scale.x", 1 + scalePulse)
            setPropertyFromGroup("strumLineNotes", i, "scale.y", 1 + scalePulse)
        end
    end

    -- =============================
    -- INSANE CHAOS: starts at 86.4
    -- =============================
    if songTime >= 86.4 then
        waveAmplitudeX = 120
        waveAmplitudeY = 75
        waveSpeed = 10
        orbitX = 40
        orbitY = 25
        waveTimer = waveTimer + elapsed * waveSpeed

        local offsetX = math.sin(waveTimer) * waveAmplitudeX
        local offsetY = math.sin(waveTimer + 1.0) * waveAmplitudeY
        runHaxeCode(string.format([[
            import flixel.FlxG;
            var win = FlxG.stage.application.window;
            var sw = win.display.currentMode.width;
            var sh = win.display.currentMode.height;
            var gw = FlxG.width;
            var gh = FlxG.height;
            var centerX = (sw / 2) - (gw / 2);
            var centerY = (sh / 2) - (gh / 2);
            win.x = Std.int(centerX + %f);
            win.y = Std.int(centerY + %f);
        ]], offsetX, offsetY))

        for i = 0,7 do
            local angle = waveTimer * 1.6 + i
            local ox = math.sin(angle) * orbitX + (math.random() - 0.5) * 6
            local oy = math.cos(angle) * orbitY + (math.random() - 0.5) * 6
            setPropertyFromGroup("strumLineNotes", i, "x", defaultStrumX[i] + ox)
            setPropertyFromGroup("strumLineNotes", i, "y", defaultStrumY[i] + oy)

            -- Pulse bigger
            local scalePulse = 0.15 * math.sin(waveTimer * 3 + i)
            setPropertyFromGroup("strumLineNotes", i, "scale.x", 1 + scalePulse)
            setPropertyFromGroup("strumLineNotes", i, "scale.y", 1 + scalePulse)
        end
    end

    -- Window title chaos (all tiers)
    titleTimer = titleTimer + elapsed
    if titleTimer >= titleInterval then
        titleTimer = 0
        local s1 = pick(symbols)
        local s2 = pick(symbols)
        local s3 = pick(symbols)
        local msg = pick(roastMessages)
        local finalTitle = string.format("%s%s%s %s %s%s%s", s1,s2,s3,msg,s3,s2,s1)
        runHaxeCode(string.format([[
            import flixel.FlxG;
            FlxG.stage.application.window.title = "%s";
        ]], finalTitle))
    end
end
------------------------------------------------------------
-- GAME OVER
------------------------------------------------------------
function onGameOver()
    runHaxeCode([[
        import flixel.FlxG;
        FlxG.stage.application.window.title = "L BOZO HAHA";
    ]])
end
------------------------------------------------------------
-- SONG END: Full Reset
------------------------------------------------------------
function onEndSong()
    -- Stop Entity01 if still playing
    entityPlaying = false
    
    -- FULL RESET
    runHaxeCode([[
        import flixel.FlxG;
        var win = FlxG.stage.application.window;
        win.resizable = true;
        FlxG.stage.application.window.title = "Friday Night Funkin': Psych Engine";
        var sw = win.display.currentMode.width;
        var sh = win.display.currentMode.height;
        var gw = FlxG.width;
        var gh = FlxG.height;
        win.x = Std.int((sw / 2) - (gw / 2));
        win.y = Std.int((sh / 2) - (gh / 2));
    ]])
    
    -- Ensure normal speed
    setProperty('songSpeed', 1.0)
end
