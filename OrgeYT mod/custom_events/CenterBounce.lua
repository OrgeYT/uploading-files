local defaultX = {}
local movingSide = ''

function onCreatePost()
    for i = 0, 7 do
        defaultX[i] = getPropertyFromGroup('strumLineNotes', i, 'x')
    end
end

function onEvent(name, value1, value2)
    if name == 'CenterBounce' then

        -- RESET
        if value1 == '' then
            movingSide = ''

            for i = 0, 7 do
                noteTweenAlpha('alpha'..i, i, 1, 0.3, 'linear')
                noteTweenAngle('angle'..i, i, 0, 0.3, 'linear')
                noteTweenX('resetX'..i, i, defaultX[i], 0.5, 'cubeOut')
            end

            return
        end

        -- DAD MODE
        if value1 == 'dad' then
            movingSide = 'dad'

            -- Hide BF notes
            for i = 4, 7 do
                noteTweenAlpha('hideBF'..i, i, 0, 0.3, 'linear')
            end

            -- Show Dad notes
            for i = 0, 3 do
                noteTweenAlpha('showDad'..i, i, 1, 0.3, 'linear')
            end

            -- Move dad notes to center
            local centerPos = {412, 524, 636, 748}

            for i = 0, 3 do
                noteTweenX('centerDad'..i, i, centerPos[i + 1], 0.5, 'cubeOut')
            end
        end

        -- BF MODE
        if value1 == 'bf' then
            movingSide = 'bf'

            -- Hide Dad notes
            for i = 0, 3 do
                noteTweenAlpha('hideDad'..i, i, 0, 0.3, 'linear')
            end

            -- Show BF notes
            for i = 4, 7 do
                noteTweenAlpha('showBF'..i, i, 1, 0.3, 'linear')
            end

            -- Move BF notes to center
            local centerPos = {412, 524, 636, 748}

            for i = 4, 7 do
                noteTweenX('centerBF'..i, i, centerPos[(i - 4) + 1], 0.5, 'cubeOut')
            end
        end
    end
end

function onUpdate(elapsed)
    if movingSide == 'dad' then
        for i = 0, 3 do
            setPropertyFromGroup(
                'strumLineNotes',
                i,
                'x',
                getPropertyFromGroup('strumLineNotes', i, 'x')
                + math.sin((getSongPosition() / 300) + i) * 0.6
            )
        end
    end

    if movingSide == 'bf' then
        for i = 4, 7 do
            setPropertyFromGroup(
                'strumLineNotes',
                i,
                'x',
                getPropertyFromGroup('strumLineNotes', i, 'x')
                + math.sin((getSongPosition() / 300) + i) * 0.6
            )
        end
    end
end