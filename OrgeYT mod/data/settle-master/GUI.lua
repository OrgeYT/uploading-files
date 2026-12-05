-- Alternative: Use Psych Engine's built-in UI fade system
local events = {
    {time = 0.10, alpha = 0},
    {time = 18.55, alpha = 1},
    {time = 134.40, alpha = 0},
    {time = 172.20, alpha = 1},
    {time = 308.37, alpha = 0}
}
local triggered = {}

function onCreate()
    triggered = {}
end

function onEndSong()
    triggered = {}
end

function onUpdate(elapsed)
    local songPos = getSongPosition() / 1000
   
    for i, e in ipairs(events) do
        if songPos >= e.time and not triggered[i] then
            -- This fades EVERYTHING in Psych Engine automatically!
            doTweenAlpha('uiAlpha', 'camHUD', e.alpha, 1, 'quadInOut')
            triggered[i] = true
        end
    end
end

-- Instantly reposition arrows at post-creation
function onCreatePost()
    -- Move opponent arrows off-screen and invisible
    local numStrums = getProperty('opponentStrums.length');
    for i = 0, numStrums - 1 do
        setPropertyFromGroup('opponentStrums', i, 'x', -600);
        setPropertyFromGroup('opponentStrums', i, 'alpha', 0);
    end
    
    -- Center player arrows dynamically
    numStrums = getProperty('playerStrums.length');
    if numStrums > 1 then
        local spacing = getPropertyFromGroup('playerStrums', 1, 'x') - getPropertyFromGroup('playerStrums', 0, 'x');
        local centerOffset = (spacing * (numStrums - 1)) / 2;
        local centerX = screenWidth / 2.3;
        for i = 0, numStrums - 1 do
            setPropertyFromGroup('playerStrums', i, 'x', centerX - centerOffset + i * spacing);
        end
    elseif numStrums == 1 then
        setPropertyFromGroup('playerStrums', 0, 'x', screenWidth / 2);
    end
end