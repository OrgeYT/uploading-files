#pragma header

uniform float iTime;

void main()
{
    vec2 uv = openfl_TextureCoordv.xy;

    // Wavy distortion
    uv.x += sin((uv.y * 8.0) + (iTime * 1.5)) * 0.015;
    uv.y += cos((uv.x * 6.0) + (iTime * 1.2)) * 0.015;

    vec4 color = flixel_texture2D(bitmap, uv);

    // Lava/sunset coloring
    float glow = sin((uv.y * 5.0) + (iTime * 2.0)) * 0.5 + 0.5;

    color.r += 0.35 + glow * 0.25;
    color.g += 0.10 + glow * 0.08;
    color.b *= 0.75;

    // Fake bloom
    vec4 blur1 = flixel_texture2D(bitmap, uv + vec2(0.004, 0.0));
    vec4 blur2 = flixel_texture2D(bitmap, uv - vec2(0.004, 0.0));
    vec4 blur3 = flixel_texture2D(bitmap, uv + vec2(0.0, 0.004));
    vec4 blur4 = flixel_texture2D(bitmap, uv - vec2(0.0, 0.004));

    color += (blur1 + blur2 + blur3 + blur4) * 0.08;

    gl_FragColor = color;
}