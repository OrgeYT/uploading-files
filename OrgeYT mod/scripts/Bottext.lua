local botModeTexts = {
    ""
}

local chosenText = ""

function onCreate()
    math.randomseed(os.time())
end

function onUpdate()
    if botPlay and chosenText == "" then
        chosenText = botModeTexts[math.random(#botModeTexts)]
        setTextString("botplayTxt", chosenText)
    elseif not botPlay then
        chosenText = ""
    end
end
