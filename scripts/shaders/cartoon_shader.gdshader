shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float outline_width : hint_range(0, 10) = 1.0;

// New Uniforms for Dot Customization
uniform vec4 dot_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float dot_size : hint_range(1.0, 100.0) = 50.0;
uniform float dot_opacity : hint_range(0.0, 1.0) = 0.5;

void fragment() {
	vec2 uv = UV;
	vec2 texture_pixel_size = TEXTURE_PIXEL_SIZE;
	vec4 sprite_color = texture(TEXTURE, uv);
	
	// --- 1. Solid Outline Logic ---
	float alpha = sprite_color.a;
	alpha += texture(TEXTURE, uv + vec2(0.0, outline_width) * texture_pixel_size).a;
	alpha += texture(TEXTURE, uv + vec2(0.0, -outline_width) * texture_pixel_size).a;
	alpha += texture(TEXTURE, uv + vec2(outline_width, 0.0) * texture_pixel_size).a;
	alpha += texture(TEXTURE, uv + vec2(-outline_width, 0.0) * texture_pixel_size).a;
	
// --- 2. Dot Matrix Logic ---
	vec2 grid_uv = FRAGCOORD.xy / dot_size;
	// This creates the dot mask (0.0 for dot, 1.0 for space)
	float dot_mask = step(0.5, distance(fract(grid_uv), vec2(0.5)));
	
	// Instead of multiplying, we mix the sprite color with the dot_color
	// When dot_mask is 0 (inside a dot), we show the dot_color
	vec3 dot_mix = mix(dot_color.rgb, sprite_color.rgb, dot_mask);
	
	// Apply the opacity so it's not a 100% harsh color swap
	vec3 final_rgb = mix(sprite_color.rgb, dot_mix, dot_opacity);
	
	// --- 3. Final Composition ---
	vec4 final_output = mix(outline_color, vec4(final_rgb, sprite_color.a), step(0.1, sprite_color.a));
	
	COLOR = vec4(final_output.rgb, clamp(alpha, 0.0, 1.0));
	
	if (sprite_color.a > 0.001) {
		COLOR = vec4(final_rgb, sprite_color.a);
	}
}
