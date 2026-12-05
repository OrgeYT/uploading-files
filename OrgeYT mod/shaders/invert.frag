#pragma header

void main()
{
    vec4 color = flixel_texture2D(bitmap, openfl_TextureCoordv);

    if (color.a <= 0.0)
        discard;

    gl_FragColor = vec4(1.0 - color.rgb, color.a);
}