function onCreate()
    makeLuaText('settingsWarning', 
'UPSCROLL ON AND MIDDLE SCROLL OFF IS RECOMMENDED!\n(This song includes modchart with expected settings.)\n(Unless you didn\'t go to modchart difficulty...) (Credits to Critterpedia on gamebanana for the Bumfuzzle song!)',
        1000, 0, 0)

    setTextSize('settingsWarning', 32)
    setTextAlignment('settingsWarning', 'center')
    setObjectCamera('settingsWarning', 'other')

    screenCenter('settingsWarning', 'xy')

    setProperty('settingsWarning.alpha', 0)

    addLuaText('settingsWarning')

    doTweenAlpha('warningFadeIn', 'settingsWarning', 1, 0.5, 'linear')

    runTimer('hideWarning', 5)
end

function onTimerCompleted(tag)
    if tag == 'hideWarning' then
        doTweenAlpha('warningFadeOut', 'settingsWarning', 0, 1, 'linear')
    end
end

function onTweenCompleted(tag)
    if tag == 'warningFadeOut' then
        removeLuaText('settingsWarning', true)
    end
end