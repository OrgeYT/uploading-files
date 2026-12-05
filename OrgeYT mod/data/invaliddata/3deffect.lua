function onCreatePost()
    initLuaShader('cheatingWarp')
    setSpriteShader('backgroundeffect', 'cheatingWarp')
end

function onUpdate(elapsed)
    local t = getSongPosition() / 1000

    setShaderFloat('backgroundeffect', 'whirl',
        math.sin(t * 0.8) * 25
    )

    setShaderFloat('backgroundeffect', 'fisheye',
        math.sin(t * 0.5) * 10
    )
end
