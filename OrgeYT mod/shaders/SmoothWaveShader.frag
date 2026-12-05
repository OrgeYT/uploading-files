#pragma header

// File: SmoothWaveShader.frag
uniform float iTime;
uniform float strength;
uniform float speed;
uniform float zoom;

void main()
{
    vec2 uv = openfl_TextureCoordv.xy;

    float waveX = sin((uv.y * zoom) + (iTime * speed)) * strength;
    float waveY = cos((uv.x * zoom) + (iTime * speed)) * strength;

    uv.x += waveX;
    uv.y += waveY;

    vec4 color = flixel_texture2D(bitmap, uv);

    gl_FragColor = color;
}