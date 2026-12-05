function onEvent(name, value1, value2)
    if name ~= 'Swap Strums Animated' then return end
    local dur = tonumber(value1) or 0.5
    local ease = (value2 ~= nil and value2 ~= '') and value2 or 'quadInOut'

    -- shared with "Swap Strums Snap" so both events stay in sync
    local swapped = not getVar('strumsSwapped')
    setVar('strumsSwapped', swapped)

    for i = 0, 3 do
        local oppX = _G['defaultOpponentStrumX' .. i]
        local plrX = _G['defaultPlayerStrumX' .. i]
        local oppTarget = swapped and plrX or oppX
        local plrTarget = swapped and oppX or plrX

        cancelTween('swapOpp' .. i)
        cancelTween('swapPlr' .. i)
        if dur <= 0 then
            setPropertyFromGroup('opponentStrums', i, 'x', oppTarget)
            setPropertyFromGroup('playerStrums', i, 'x', plrTarget)
        else
            noteTweenX('swapOpp' .. i, i, oppTarget, dur, ease)
            noteTweenX('swapPlr' .. i, i + 4, plrTarget, dur, ease)
        end
    end
end
