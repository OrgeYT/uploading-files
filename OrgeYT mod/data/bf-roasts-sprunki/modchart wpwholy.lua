-- =====================================================================
-- Custom Modchart Script (Infinity Window & Flashbang)
-- =====================================================================

local phase = 0
local dancingBeat = false
local sideToSide = false
local waveAround = false
local windowDance = false 
local infinityMode = false -- NEW: Flag for infinity movement

-- Base Positions
local defaultOpponentX = {92, 204, 316, 428}
local centerPlayerX = {416, 528, 640, 752}
local originalDownscroll = false

function onCreatePost()
    originalDownscroll = getPropertyFromClass('ClientPrefs', 'downScroll') or getPropertyFromClass('backend.ClientPrefs', 'data.downScroll')
    setPropertyFromClass('ClientPrefs', 'downScroll', false)
    
    for i = 0, 7 do
        setPropertyFromGroup('strumLineNotes', i, 'y', 50)
    end

    runHaxeCode([[
        import openfl.Lib;
        game.variables.set('defaultWindowX', Lib.application.window.x);
        game.variables.set('defaultWindowY', Lib.application.window.y);
    ]])
end

function onUpdate(elapsed)
    local songPos = getSongPosition()
    local timeSec = songPos / 1000
    local currentBeat = (songPos / 1000) * (curBpm / 60)

    -- EVENT 1: 0:11.09
    if timeSec >= 11.09 and phase == 0 then
        phase = 1
        for i = 0, 3 do noteTweenX('oppPush'..i, i, -200, 1.5, 'cubeInOut') end
        for i = 4, 7 do noteTweenX('playCenter'..i, i, centerPlayerX[i - 3], 1.5, 'cubeInOut') end
    end

    -- EVENT 2: 0:14.22 - Start dancing and initial side-to-side window sway
    if timeSec >= 14.22 and phase == 1 then
        phase = 2
        dancingBeat = true
        windowDance = true
    end

    -- EVENT 3: 0:16.00
    if timeSec >= 16.00 and phase == 2 then
        phase = 3
        for i = 4, 7 do
            noteTweenY('playDownY'..i, i, 570, 0.75, 'cubeInOut')
            noteTweenDirection('playDownDir'..i, i, -90, 0.75, 'cubeInOut') 
        end
    end

    -- EVENT 4: 0:19.33
    if timeSec >= 19.33 and phase == 3 then
        phase = 4
        for i = 4, 7 do
            noteTweenY('playUpY'..i, i, 50, 0.75, 'cubeInOut')
            noteTweenDirection('playUpDir'..i, i, 90, 0.75, 'cubeInOut') 
        end
    end

    -- EVENT 5: 0:21.33
    if timeSec >= 21.33 and phase == 4 then
        phase = 5
        sideToSide = true
    end

    -- EVENT 6: 0:24.88 - INFINITY WINDOW MOTION
    if timeSec >= 24.88 and phase == 5 then
        phase = 6
        waveAround = true
        windowDance = false -- Turn off basic sway
        infinityMode = true -- Turn on infinity path
    end

    -- EVENT 7: 0:28.44 - FLASHBANG & RESET
    if timeSec >= 28.44 and phase == 6 then
        phase = 7
        dancingBeat = false
        sideToSide = false
        waveAround = false
        infinityMode = false

        -- Create Flashbang
        makeLuaSprite('flash', '', 0, 0)
        makeGraphic('flash', 3000, 3000, 'FFFFFF')
        setObjectCamera('flash', 'other')
        addLuaSprite('flash', true)
        doTweenAlpha('flashFade', 'flash', 0, 0.5, 'linear')

        runHaxeCode([[
            import openfl.Lib;
            Lib.application.window.x = Std.int(game.variables.get('defaultWindowX'));
            Lib.application.window.y = Std.int(game.variables.get('defaultWindowY'));
        ]])

        for i = 4, 7 do
            noteTweenX('playGone'..i, i, 1500, 1, 'cubeInOut')
        end
        for i = 0, 3 do
            noteTweenX('oppBack'..i, i, defaultOpponentX[i + 1], 1.2, 'cubeInOut')
        end
    end

    -- Continuous Animations
    if dancingBeat or sideToSide or waveAround then
        for i = 4, 7 do
            local baseX = centerPlayerX[i - 3]
            local baseY = (phase == 3) and 570 or 50
            local offsetX = 0
            local offsetY = 0
            if dancingBeat then
                local pulse = math.abs(math.sin((currentBeat * math.pi) + (i * 0.75)))
                offsetY = offsetY + (phase == 3 and (pulse * 40) or -(pulse * 40))
            end
            if sideToSide then offsetX = offsetX + (math.sin((timeSec * 3.0) + (i * 1.2)) * 50) end
            if waveAround then
                offsetX = offsetX + (math.cos((timeSec * 4.5) + (i * 0.8)) * 60)
                offsetY = offsetY + (math.sin((timeSec * 3.5) + (i * 0.8)) * 45)
            end
            if phase < 7 then
                setPropertyFromGroup('strumLineNotes', i, 'x', baseX + offsetX)
                setPropertyFromGroup('strumLineNotes', i, 'y', baseY + offsetY)
            end
        end
    end

    -- Window Movement Logic
    if windowDance then
        local offset = math.floor(math.sin(timeSec * 3.5) * 80)
        runHaxeCode([[
            import openfl.Lib;
            Lib.application.window.x = Std.int(game.variables.get('defaultWindowX') + ]] .. offset .. [[);
        ]])
    elseif infinityMode then
        local t = timeSec * 3 -- Speed of the spin
        local scale = 100 -- Size of the infinity symbol
        local den = 1 + math.pow(math.sin(t), 2)
        local infX = (scale * math.cos(t)) / den
        local infY = (scale * math.sin(t) * math.cos(t)) / den
        runHaxeCode([[
            import openfl.Lib;
            Lib.application.window.x = Std.int(game.variables.get('defaultWindowX') + ]] .. infX .. [[);
            Lib.application.window.y = Std.int(game.variables.get('defaultWindowY') + ]] .. infY .. [[);
        ]])
    end
end