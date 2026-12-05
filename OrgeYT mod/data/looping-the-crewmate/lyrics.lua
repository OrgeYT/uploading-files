local subtitles = {
    {888, 2417, "I am the good guy"},
    {2418, 3902, "on this space ship"},
    {3903, 5743, "My goal is to complete"},
    {5744, 6244, "all-"},
    {6859, 10281, "Before the impostor tries to destroy"},
    {10282, 10957, "Everyone"},
    {10957, 12753, "Complete all tasks"},
    {13384, 15384, "The good guy on this spaceship"},
    {16287, 18527, "We must complete all the tasks"},
    {19282, 21282, "Before he kills everyone"},
    {22294, 24294, "Can you help me on this spaceship"},
    {24699, 27366, "Hello its me crewmate i am the good guy on this spaceship"},
    {27367, 30389, "My goal is to complete before red kills everyone"},
    {30389, 33333, "Are you a crewmember crewmate or are you an impostor?"},
    {33333, 34986, "We can destroy the impostor"},
    {34986, 36497, "(Oh my god, hello?)"},
    {36498, 38000, "Its me Its me Its me Its me"},
    {38000, 39093, "Its me the crewmate"},
    {39093, 40222, "I am the good guy"},
    {40223, 41307, "On this spaceship"},
    {41308, 42419, "Complete all the tasks"},
    {42420, 48314, "(Repeat)"},
    {48315, 51337, "I am the good guy on this spaceship"},
    {51338, 53551, "My goal is to complete all-"},
    {54283, 58274, "Before the impostor tries to destroy everyone"},
    {58275, 60275, "Complete all tasks"},
    {60779, 62779, "The good guy on this spaceship..."},
    {63736, 65736, "We must complete all the tasks"},
    {66688, 68688, "Before he kills everyone"},
    {69620, 72065, "Can you help me on this spaceship?"},
    {72066, 74715, "Hello its me the crewmate i am the good guy on this spaceship"},
    {74716, 77783, "My goal is to complete all tasks before red kills everyone"},
    {77783, 80752, "Are you a crewmember crewmate or are you an impostor?"},
    {80753, 82469, "We must destroy the impostor"},
    {82470, 83545, "(Im actually human)"},
    {83545, 84045, "What?"},
    {84046, 85290, "Its me its me its me its me"},
    {85291, 86544, "Its me the crewmate"},
    {86545, 87629, "I am the good guy"},
    {87630, 88741, "On this spaceship"},
    {88742, 89853, "Complete all the tasks"},
    {89854, 95721, "(Repeat)"},
    {95774, 96485, "Hello"},
    {96485, 97854, "We must complete our tasks"},
    {97854, 99261, "Destroy the impostor"},
    {99262, 102115, "Are you a crewmember or impostor?"},
    {102115, 103199, "We must complete our tasks"},
    {103202, 104695, "Destroy the impost-"},
    {104696, 105789, "ooooooooor....."},
    {106112, 108112, "The good guy on this spaceship"},
    {113558, 115558, ":o"},
    {119481, 122404, "I am the good guy on this spaceship"},
    {122404, 125382, "My goal is to complete all tasks"},
    {125383, 128717, "Before the impostor tries to destroy"},
    {128718, 129447, "Everyone"},
    {129447, 131447, "Complete our tasks..."}
}

function onCreate()
    makeLuaText('subtitleText', '', 1200, 40, 620)
    setTextSize('subtitleText', 32)
    setTextAlignment('subtitleText', 'center')
    setTextColor('subtitleText', '00FF00')
    setObjectCamera('subtitleText', 'hud')
    addLuaText('subtitleText')
end

function onUpdatePost()
    local pos = getSongPosition()
    local text = ''

    for i = 1, #subtitles do
        if pos >= subtitles[i][1] and pos <= subtitles[i][2] then
            text = subtitles[i][3]
            break
        end
    end

    setTextString('subtitleText', text)
end