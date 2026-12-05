local popupID = 0

function ratingsEnabled()
    return getModSetting("rating")
end

function makePopup(x, y, text, color)
    popupID = popupID + 1
    local tag = "popup"..popupID

    makeLuaText(tag, text, 100, x - 35, y + 55)
    setTextSize(tag, 22)
    setTextAlignment(tag, "center")
    setTextColor(tag, color)
    setObjectCamera(tag, "hud")
    addLuaText(tag)

    doTweenY(tag.."move", tag, y + 75, 0.25, "quadOut")
    doTweenAlpha(tag.."fade", tag, 0, 0.25, "linear")

    runTimer(tag.."remove", 0.26)
end

function goodNoteHit(id, direction, noteType, isSustainNote)
    if not ratingsEnabled() then return end
    if isSustainNote then return end

    local rating = getPropertyFromGroup('notes', id, 'rating')
    local text = "Sick!"
    local color = "00FF00"

    if rating == "good" then
        text = "Good!"
        color = "00AAFF"
    elseif rating == "bad" then
        text = "Bad!"
        color = "FFAA00"
    elseif rating == "shit" then
        text = "Shit!"
        color = "FF0000"
    end

    local x = getPropertyFromGroup('playerStrums', direction, 'x')
    local y = getPropertyFromGroup('playerStrums', direction, 'y')

    makePopup(x, y, text, color)
end

function opponentNoteHit(id, direction, noteType, isSustainNote)
    if not ratingsEnabled() then return end
    if isSustainNote then return end

    local x = getPropertyFromGroup('opponentStrums', direction, 'x')
    local y = getPropertyFromGroup('opponentStrums', direction, 'y')

    makePopup(x, y, "Sick!", "00FF00")
end

function onTimerCompleted(tag)
    if string.sub(tag, 1, 5) == "popup" then
        removeLuaText(tag:gsub("remove", ""), true)
    end
end