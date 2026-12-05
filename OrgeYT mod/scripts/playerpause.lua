-- Lagless botplay with NPS, Max NPS, counter position, and HP gain

local dad2IdleDelay = 0
local dad2XOffset = -200
local dad2YOffset = -200
local laglessEnabled = false
local noteCounter = 0
local nps = 0
local npsDisplay = 0
local npsMax = 0
local npsTimer = 0

local counterY = 620 -- move this to adjust counter height

function onCreate()
	makeAnimatedLuaSprite('Dad2', 'characters/blacklight', 0, 0)
	addAnimationByPrefix('Dad2', 'idle', 'idle', 24, false)
	addAnimationByPrefix('Dad2', '0', 'left', 24, false)
	addAnimationByPrefix('Dad2', '1', 'down', 24, false)
	addAnimationByPrefix('Dad2', '2', 'up', 24, false)
	addAnimationByPrefix('Dad2', '3', 'right', 24, false)
	objectPlayAnimation('Dad2', 'idle')
	addLuaSprite('Dad2', true)
	setProperty('Dad2.visible', false)

	makeLuaText("noteCounterText", "Notes: 0 | NPS: 0 (Max: 0)", 450, 50, counterY)
	setTextSize("noteCounterText", 28)
	setTextColor("noteCounterText", "ffffff")
	addLuaText("noteCounterText")
	setProperty("noteCounterText.visible", false)
end

function dad2Sing(noteData)
	objectPlayAnimation('Dad2', tostring(noteData))
	dad2IdleDelay = 2

	noteCounter = noteCounter + 1
	nps = nps + 1

	-- Heal on hit
	local health = getProperty('health')
	setProperty('health', math.min(health + 0.02, 1))
end

function onBeatHit()
	if laglessEnabled and dad2IdleDelay <= 0 and curBeat % 2 == 0 then
		objectPlayAnimation('Dad2', 'idle')
	end
end

function onUpdate(elapsed)
	laglessEnabled = getModSetting("laglessBotplay")

	if laglessEnabled then
		setProperty('Dad2.visible', true)
		setProperty('boyfriend.alpha', 0)
		setProperty("noteCounterText.visible", true)

		setProperty('Dad2.x', getProperty('boyfriend.x') + dad2XOffset)
		setProperty('Dad2.y', getProperty('boyfriend.y') + dad2YOffset)

		runHaxeCode([[
			for (note in game.notes) {
				if (note.mustPress && note.noteType != "Hurt Note") {
					var strum = game.playerStrums.members[note.noteData];
					if (strum != null) {
						var hitWindow = 200;
						var offsetY = -120;
						var distanceY = Math.abs(
							(note.y + note.height / 2) -
							(strum.y + strum.height / 2 + offsetY)
						);

						if (distanceY <= hitWindow) {
							switch(note.noteData) {
								case 0: game.callOnLuas('dad2Sing', ['0']);
								case 1: game.callOnLuas('dad2Sing', ['1']);
								case 2: game.callOnLuas('dad2Sing', ['2']);
								case 3: game.callOnLuas('dad2Sing', ['3']);
							}

							note.kill();
							note.destroy();
							game.notes.remove(note, true);
						}
					}
				}
			}

			game.scoreTxt.text =
				"Score: inf | Misses: 0 | Rating: Perfect!! (100%) - PFC";
		]])

		if dad2IdleDelay > 0 then
			dad2IdleDelay = dad2IdleDelay - elapsed
			if dad2IdleDelay <= 0 then
				objectPlayAnimation('Dad2', 'idle')
			end
		end

		npsTimer = npsTimer + elapsed
		if npsTimer >= 1 then
			npsTimer = npsTimer - 1
			npsDisplay = nps
			if npsDisplay > npsMax then
				npsMax = npsDisplay
			end
			nps = 0
		end

		setTextString(
			"noteCounterText",
			"Notes: "..noteCounter.." | NPS: "..npsDisplay.." (Max: "..npsMax..")"
		)
	else
		setProperty('Dad2.visible', false)
		setProperty('boyfriend.alpha', 1)
		setProperty("noteCounterText.visible", false)
	end
end
