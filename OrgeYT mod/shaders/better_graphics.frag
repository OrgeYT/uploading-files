#pragma header

// Customization variables controlled by Lua
uniform float bloomIntensity;
uniform float bloomThreshold;
uniform float blurSize;

void main()
{
    // Get the current pixel's position and base color
    vec2 uv = openfl_TextureCoordv;
    vec4 baseColor = texture2D(bitmap, uv);

    vec4 sum = vec4(0.0);
    vec2 tex_offset = blurSize / openfl_TextureSize;

    // 1. BLUR PASS: 9-tap Gaussian-style blur to sample surrounding pixels
    sum += texture2D(bitmap, uv + vec2(-1.0, -1.0) * tex_offset) * 0.0625;
    sum += texture2D(bitmap, uv + vec2(0.0, -1.0) * tex_offset)  * 0.125;
    sum += texture2D(bitmap, uv + vec2(1.0, -1.0) * tex_offset)  * 0.0625;
    sum += texture2D(bitmap, uv + vec2(-1.0, 0.0) * tex_offset)  * 0.125;
    sum += texture2D(bitmap, uv + vec2(0.0, 0.0) * tex_offset)   * 0.25;
    sum += texture2D(bitmap, uv + vec2(1.0, 0.0) * tex_offset)   * 0.125;
    sum += texture2D(bitmap, uv + vec2(-1.0, 1.0) * tex_offset)  * 0.0625;
    sum += texture2D(bitmap, uv + vec2(0.0, 1.0) * tex_offset)   * 0.125;
    sum += texture2D(bitmap, uv + vec2(1.0, 1.0) * tex_offset)   * 0.0625;

    // 2. HIGHLIGHT EXTRACTION: Only keep the brightest parts of the blurred image
    // Calculate the brightness (luminance) of the blurred pixel
    float brightness = dot(sum.rgb, vec3(0.299, 0.587, 0.114));
    vec4 bloomColor = vec4(0.0);
    
    if(brightness > bloomThreshold) {
        bloomColor = sum;
    }

    // 3. APPLY BLOOM: Add the glowing highlights back to the original image
    vec3 finalColor = baseColor.rgb + (bloomColor.rgb * bloomIntensity);

    // 4. "AND ETC" - VIGNETTE: Darken the edges of the screen slightly
    float dist = distance(uv, vec2(0.5, 0.5));
    float vignette = smoothstep(0.85, 0.3, dist); 
    finalColor *= vignette;

    // 5. "AND ETC" - CONTRAST BOOST: Make the darks darker and lights pop
    finalColor = mix(finalColor, finalColor * finalColor * 1.2, 0.3);

    gl_FragColor = vec4(finalColor, baseColor.a);
}