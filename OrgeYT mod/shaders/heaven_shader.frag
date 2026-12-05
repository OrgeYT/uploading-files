#pragma header
uniform float iTime;
uniform float uPulse; // Sent from our Lua script on the beat

void main() {
    vec2 uv = openfl_TextureCoordv;
    
    // ----------------------------------------------------
    // 1. SCREEN WARP (Slightly enhanced by the pulse!)
    // ----------------------------------------------------
    vec2 warpedUV = uv;
    // The wave becomes a tiny bit more dynamic when a pulse hits
    float waveStrength = 0.005 + (uPulse * 0.003); 
    warpedUV.x += sin(uv.y * 8.0 + iTime * 2.0) * waveStrength; 
    warpedUV.y += cos(uv.x * 8.0 + iTime * 1.8) * waveStrength;
    
    vec4 baseColor = flixel_texture2D(bitmap, warpedUV);

    // ----------------------------------------------------
    // 2. GOD RAYS (Exposure reactive to the pulse)
    // ----------------------------------------------------
    vec2 lightOrigin = vec2(0.5, -0.2); 
    vec2 delta = uv - lightOrigin;

    vec4 rays = vec4(0.0);
    float illuminationDecay = 1.0;
    float weight = 0.04;  
    float decay = 0.92;   
    
    // Baseline exposure is 0.2, but swells upwards when uPulse triggers
    float exposure = 0.18 + (uPulse * 0.52); 

    vec2 rayUv = warpedUV; 
    
    for(int i = 0; i < 16; i++) {
        rayUv -= delta * 0.04; 
        vec4 sampleColor = flixel_texture2D(bitmap, rayUv);
        float luma = dot(sampleColor.rgb, vec3(0.299, 0.587, 0.114));
        
        // We lower the threshold slightly during a pulse so more light floods through
        float threshold = max(0.4, 0.7 - (uPulse * 0.3));
        vec4 highlight = sampleColor * smoothstep(threshold, 1.0, luma);

        highlight *= illuminationDecay * weight;
        rays += highlight;
        illuminationDecay *= decay;
    }

    // ----------------------------------------------------
    // 3. PASSING WAVES OF LIGHT
    // ----------------------------------------------------
    float wave1 = sin(uv.x * 12.0 + uv.y * 12.0 - iTime * 2.5);
    float wave2 = sin(uv.x * 18.0 - uv.y * 6.0 + iTime * 1.5);
    float lightWaves = (wave1 + wave2) * 0.5;
    
    lightWaves = smoothstep(0.85, 1.0, lightWaves) * 0.12; 
    vec3 passingLightColor = vec3(1.0, 0.98, 0.9) * lightWaves;

    // ----------------------------------------------------
    // 4. COMPOSITING
    // ----------------------------------------------------
    vec4 finalOutput = baseColor + (rays * exposure);
    finalOutput.rgb += passingLightColor;
    
    // Ethereal breathing glow mixed with a golden burst from the pulse
    float breath = (sin(iTime * 1.5) * 0.5 + 0.5) * 0.04; 
    vec3 atmosphericGlow = vec3(1.0, 0.94, 0.82) * (breath + (uPulse * 0.15));
    finalOutput.rgb += atmosphericGlow;

    finalOutput.a = baseColor.a;
    gl_FragColor = finalOutput;
}