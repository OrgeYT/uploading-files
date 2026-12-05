#pragma header

uniform float pulse;

void main()
{
    vec2 uv = openfl_TextureCoordv.xy;

    // Center of screen
    vec2 center = vec2(0.5, 0.5);

    // Distance from center
    vec2 dist = uv - center;

    // Radial pulse effect
    float strength = pulse * 0.35;

    // Push pixels outward from center
    uv += dist * strength;

    // Slight wobble for smoother feel
    uv += normalize(dist) * pulse * 0.02;

    // Texture
    vec4 color = flixel_texture2D(bitmap, uv);

    // Brightness boost
    color.rgb += pulse * 0.25;

    gl_FragColor = color;
}