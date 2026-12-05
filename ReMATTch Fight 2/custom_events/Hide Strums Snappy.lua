function onEvent(name, value1, value2)
    if name ~= 'Hide Strums Snappy' then return end
    local show = string.lower(value2 or '') == 'show'

    for i = 0, 7 do
        local target = 0
        if show then
            target = 1
            if i < 4 and middlescroll then target = 0.35 end
        end
        cancelTween('hideStrum' .. i)
        setPropertyFromGroup('strumLineNotes', i, 'alpha', target)
    end
end
