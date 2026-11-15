shader_type canvas_item;

void fragment() {
	// The two atlas backgrounds are opaque; preserve the original source PNGs.
	vec3 pixel = texture(TEXTURE, UV).rgb * 255.0;
	float gothic_background = distance(pixel, vec3(7.0, 7.0, 7.0));
	float old_castle_background = distance(pixel, vec3(15.0, 34.0, 41.0));
	COLOR.a *= step(0.9, min(gothic_background, old_castle_background));
}
