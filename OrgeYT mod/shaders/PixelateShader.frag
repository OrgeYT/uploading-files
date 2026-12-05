#pragma header

void main() {
    vec2 uv = openfl_TextureCoordv;
    
    // Adjust these numbers to change the pixel size (lower numbers = chunkier pixels)
    vec2 blocks = vec2(240.0, 135.0); 
    
    // Lock the coordinates to a grid
    uv = floor(uv * blocks) / blocks;
    
    gl_FragColor = flixel_texture2D(bitmap, uv);
}