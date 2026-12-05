-- Apply playbackRate BEFORE countdown
function onStartCountdown()
    if getModSetting("UnlimitedPlayback") then
        local speed = getModSetting("PlaybackSpeed")
        if speed and speed > 0 then
            setProperty('playbackRate', speed) -- audio speed applied early
        end
    else
        debugPrint("You know, you can change the playback with no limits in the OrgeYT mod settings. (not in the files, in the mods tab ingame)")
    end
    return Function_Continue -- let countdown continue
end
