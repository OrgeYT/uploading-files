function onEvent(name, value1, value2)
    if name ~= 'Swap Strums Snap' then return end

    -- shared with "Swap Strums Animated" so both events stay in sync
    local swapped = not getVar('strumsSwapped')
    setVar('strumsSwapped', swapped)

    for i = 0, 3 do
        local oppX = _G['defaultOpponentStrumX' .. i]
        local plrX = _G['defaultPlayerStrumX' .. i]
        cancelTween('swapOpp' .. i)
        cancelTween('swapPlr' .. i)
        setPropertyFromGroup('opponentStrums', i, 'x', swapped and plrX or oppX)
        setPropertyFromGroup('playerStrums', i, 'x', swapped and oppX or plrX)
    end
end
