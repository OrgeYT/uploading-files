function onCreatePost()
    initLuaShader('invert')

    makeLuaSprite('gfInvertShader')
    setSpriteShader('gfInvertShader', 'invert')

    runHaxeCode([[
        game.gf.shader = game.getLuaObject("gfInvertShader").shader;
    ]])
end