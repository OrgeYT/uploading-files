-- countdownMove.lua

function onCreate()
    -- Create Left Bar (280px wide, starts hidden at -280)
    makeLuaSprite('leftBar', '', -280, 0)
    makeGraphic('leftBar', 280, 720, '000000')
    setObjectCamera('leftBar', 'camHUD')
    addLuaSprite('leftBar', false)

    -- Create Right Bar (280px wide, starts hidden at 1280)
    makeLuaSprite('rightBar', 1280, 0)
    makeGraphic('rightBar', 280, 720, '000000')
    setObjectCamera('rightBar', 'camHUD')
    addLuaSprite('rightBar', false)
end

function onCountdownTick(counter)
    if counter == 0 then
        -- Move Player Strums to center
        for i = 4, 7 do
            noteTweenX('playerMove' .. i, i, 412 + ((i - 4) * 112), 1.5, 'quartOut')
        end

        -- Move Opponent Strums off screen
        for i = 0, 3 do
            noteTweenX('oppMove' .. i, i, -500, 1.5, 'quartOut')
        end

        -- Slide Bars In
        -- Left bar moves from -280 to 0
        doTweenX('bar1', 'leftBar', 0, 1.5, 'quartOut')
        -- Right bar moves from 1280 to 1000 (leaves exactly 720px in the middle)
        doTweenX('bar2', 'rightBar', 1000, 1.5, 'quartOut')
    end
end