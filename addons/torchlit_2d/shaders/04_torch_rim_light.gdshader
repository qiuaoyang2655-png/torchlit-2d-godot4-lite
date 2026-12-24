shader_type canvas_item;
// TorchLit 2D — 04 Torch Rim Light
// Directional pixel-edge rim light with organic torch flicker.
// Works standalone on any Sprite2D AND enhances real Godot 4 PointLight2D lighting.

uniform vec4 rim_color : source_color = vec4(1.0, 0.58, 0.18, 1.0);
uniform float rim_intensity : hint_range(0.0, 3.0, 0.05) = 1.35;
uniform float rim_thickness : hint_range(0.5, 4.0, 0.25) = 1.5;
uniform vec2 light_direction = vec2(-0.75, -0.65);
uniform float flicker_speed : hint_range(0.0, 18.0, 0.25) = 7.5;
uniform float flicker_strength : hint_range(0.0, 0.6, 0.02) = 0.22;
uniform float ambient_warmth : hint_range(0.0, 0.6, 0.02) = 0.12;
uniform float alpha_cutoff : hint_range(0.05, 0.95, 0.05) = 0.15;

bool in_uv_bounds(vec2 uv) {
	return uv.x >= 0.0 && uv.x <= 1.0 && uv.y >= 0.0 && uv.y <= 1.0;
}

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);

	vec2 dir = normalize(light_direction + vec2(0.0001));
	vec2 offset = dir * TEXTURE_PIXEL_SIZE * rim_thickness;

	vec2 uv_t = UV + offset;
	vec2 uv_f = UV + offset * 2.0;
	float a_toward = in_uv_bounds(uv_t) ? texture(TEXTURE, uv_t).a : 0.0;
	float a_far = in_uv_bounds(uv_f) ? texture(TEXTURE, uv_f).a : 0.0;
	float edge = clamp((1.0 - a_toward) * 0.75 + (1.0 - a_far) * 0.35, 0.0, 1.0);

	// Dual-sine organic flame flicker (zero texture lookup needed).
	float flicker = 1.0;
	if (flicker_speed > 0.0) {
		float w = sin(TIME * flicker_speed) * 0.6 + sin(TIME * flicker_speed * 2.37 + 1.4) * 0.4;
		flicker = 1.0 + w * flicker_strength;
	}

	float is_solid = step(alpha_cutoff, tex.a);
	float directional_bias = clamp(dot(normalize(UV - vec2(0.5) + vec2(0.0001)), dir) * 0.5 + 0.65, 0.0, 1.0);
	float rim = edge * is_solid * directional_bias * flicker * rim_intensity;

	vec3 warm_fill = rim_color.rgb * ambient_warmth * flicker * is_solid;
	vec3 final_rgb = tex.rgb + warm_fill + rim_color.rgb * rim * rim_color.a;

	COLOR = vec4(final_rgb, tex.a) * v_modulate;
}

void light() {
	float cNdotL = max(0.0, dot(NORMAL, LIGHT_DIRECTION));
	float wrap = clamp((dot(NORMAL, LIGHT_DIRECTION) + 0.35) / 1.35, 0.0, 1.0);
	vec3 lit = LIGHT_COLOR.rgb * COLOR.rgb * LIGHT_ENERGY * mix(cNdotL, wrap, 0.25);
	LIGHT = vec4(lit, LIGHT_COLOR.a);
}
