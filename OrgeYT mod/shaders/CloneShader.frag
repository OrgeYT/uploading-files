#pragma header

uniform float intensity;

void main()
{
    vec2 uv = openfl_TextureCoordv.xy;

    vec4 original = flixel_texture2D(bitmap, uv);

    vec4 clone1 = flixel_texture2D(bitmap, uv + vec2(intensity, 0.0));
    vec4 clone2 = flixel_texture2D(bitmap, uv - vec2(intensity, 0.0));
    vec4 clone3 = flixel_texture2D(bitmap, uv + vec2(0.0, intensity));
    vec4 clone4 = flixel_texture2D(bitmap, uv - vec2(0.0, intensity));

    vec4 finalColor = (
        original * 0.4 +
        clone1 * 0.15 +
        clone2 * 0.15 +
        clone3 * 0.15 +
        clone4 * 0.15
    );

    gl_FragColor = finalColor;
}