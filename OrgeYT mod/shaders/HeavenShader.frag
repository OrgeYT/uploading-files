#pragma header

uniform float iTime;

// Simple procedural noise helper for the clouds
float cloudNoise(vec2 uv) {
    return sin(uv.x * 4.0) * cos(uv.y * 4.0) + sin(uv.x * 2.0 + uv.y) * 0.5;
}

void main() {
    vec2 uv = openfl_TextureCoordv;
    vec4 color = flixel_texture2D(bitmap, uv);
    
    if (color.a > 0.0) {
        // 1. Divine Bloom/Glow Effect
        vec4 glow = vec4(0.0);
        float blurDist = 0.01;
        glow += flixel_texture2D(bitmap, uv + vec2(blurDist, blurDist));
        glow += flixel_texture2D(bitmap, uv + vec2(-blurDist, -blurDist));
        glow += flixel_texture2D(bitmap, uv + vec2(-blurDist, blurDist));
        glow += flixel_texture2D(bitmap, uv + vec2(blurDist, -blurDist));
        glow /= 4.0;
        
        // Add the glow back to make things bright and radiant
        color.rgb += glow.rgb * 0.4;
        
        // 2. Procedural Scrolling Clouds
        // Create two layers of scrolling noise for a moving cloud structure
        vec2 cloudUV1 = uv + vec2(iTime * 0.05, iTime * 0.02);
        vec2 cloudUV2 = uv - vec2(iTime * 0.03, -iTime * 0.04);
        
        float density = (cloudNoise(cloudUV1 * 2.0) + cloudNoise(cloudUV2 * 3.0)) * 0.5;
        density = clamp(density, 0.0, 1.0) * 0.3; // Limit opacity of clouds
        
        // Pure white cloud color
        vec3 cloudColor = vec3(1.0, 1.0, 1.0);
        
        // Mix clouds into the final frame
        color.rgb = mix(color.rgb, cloudColor, density);
        
        // 3. Heavenly Sky Lighting (Slight soft blue/golden tint)
        color.rgb *= vec3(0.95, 1.0, 1.05); // Boost blues slightly
        color.rgb += vec3(0.05, 0.05, 0.02); // Warm light injection
    }
    
    gl_FragColor = color;
}