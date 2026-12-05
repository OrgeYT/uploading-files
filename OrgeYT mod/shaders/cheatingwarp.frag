#pragma header

uniform float whirl;
uniform float fisheye;

void main()
{
    vec2 uv = openfl_TextureCoordv.xy;
    vec2 center = vec2(0.5, 0.5);

    vec2 offset = uv - center;
    float dist = length(offset);

    // Fisheye
    offset *= 1.0 + fisheye * dist;

    // Whirl
    float angle = whirl * dist;
    float s = sin(angle);
    float c = cos(angle);

    offset = vec2(
        offset.x * c - offset.y * s,
        offset.x * s + offset.y * c
    );

    uv = center + offset;

    gl_FragColor = flixel_texture2D(bitmap, uv);
}
