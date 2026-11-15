shader_type canvas_item;

uniform bool cut_glass = false;
uniform vec4 glass_rect;

void fragment() {
	// The two atlas backgrounds are opaque; preserve the original source PNGs.
	vec3 pixel = texture(TEXTURE, UV).rgb * 255.0;
	float gothic_background = distance(pixel, vec3(7.0, 7.0, 7.0));
	float old_castle_background = distance(pixel, vec3(15.0, 34.0, 41.0));
	COLOR.a *= step(0.9, min(gothic_background, old_castle_background));
	if (cut_glass) {
		vec2 source_pixel = UV / TEXTURE_PIXEL_SIZE;
		bool inside = all(greaterThanEqual(source_pixel, glass_rect.xy))
			&& all(lessThan(source_pixel, glass_rect.xy + glass_rect.zw));
		if (inside && pixel.r > 220.0) {
			COLOR.a = 0.0;
		}
	}
}
