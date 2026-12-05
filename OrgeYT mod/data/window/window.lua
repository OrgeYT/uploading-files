--===========================================--
--  WINDOW + MIRRORED HUD + SINGING TITLE 💀
--===========================================--

local defaultX = 0
local defaultY = 0

local noteStrength = 40

function onCreate()
    runHaxeCode([[
        import lime.app.Application;

        game.variables.set("winX", Application.current.window.x);
        game.variables.set("winY", Application.current.window.y);

        Application.current.window.title = "Friday Night Funkin': Psych Engine";
    ]])

    defaultX = getVar("winX")
    defaultY = getVar("winY")
end

--========================
-- OPPONENT NOTES
--========================
function opponentNoteHit(id, direction, noteType, isSustainNote)
    if isSustainNote then return end

    local hitX = 0
    local hitY = 0

    local title = "Friday Night Funkin': Psych Engine"

    -- LEFT
    if direction == 0 then
        hitX = -noteStrength
        title = "(<o<)"
    end

    -- DOWN
    if direction == 1 then
        hitY = noteStrength
        title = "(vov)"
    end

    -- UP
    if direction == 2 then
        hitY = -noteStrength
        title = "(^o^)"
    end

    -- RIGHT
    if direction == 3 then
        hitX = noteStrength
        title = "(>o>)"
    end

    moveStuff(hitX, hitY, title)
end

--========================
-- MOVE WINDOW + HUD
--========================
function moveStuff(hitX, hitY, title)

    local finalX = defaultX + hitX
    local finalY = defaultY + hitY

    runHaxeCode([[
        import lime.app.Application;
        import flixel.tweens.FlxTween;
        import flixel.tweens.FlxEase;

        var window = Application.current.window;

        FlxTween.cancelTweensOf(window);

        window.title = "]] .. title .. [[";

        window.x = ]] .. finalX .. [[;
        window.y = ]] .. finalY .. [[;

        FlxTween.tween(window, {
            x: ]] .. defaultX .. [[,
            y: ]] .. defaultY .. [[
        }, 0.18, {
            ease: FlxEase.quadOut
        });
    ]])

    -- HUD mirrored movement
    setProperty("camHUD.x", -hitX)
    setProperty("camHUD.y", -hitY)

    doTweenX("hudBackX", "camHUD", 0, 0.18, "quadOut")
    doTweenY("hudBackY", "camHUD", 0, 0.18, "quadOut")

    -- Return title back to normal after a short delay
    runTimer("resetTitle", 0.2)
end

function onTimerCompleted(tag)
    if tag == "resetTitle" then
        runHaxeCode([[
            import lime.app.Application;

            Application.current.window.title = "Friday Night Funkin': Psych Engine";
        ]])
    end
end

function onDestroy()
    runHaxeCode([[
        import lime.app.Application;

        Application.current.window.x = ]] .. defaultX .. [[;
        Application.current.window.y = ]] .. defaultY .. [[;

        Application.current.window.title = "Friday Night Funkin': Psych Engine";
    ]])

    setProperty("camHUD.x", 0)
    setProperty("camHUD.y", 0)
end