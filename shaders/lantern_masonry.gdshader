shader_type canvas_item;

void fragment() {
	vec2 patch_uv = (UV - REGION_RECT.xy) / REGION_RECT.zw;
	float edge = length(patch_uv * 2.0 - 1.0);
	float stone = step(0.9, distance(texture(TEXTURE, UV).rgb * 255.0, vec3(7.0)));
	COLOR.a *= stone * (1.0 - smoothstep(0.4, 1.0, edge));
}
