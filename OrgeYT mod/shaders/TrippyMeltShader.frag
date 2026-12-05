#pragma header

// NOTE: Even though I'm not giving you the Lua script, remember you 
// will need to pass this 'iTime' uniform from your Lua file 
// so the shader knows how to animate!
uniform float iTime;

// Helper function: Converts RGB color to HSV (Hue, Saturation, Value)
vec3 rgb2hsv(vec3 c) {
    vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
    vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
    vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
    float d = q.x - min(q.w, q.y);
    float e = 1.0e-10;
    return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

// Helper function: Converts HSV back to RGB
vec3 hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void main() {
    // Get the original screen coordinates
    vec2 uv = openfl_TextureCoordv;

    // ==========================================
    // 1. ZOOMING & CLONING
    // ==========================================
    // Move origin to the center of the screen
    uv -= 0.5;
    
    // Create a pulsing zoom effect (scales between 2.5 and 3.5)
    // A base scale of 3.0 perfectly sets up a 3x3 grid for your center, left, right, up, down clones.
    float zoom = 3.0 + sin(iTime * 2.0) * 0.5; 
    uv *= zoom;
    
    // Wrap the coordinates. This is what creates the clones!
    // Every time the UV goes past 1.0, it loops back to 0.0.
    uv = fract(uv + 0.5); 


    // ==========================================
    // 2. WAVING & MELTING
    // ==========================================
    // Waving: Shifts X left and right based on the Y coordinate and time
    uv.x += sin(uv.y * 15.0 + iTime * 4.0) * 0.03;
    
    // Melting: Pulls the Y coordinate downwards in a drippy pattern based on X
    float meltOffset = abs(sin(uv.x * 20.0 - iTime * 3.0)) * 0.05 + 
                       abs(sin(uv.x * 8.0 - iTime * 1.5)) * 0.04;
    uv.y -= meltOffset;


    // Fetch the pixel color at our new, crazy coordinates
    vec4 color = flixel_texture2D(bitmap, uv);


    // ==========================================
    // 3. COLORFUL (Rainbow Hue Shift)
    // ==========================================
    // Only apply color effects to visible pixels
    if (color.a > 0.0) { 
        vec3 hsv = rgb2hsv(color.rgb);
        
        // Shift the hue continuously over time and across the screen
        hsv.x += iTime * 0.6 + uv.x * 0.4 + uv.y * 0.4; 
        
        // Keep the hue value looping between 0.0 and 1.0
        hsv.x = fract(hsv.x); 
        
        // Boost the saturation slightly so the colors pop
        hsv.y = clamp(hsv.y * 1.3, 0.0, 1.0); 
        
        // Convert back to RGB
        color.rgb = hsv2rgb(hsv);
    }

    // Output the final distorted, colorful pixel!
    gl_FragColor = color;
}