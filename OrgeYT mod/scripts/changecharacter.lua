--===========================================--
-- Character Switcher Menu (Press 9)
-- Scripted by: OrgeYT 😎
--===========================================--

local menuActive = false
local currentCategory = "bf"  -- "bf" or "gf"
local bfIndex = 1
local gfIndex = 1
local C = "Made by Clowfoe"

local bfCharacters = {
    'default', 'Gooey14-player', 'bfnormal', 'bfneon', 'hockey',
    'orgeytnewplayer', 'scratchbf', 'haxeplayer', 'kevin-remakeplayable', 
    'blacklight', 'antbf', 'robloxianbf', 'catto-boi', 'kaktusplayable', 
    'meowl', 'gooeyreimagined', 'noobguy', 'furrytwo-player', 
    'mungus-parasite-player', 'retrobf', 'lowqualitybf', 'cube'
}

local gfCharacters = {
    'default', 'gf', 'whitespeakers', 'blackspeakers', 'yellowspeakers', 'mungusspeakers', 'tripletroublespeakers', 'kapispeakers',
    'bf'
}

local defaultBF = ''
local defaultGF = ''

-- Credits
local credits = {
    default = "Default character",
    ["Gooey14-player"] = "Made by LeGooey on YouTube",
    bfnormal = "Made by Ninjamuffin99",
    bfneon = "Made by OrgeYT",
    hockey = "Made by OrgeYT",
    orgeytnewplayer = "Made by OrgeYT",
    scratchbf = "Made by OrgeYT",
    haxeplayer = "Made by OrgeYT",
    ["kevin-remakeplayable"] = "Made by Losi",
    blacklight = "Spritesheet by OrgeYT Character by Dreamz",
    antbf = "Made by OrgeYT",
    robloxianbf = "Made by OrgeYT",
    ["catto-boi"] = "Sprites made by iguessimok Ported to psych engine by OrgeYT",
    kaktusplayable = "Yeah",
    meowl = "Sprites by Tom Fulp Ported to psych engine by OrgeYT",
    gooeyreimagined = "assets by LeGooey Poses by OrgeYT",
    noobguy = "robloxian noob wow",
    ["furrytwo-player"] = "Sprites are from the mod BFDI 26. BFDI 26 was made by the 26 TEAM",
    ["mungus-parasite-player"] = "From VS Impostor Legacy",
    retrobf = "retro filters applied by OrgeYT",
    lowqualitybf = "reposed by OrgeYT",
    cube = "made by OrgeYT",
    
    -- GF Credits
    gf = "Made by Ninjamuffin99",
    whitespeakers = C,
    ["blackspeakers"] = C,
    ["yellowspeakers"] = C,
    ["mungusspeakers"] = C,
    ["tripletroublespeakers"] = C,
    ["kapispeakers"] = "Made by ZimmyZai",
    ["bf"] = "Made by Ninjamuffin99"
}

local canUseMenu = false

function onCreatePost()
    defaultBF = getProperty('boyfriend.curCharacter')
    defaultGF = getProperty('gf.curCharacter')

    -- Dim background
    makeLuaSprite('dimBG', nil, 0, 0)
    makeGraphic('dimBG', screenWidth, screenHeight, '000000')
    setProperty('dimBG.alpha', 0.5)
    setObjectCamera('dimBG', 'other')
    setProperty('dimBG.visible', false)
    addLuaSprite('dimBG', false)

    -- Category label
    makeLuaText('categoryLabel', 'Boyfriend Skins', 600, 0, 180)
    setTextSize('categoryLabel', 28)
    setTextAlignment('categoryLabel', 'center')
    setObjectCamera('categoryLabel', 'other')
    screenCenter('categoryLabel', 'X')
    setProperty('categoryLabel.visible', false)
    addLuaText('categoryLabel')

    -- Character label
    makeLuaText('charLabel', 'Character: ' .. bfCharacters[bfIndex], 500, 0, 250)
    setTextSize('charLabel', 32)
    setTextAlignment('charLabel', 'center')
    setObjectCamera('charLabel', 'other')
    screenCenter('charLabel', 'X')
    setProperty('charLabel.visible', false)
    addLuaText('charLabel')

    -- Credits text
    makeLuaText('creditText', 'Credit: ' .. credits[bfCharacters[bfIndex]], 800, 0, 320)
    setTextSize('creditText', 22)
    setTextAlignment('creditText', 'center')
    setObjectCamera('creditText', 'other')
    screenCenter('creditText', 'X')
    setProperty('creditText.visible', false)
    addLuaText('creditText')

    -- Arrows
    makeLuaText('arrowLeft', '<', 0, getProperty('charLabel.x') - 80, 250)
    setTextSize('arrowLeft', 60)
    setObjectCamera('arrowLeft', 'other')
    setProperty('arrowLeft.visible', false)
    addLuaText('arrowLeft')

    makeLuaText('arrowRight', '>', 0, getProperty('charLabel.x') + 480, 250)
    setTextSize('arrowRight', 60)
    setObjectCamera('arrowRight', 'other')
    setProperty('arrowRight.visible', false)
    addLuaText('arrowRight')
end

function onCountdownTick(counter)
    if counter == 3 then
        canUseMenu = true
        debugPrint("Press 9 to open character menu")
    end
end

function onUpdatePost(elapsed)
    if keyboardJustPressed('NINE') and canUseMenu then
        if not menuActive then
            openCharacterMenu()
        else
            closeCharacterMenu()
        end
    end

    if not menuActive then return end

    -- Keyboard Navigation
    if keyboardJustPressed('LEFT') then
        changeSelection(-1)
    elseif keyboardJustPressed('RIGHT') then
        changeSelection(1)
    elseif keyboardJustPressed('UP') then
        switchCategory()
    elseif keyboardJustPressed('DOWN') then
        switchCategory()
    end

    -- Mouse support (Left/Right arrows)
    if mouseClicked('left') then
        local mx = getMouseX('other')
        local my = getMouseY('other')
        
        if mx > getProperty('arrowRight.x') - 30 and my > 240 and my < 310 then
            changeSelection(1)
            playSound('confirmMenu')
        elseif mx < getProperty('arrowLeft.x') + 80 and my > 240 and my < 310 then
            changeSelection(-1)
            playSound('confirmMenu')
        end
    end
end

function switchCategory()
    if currentCategory == "bf" then
        currentCategory = "gf"
        setTextString('categoryLabel', 'Girlfriend Skins')
    else
        currentCategory = "bf"
        setTextString('categoryLabel', 'Boyfriend Skins')
    end
    updateSelection()
    playSound('scrollMenu')
end

function changeSelection(amount)
    if currentCategory == "bf" then
        bfIndex = bfIndex + amount
        if bfIndex < 1 then bfIndex = #bfCharacters end
        if bfIndex > #bfCharacters then bfIndex = 1 end
    else
        gfIndex = gfIndex + amount
        if gfIndex < 1 then gfIndex = #gfCharacters end
        if gfIndex > #gfCharacters then gfIndex = 1 end
    end
    updateSelection()
    playSound('confirmMenu')
end

function updateSelection()
    local currentChar
    if currentCategory == "bf" then
        currentChar = bfCharacters[bfIndex]
    else
        currentChar = gfCharacters[gfIndex]
    end

    setTextString('charLabel', 'Character: ' .. currentChar)
    setTextString('creditText', 'Credit: ' .. (credits[currentChar] or "Unknown"))
end

function openCharacterMenu()
    menuActive = true
    runHaxeCode([[
        game.paused = true;
        FlxG.sound.music?.pause();
        game.vocals?.pause();
        if (game.opponentVocals != null) game.opponentVocals.pause();
        game.boyfriend.stunned = true;
        game.dad.stunned = true;
        game.gf.stunned = true;
        FlxG.mouse.visible = true;
    ]])

    setProperty('dimBG.visible', true)
    setProperty('categoryLabel.visible', true)
    setProperty('charLabel.visible', true)
    setProperty('arrowLeft.visible', true)
    setProperty('arrowRight.visible', true)
    setProperty('creditText.visible', true)

    updateSelection()
end

function closeCharacterMenu()
    menuActive = false

    runHaxeCode([[
        game.paused = false;
        FlxG.sound.music?.play();
        game.vocals?.play();
        if (game.opponentVocals != null) game.opponentVocals.play();
        game.boyfriend.stunned = false;
        game.dad.stunned = false;
        game.gf.stunned = false;
        FlxG.mouse.visible = false;
    ]])

    setProperty('dimBG.visible', false)
    setProperty('categoryLabel.visible', false)
    setProperty('charLabel.visible', false)
    setProperty('arrowLeft.visible', false)
    setProperty('arrowRight.visible', false)
    setProperty('creditText.visible', false)

    -- Apply selected character
    if currentCategory == "bf" then
        local chosen = bfCharacters[bfIndex]
        if chosen == 'default' then
            triggerEvent('Change Character', 'bf', defaultBF)
        else
            triggerEvent('Change Character', 'bf', chosen)
        end
    else
        local chosen = gfCharacters[gfIndex]
        if chosen == 'default' then
            triggerEvent('Change Character', 'gf', defaultGF)
        else
            triggerEvent('Change Character', 'gf', chosen)
        end
    end
end