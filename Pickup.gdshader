shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1.0, 0.9, 0.3, 1.0); // Warm gold glow
uniform float outline_width : hint_range(0.0, 5.0) = 1.0;
uniform float pulse_speed : hint_range(0.0, 10.0) = 3.0;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	vec2 ps = TEXTURE_PIXEL_SIZE * outline_width;

	float alpha = col.a;
	alpha = max(alpha, texture(TEXTURE, UV + vec2(-ps.x, 0.0)).a);
	alpha = max(alpha, texture(TEXTURE, UV + vec2(ps.x, 0.0)).a);
	alpha = max(alpha, texture(TEXTURE, UV + vec2(0.0, -ps.y)).a);
	alpha = max(alpha, texture(TEXTURE, UV + vec2(0.0, ps.y)).a);
	alpha = max(alpha, texture(TEXTURE, UV + vec2(-ps.x, -ps.y)).a);
	alpha = max(alpha, texture(TEXTURE, UV + vec2(ps.x, -ps.y)).a);
	alpha = max(alpha, texture(TEXTURE, UV + vec2(-ps.x, ps.y)).a);
	alpha = max(alpha, texture(TEXTURE, UV + vec2(ps.x, ps.y)).a);

	float pulse = 0.65 + 0.35 * sin(TIME * pulse_speed);
	vec4 glow = vec4(outline_color.rgb * 1.4, outline_color.a * pulse);

	COLOR = mix(glow, col, col.a);
	COLOR.a = max(col.a, (alpha - col.a) * glow.a);
}