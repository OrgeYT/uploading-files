-- state per side
local on  = { dad = false, bf = false }
local amp = { dad = 0,     bf = 0 }
local strength = 40

local function setSide(side, state) on[side] = state end

function onEvent(name, value1, value2)
    if name ~= 'Moving Receptors' then return end
    strength = tonumber(value2) or strength

    local v = string.lower(value1 or '')
    if v == 'dad' or v == 'opponent' then
        setSide('dad', not on.dad)
    elseif v == 'bf' or v == 'boyfriend' or v == 'player' then
        setSide('bf', not on.bf)
    else
        -- both: if both are already running turn both off, otherwise turn both on
        local newState = not (on.dad and on.bf)
        setSide('dad', newState)
        setSide('bf', newState)
    end
end

local function apply(side, group, prefix, elapsed)
    local target = on[side] and 1 or 0
    if amp[side] == target and target == 0 then return end

    amp[side] = amp[side] + (target - amp[side]) * math.min(1, elapsed * 6)
    if math.abs(target - amp[side]) < 0.005 then amp[side] = target end

    local t = getSongPosition() / 1000
    for i = 0, 3 do
        local baseY = _G[prefix .. i]
        local offset = math.sin(t * 3 + i * 0.9) * strength * amp[side]
        setPropertyFromGroup(group, i, 'y', baseY + offset)
    end
end

function onUpdatePost(elapsed)
    apply('dad', 'opponentStrums', 'defaultOpponentStrumY', elapsed)
    apply('bf',  'playerStrums',   'defaultPlayerStrumY',   elapsed)
end
