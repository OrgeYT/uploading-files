function onEvent(name, value1, value2)
    if name ~= 'Hide Strums Animated' then return end
    local dur = tonumber(value1) or 0.5
    local show = string.lower(value2 or '') == 'show'

    for i = 0, 7 do
        local target = 0
        if show then
            target = 1
            if i < 4 and middlescroll then target = 0.35 end -- opponent strums are dimmed in middlescroll
        end
        cancelTween('hideStrum' .. i)
        if dur <= 0 then
            setPropertyFromGroup('strumLineNotes', i, 'alpha', target)
        else
            noteTweenAlpha('hideStrum' .. i, i, target, dur, 'linear')
        end
    end
end
