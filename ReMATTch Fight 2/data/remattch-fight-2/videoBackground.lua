-- Plays videos/video.mp4 behind the HUD but on top of the stage + characters.
-- Muted, unskippable.
--  * The game waits for the video to finish loading, then SKIPS the countdown and starts the song instantly.
--  * "LOADING VIDEO" is shown on the HUD while it loads, then disappears.
--  * The health bar (and its icons) are hidden.
--  * The video starts together with the song and is kept in sync with the song's audio,
--    taking the chart's offset into account (the "Song Offset" from the chart editor, saved as "offset" in the chart .json).
--
-- PUT THIS FILE IN:  My-Mod/data/<song folder name>/videoBackground.lua
-- Video file:        My-Mod/videos/video.mp4

local VIDEO = 'video'
local TIMEOUT = 5            -- seconds to wait for the video to load before starting anyway
local MANUAL_OFFSET = 0      -- extra fine-tune in ms (+ = video later, - = video earlier)
local MAX_DRIFT = 100        -- ms of drift allowed before the video is re-seeked
local JUMP = 400           -- if the song position jumps by more than this in one frame (time skip), re-seek instantly

local loaded = false
local priming = false
local primed = false
local primeTime = 0
local songStarted = false
local videoRunning = false
local seekCooldown = 0
local lastTarget = nil

local function bitmap(prop) return 'videoCutscene.videoSprite.bitmap.' .. prop end

-- where the video should be right now (ms) = the song's audio position.
-- Conductor.songPosition includes the chart offset, so subtract it to get the real audio time.
local function targetTime()
    local offset = getPropertyFromClass('backend.Conductor', 'offset') or 0
    return getSongPosition() - offset + MANUAL_OFFSET
end

-- We never READ the video's position (it can't be read reliably from Lua).
-- Instead we keep our own clock of where the video should be: it starts at the seek target and then
-- advances in real time (x playback rate), exactly like the video itself does.
local videoClock = 0

local lenMs = nil
local lenCheckCooldown = 0

local function getLength()
    if lenMs ~= nil and lenMs > 0 then return lenMs end
    if lenCheckCooldown > 0 then return nil end
    lenCheckCooldown = 0.5
    local r = runHaxeCode([[
        var b = game.videoCutscene.videoSprite.bitmap;
        return Std.parseFloat(Std.string(b.length));
    ]])
    if type(r) == 'number' and r > 0 then
        lenMs = r
    end
    return lenMs
end

local function seekVideo(ms)
    local L = getLength()
    if L ~= nil then
        setProperty(bitmap('position'), math.max(0, math.min(0.999, ms / L)))
        videoClock = ms
    end
end

function onCreate()
    -- startVideo(file, canSkip, forMidSong, loop, playOnLoad)
    local ok = startVideo(VIDEO, false, true, false, false)
    if not ok then
        debugPrint('videoBackground: could not load videos/' .. VIDEO .. '.mp4', 'FF0000')
        primed = true
        return
    end
    loaded = true

    -- real mute: reload the video with VLC's "no audio" option
    runHaxeCode([[
        var v = game.videoCutscene.videoSprite;
        v.load(Paths.video(']] .. VIDEO .. [[').toString(), [':no-audio']);
    ]])

    -- onto camHUD, underneath the HUD objects
    setObjectCamera('videoCutscene', 'camHUD')
    local order = getObjectOrder('comboGroup')
    if order == nil or order < 0 then order = getObjectOrder('uiGroup') end
    if order ~= nil and order >= 0 then
        setObjectOrder('videoCutscene', order)
    end

    setProperty(bitmap('volume'), 0)

    -- "LOADING VIDEO" text on the HUD
    makeLuaText('loadingVideoText', 'LOADING VIDEO', 0, 0, 0)
    setTextSize('loadingVideoText', 48)
    setTextBorder('loadingVideoText', 3, '000000')
    setObjectCamera('loadingVideoText', 'camHUD')
    screenCenter('loadingVideoText', 'xy')
    addLuaText('loadingVideoText')

end

-- hide the health bar (+ the icons that sit on it)
function onCreatePost()
    setProperty('healthBar.visible', false)
    setProperty('iconP1.visible', false)
    setProperty('iconP2.visible', false)
end

local function removeLoadingText()
    removeLuaText('loadingVideoText', true)
end

-- Hold everything until the video is ready, then skip the countdown
function onStartCountdown()
    if loaded and not primed then
        if not priming then
            priming = true
            primeTime = 0
            callMethod('videoCutscene.videoSprite.play', {}) -- silent warm-up
        end
        return Function_Stop
    end
    setProperty('skipCountdown', true) -- no 3-2-1-Go, song starts right away
    return Function_Continue
end

function onUpdate(elapsed)
    -- waiting for the video to load
    if priming and not primed then
        primeTime = primeTime + elapsed
        local w = getProperty(bitmap('formatWidth'))
        if (w ~= nil and w > 0) or primeTime >= TIMEOUT then
            callMethod('videoCutscene.videoSprite.pause', {})
            setProperty(bitmap('position'), 0)
            getLength()
            primed = true
            priming = false
            removeLoadingText()
            startCountdown() -- skipCountdown gets set in onStartCountdown
        end
        return
    end

    -- keep the video locked to the song
    if songStarted and loaded then
        seekCooldown = seekCooldown - elapsed
        lenCheckCooldown = lenCheckCooldown - elapsed
        local target = targetTime()

        -- advance our own video clock
        if videoRunning then videoClock = videoClock + elapsed * 1000 * (playbackRate or 1) end

        if target < 0 then
            -- song audio hasn't "reached" the video's start yet (positive/negative offset) -> wait on frame 0
            if videoRunning then
                callMethod('videoCutscene.videoSprite.pause', {})
                videoRunning = false
            end
        else
            if not videoRunning then
                if getLength() ~= nil then
                    seekVideo(target)
                    callMethod('videoCutscene.videoSprite.resume', {})
                    videoRunning = true
                    seekCooldown = 2
                end
            else
                -- re-seek on a time skip, or if the video clock and the song disagree
                local jumped = lastTarget ~= nil and math.abs(target - lastTarget) > JUMP
                if jumped then
                    seekVideo(target)
                    callMethod('videoCutscene.videoSprite.resume', {})
                    seekCooldown = 2
                elseif seekCooldown <= 0 and math.abs(videoClock - target) > MAX_DRIFT then
                    seekVideo(target)
                    seekCooldown = 2
                end
            end
        end
        lastTarget = target
    end
end

-- the song audio actually starts here
function onSongStart()
    if loaded then songStarted = true end
end

function onUpdatePost(elapsed)
    if loaded then setProperty(bitmap('volume'), 0) end
end

function onPause()
    if videoRunning then callMethod('videoCutscene.videoSprite.pause', {}) end
end

function onResume()
    if videoRunning then callMethod('videoCutscene.videoSprite.resume', {}) end
end
