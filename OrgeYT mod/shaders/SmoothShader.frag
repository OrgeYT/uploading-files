#pragma header

void main() {
    vec2 uv = openfl_TextureCoordv;
    
    // The blur offset distance
    float offset = 0.003; 
    
    // 9-tap blur box filter
    vec4 color = flixel_texture2D(bitmap, uv);
    color += flixel_texture2D(bitmap, uv + vec2(offset, 0.0));
    color += flixel_texture2D(bitmap, uv + vec2(-offset, 0.0));
    color += flixel_texture2D(bitmap, uv + vec2(0.0, offset));
    color += flixel_texture2D(bitmap, uv + vec2(0.0, -offset));
    color += flixel_texture2D(bitmap, uv + vec2(offset, offset));
    color += flixel_texture2D(bitmap, uv + vec2(-offset, offset));
    color += flixel_texture2D(bitmap, uv + vec2(offset, -offset));
    color += flixel_texture2D(bitmap, uv + vec2(-offset, -offset));
    
    gl_FragColor = color / 9.0;
}