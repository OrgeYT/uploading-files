-- HUD Script for Psych Engine inspired by Funky Friday

local botDisabled = false

function onCreate()
    local baseX = 640 - 150 - 300 - 300 + 100
    local startY = 50 + 100 + 100

    makeLuaText('sickText', 'Sick!: 0', 300, baseX, startY)
    setTextSize('sickText', 20)
    setTextColor('sickText', '00FFFF')
    setObjectCamera('sickText', 'hud')
    addLuaText('sickText')

    makeLuaText('goodText', 'Good: 0', 300, baseX, startY + 30)
    setTextSize('goodText', 20)
    setTextColor('goodText', '00FF00')
    setObjectCamera('goodText', 'hud')
    addLuaText('goodText')

    makeLuaText('badText', 'Bad: 0', 300, baseX, startY + 60)
    setTextSize('badText', 20)
    setTextColor('badText', 'FFFF00')
    setObjectCamera('badText', 'hud')
    addLuaText('badText')

    makeLuaText('missText', 'Miss: 0', 300, baseX, startY + 90)
    setTextSize('missText', 20)
    setTextColor('missText', 'FF0000')
    setObjectCamera('missText', 'hud')
    addLuaText('missText')

    makeLuaText('comboText', 'Combo: 0', 300, baseX, startY + 130)
    setTextSize('comboText', 24)
    setTextColor('comboText', 'FFFFFF')
    setObjectCamera('comboText', 'hud')
    addLuaText('comboText')

    makeLuaText('notesHitText', 'Notes Hit: 0', 300, baseX, startY + 170)
    setTextSize('notesHitText', 20)
    setTextColor('notesHitText', 'FFFFFF')
    setObjectCamera('notesHitText', 'hud')
    addLuaText('notesHitText')

    makeLuaText('rankText', 'Rank: Clear', 300, baseX, startY + 210)
    setTextSize('rankText', 20)
    setTextColor('rankText', 'FFFFFF')
    setObjectCamera('rankText', 'hud')
    addLuaText('rankText')

    sickCount = 0
    goodCount = 0
    badCount = 0
    missCount = 0
    comboCount = 0
    notesHit = 0
    totalMisses = 0
    isPerfect = true
    isPFC = false

    botDisabled = false
end

-- 🔥 BOTPLAY CHECK (runs every frame)
function onUpdate()
    if botPlay then
        if not botDisabled then
            botDisabled = true

            setProperty('sickText.visible', false)
            setProperty('goodText.visible', false)
            setProperty('badText.visible', false)
            setProperty('missText.visible', false)
            setProperty('comboText.visible', false)
            setProperty('notesHitText.visible', false)
            setProperty('rankText.visible', false)
        end
        return
    else
        if botDisabled then
            botDisabled = false

            setProperty('sickText.visible', true)
            setProperty('goodText.visible', true)
            setProperty('badText.visible', true)
            setProperty('missText.visible', true)
            setProperty('comboText.visible', true)
            setProperty('notesHitText.visible', true)
            setProperty('rankText.visible', true)
        end
    end

    setTextSize('comboText', 24)
end

function goodNoteHit(id, direction, noteType, isSustainNote)
    if botPlay then return end
    if not isSustainNote then
        notesHit = notesHit + 1
        setTextString('notesHitText', 'Notes Hit: ' .. notesHit)

        local noteData = getPropertyFromGroup('notes', id, 'strumTime')
        local songPos = getSongPosition()
        local hitTiming = math.abs(noteData - songPos)

        local sickWindow = 45
        local goodWindow = 90
        local badWindow = 135

        if hitTiming <= sickWindow then
            sickCount = sickCount + 1
            setTextString('sickText', 'Sick!: ' .. sickCount)
            comboCount = comboCount + 1
        elseif hitTiming <= goodWindow then
            goodCount = goodCount + 1
            setTextString('goodText', 'Good: ' .. goodCount)
            comboCount = comboCount + 1
            isPerfect = false
        elseif hitTiming <= badWindow then
            badCount = badCount + 1
            setTextString('badText', 'Bad: ' .. badCount)
            comboCount = comboCount + 1
            isPerfect = false
        else
            missCount = missCount + 1
            setTextString('missText', 'Miss: ' .. missCount)
            comboCount = comboCount + 1
            isPerfect = false
        end

        setTextString('comboText', 'Combo: ' .. comboCount)
        updateRank()
    end
end

function noteMiss(id, direction, noteType, isSustainNote)
    if botPlay then return end
    if not isSustainNote then
        missCount = missCount + 1
        setTextString('missText', 'Miss: ' .. missCount)
        comboCount = 0
        totalMisses = totalMisses + 1
        isPerfect = false

        setTextString('comboText', 'Combo: 0')
        updateRank()
    end
end

function updateRank()
    if botPlay then return end

    local totalHits = sickCount + goodCount + badCount + missCount
    if totalHits == 0 then
        setTextString('rankText', 'Rank: Clear')
        isPFC = false
        return
    end

    if totalMisses == 0 then
        if isPerfect then
            setTextString('rankText', 'Rank: PFC')
            isPFC = true
        elseif goodCount > 0 and badCount == 0 and missCount == 0 then
            setTextString('rankText', 'Rank: GFC')
            isPFC = false
        else
            setTextString('rankText', 'Rank: FC')
            isPFC = false
        end
    else
        if totalMisses < 10 then
            setTextString('rankText', 'Rank: SDCB')
        else
            setTextString('rankText', 'Rank: Clear')
        end
        isPFC = false
    end
end