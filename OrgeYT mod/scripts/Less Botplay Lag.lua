local sustain = 0


function onUpdate(elapsed)
	if getProperty('cpuControlled') == true then
		setProperty("combo", 0);
		setProperty("showComboNum", false);
		setProperty("showRating", false);
	elseif getProperty('cpuControlled') == false then
		setProperty("showComboNum", true);
		setProperty("showRating", true);
	end
	 if getProperty('health') <= -0.02 then
	setProperty('health', -0.02)
end
end

function onCreate()
local guitarHeroSustains = getPropertyFromClass('backend.ClientPrefs', 'data.guitarHeroSustains')
if guitarHeroSustains then
	setProperty('guitarHeroSustains', false)
	sustain = 1
end
end

function onDestroy()
	if sustain == 1 then
		setProperty('guitarHeroSustains', true)
	end
end