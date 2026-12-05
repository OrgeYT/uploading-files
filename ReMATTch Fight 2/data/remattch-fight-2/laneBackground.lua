-- Lane backgrounds: black squares (75% transparent) behind the strums.
--   Normal:       one square behind the opponent's 4 strums + one behind the player's 4 strums.
--   Middlescroll: one square behind the player's 4 strums + one behind each pair of the opponent's split strums.
--   Upscroll:     each square runs from the top of the strums down to the bottom of the screen.
--   Downscroll:   each square runs from the top of the screen down to the bottom of the strums.
--
-- PUT THIS FILE IN:  My-Mod/data/<song folder name>/laneBackground.lua

local ALPHA = 0.5  -- how dark the squares are (0 = invisible, 1 = solid black)
local DEBUG = false -- set to true to print where each square gets layered

local created = false
local lanes = {} -- {tag, group, strumIndex, baseAlpha}: used to follow the strums' alpha (Hide Strums events)

local function orderOf(name)
    local o = getObjectOrder(name)
    if o ~= nil and o >= 0 then return o end
    return nil
end

-- puts the sprite directly underneath the strums/notes/HUD, but above the video background (if the video script is used)
local function placeBehindStrums(tag)
    local target = nil
    for _, name in ipairs({'uiGroup', 'noteGroup'}) do
        local o = orderOf(name)
        if o ~= nil and (target == nil or o < target) then target = o end
    end

    local video = orderOf('videoCutscene')
    if video ~= nil and (target == nil or video >= target) then target = video + 1 end

    local cur = orderOf(tag)
    if target ~= nil then
        -- removing the sprite first shifts everything after it down by one
        local pos = target
        if cur ~= nil and cur < target then pos = target - 1 end
        setObjectOrder(tag, pos)
    end

    if DEBUG then
        debugPrint(tag .. ': was ' .. tostring(cur) .. ', target ' .. tostring(target) ..
                   ', now ' .. tostring(orderOf(tag)) .. ' | ui ' .. tostring(orderOf('uiGroup')) ..
                   ' note ' .. tostring(orderOf('noteGroup')) .. ' video ' .. tostring(video), '00FFFF')
    end
end

-- one square covering strums firstIdx..lastIdx (0-3) of a strum group
local function makeLane(tag, group, firstIdx, lastIdx)
    local prefix = (group == 'opponentStrums') and 'Opponent' or 'Player'
    local firstX = _G['default' .. prefix .. 'StrumX' .. firstIdx]
    local lastX  = _G['default' .. prefix .. 'StrumX' .. lastIdx]
    local strumY = _G['default' .. prefix .. 'StrumY0']
    local strumW = getPropertyFromGroup(group, lastIdx, 'width')
    local strumH = getPropertyFromGroup(group, 0, 'height')

    local w = (lastX + strumW) - firstX
    local y, h
    if downscroll then
        y = 0
        h = strumY + strumH
    else
        y = strumY
        h = screenHeight - strumY
    end

    makeLuaSprite(tag, nil, firstX, y)
    makeGraphic(tag, math.floor(w), math.floor(h), '000000')
    setObjectCamera(tag, 'camHUD')
    addLuaSprite(tag, false)
    setProperty(tag .. '.alpha', ALPHA)

    placeBehindStrums(tag)

    -- strums normally sit at alpha 1 (the opponent's at 0.35 in middlescroll)
    local base = 1
    if group == 'opponentStrums' and middlescroll then base = 0.35 end
    lanes[#lanes + 1] = {tag, group, firstIdx, base}
end

-- The strums don't exist yet when the song loads (Psych creates them when the countdown starts),
-- so the squares are created here instead of in onCreatePost.
function onCountdownStarted()
    if created then return end
    created = true

    makeLane('laneBgPlayer', 'playerStrums', 0, 3)

    if middlescroll then
        -- opponent strums are split to both sides of the player's lane
        makeLane('laneBgOpponentL', 'opponentStrums', 0, 1)
        makeLane('laneBgOpponentR', 'opponentStrums', 2, 3)
    else
        makeLane('laneBgOpponent', 'opponentStrums', 0, 3)
    end
end

-- follow the strums' alpha, so the squares fade/hide together with them
-- (works with the Hide Strums Animated / Hide Strums Snappy events, including "show")
function onUpdatePost(elapsed)
    for _, l in ipairs(lanes) do
        local a = getPropertyFromGroup(l[2], l[3], 'alpha')
        if type(a) == 'number' then
            local rel = a / l[4]
            if rel < 0 then rel = 0 elseif rel > 1 then rel = 1 end
            setProperty(l[1] .. '.alpha', ALPHA * rel)
        end
    end
end