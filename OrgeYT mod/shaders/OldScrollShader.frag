#pragma header

uniform float iTime;

void main() {
    vec2 uv = openfl_TextureCoordv;

    // ==========================================
    // 1. SCROLLING & HORIZONTAL CLONES
    // ==========================================
    // Scale X to fit 2 clones side-by-side (adjust this number for more/fewer clones)
    uv.x *= 2.0;
    
    // Continuously shift X to the right over time, looping seamlessly using fract()
    uv.x = fract(uv.x - (iTime * 0.5));


    // ==========================================
    // 2. SLIGHT WAVING
    // ==========================================
    // A gentle horizontal wave distortion based on the Y position
    uv.y += sin(uv.x * 10.0 + iTime * 2.0) * 0.015;


    // Fetch the raw texture pixel
    vec4 color = flixel_texture2D(bitmap, uv);


    // ==========================================
    // 3. OLD TV / MONITOR LOOK
    // ==========================================
    if (color.a > 0.0) {
        // A. Subtle Scanlines
        float scanline = sin(openfl_TextureCoordv.y * 800.0) * 0.08;
        color.rgb -= scanline;

        // B. Old CRT Vignette (darkened corners)
        vec2 vignetteUV = openfl_TextureCoordv - 0.5;
        float vignette = 1.0 - dot(vignetteUV, vignetteUV) * 1.2;
        color.rgb *= clamp(vignette, 0.0, 1.0);

        // C. Desaturation / Aging (fades colors to a worn-out look)
        float gray = dot(color.rgb, vec3(0.299, 0.587, 0.114));
        // Mix 60% of the original color with 40% grayscale for that faded look
        color.rgb = mix(color.rgb, vec3(gray), 0.4); 
        
        // Slight warm/sepia tint to look aged
        color.rgb *= vec3(1.05, 1.0, 0.9); 
    }

    gl_FragColor = color;
}