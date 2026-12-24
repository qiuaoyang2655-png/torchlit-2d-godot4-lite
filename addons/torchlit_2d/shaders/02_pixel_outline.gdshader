shader_type canvas_item;
// TorchLit 2D — 02 Pixel Outline
// Crisp 4-way or 8-way pixel-art silhouette outline with optional pulsing glow.
// Tip: add 1-2px transparent margin around tight sprite sheets to prevent clipping.

uniform vec4 outline_color : source_color = vec4(0.05, 0.05, 0.08, 1.0);
uniform float outline_width : hint_range(0.0, 6.0, 0.5) = 1.0;
uniform bool use_diagonal_samples = false;
uniform bool inner_outline = false;
uniform float alpha_threshold : hint_range(0.01, 0.99, 0.01) = 0.1;
uniform float pulse_speed : hint_range(0.0, 12.0, 0.25) = 0.0;
uniform float pulse_min_alpha : hint_range(0.0, 1.0, 0.05) = 0.35;

bool in_uv_bounds(vec2 uv) {
	return uv.x >= 0.0 && uv.x <= 1.0 && uv.y >= 0.0 && uv.y <= 1.0;
}

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * outline_width;

	float pulse = 1.0;
	if (pulse_speed > 0.0) {
		pulse = mix(pulse_min_alpha, 1.0, 0.5 + 0.5 * sin(TIME * pulse_speed));
	}

	float n_max = 0.0;
	float n_min = 1.0;

	vec2 uv_n = UV + vec2(0.0, -px.y);
	vec2 uv_s = UV + vec2(0.0, px.y);
	vec2 uv_w = UV + vec2(-px.x, 0.0);
	vec2 uv_e = UV + vec2(px.x, 0.0);

	float a_n = in_uv_bounds(uv_n) ? texture(TEXTURE, uv_n).a : 0.0;
	float a_s = in_uv_bounds(uv_s) ? texture(TEXTURE, uv_s).a : 0.0;
	float a_w = in_uv_bounds(uv_w) ? texture(TEXTURE, uv_w).a : 0.0;
	float a_e = in_uv_bounds(uv_e) ? texture(TEXTURE, uv_e).a : 0.0;

	n_max = max(max(a_n, a_s), max(a_w, a_e));
	n_min = min(min(a_n, a_s), min(a_w, a_e));

	if (use_diagonal_samples) {
		vec2 uv_nw = UV + vec2(-px.x, -px.y);
		vec2 uv_ne = UV + vec2(px.x, -px.y);
		vec2 uv_sw = UV + vec2(-px.x, px.y);
		vec2 uv_se = UV + vec2(px.x, px.y);
		float a_nw = in_uv_bounds(uv_nw) ? texture(TEXTURE, uv_nw).a : 0.0;
		float a_ne = in_uv_bounds(uv_ne) ? texture(TEXTURE, uv_ne).a : 0.0;
		float a_sw = in_uv_bounds(uv_sw) ? texture(TEXTURE, uv_sw).a : 0.0;
		float a_se = in_uv_bounds(uv_se) ? texture(TEXTURE, uv_se).a : 0.0;
		n_max = max(n_max, max(max(a_nw, a_ne), max(a_sw, a_se)));
		n_min = min(n_min, min(min(a_nw, a_ne), min(a_sw, a_se)));
	}

	vec4 out_col = tex;
	if (inner_outline) {
		if (tex.a >= alpha_threshold && n_min < alpha_threshold) {
			out_col = vec4(mix(tex.rgb, outline_color.rgb, outline_color.a * pulse), tex.a);
		}
	} else {
		if (tex.a < alpha_threshold && n_max >= alpha_threshold) {
			out_col = vec4(outline_color.rgb, outline_color.a * pulse);
		}
	}

	COLOR = out_col * v_modulate;
}
