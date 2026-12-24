shader_type canvas_item;
// TorchLit 2D — 05 Pixel Dissolve
// Quantized pixel-art dissolve with glowing burn edge and optional vertical rise.
// Animate dissolve_amount from 0.0 -> 1.0 for deaths, burns, or despawns.

uniform float dissolve_amount : hint_range(0.0, 1.0, 0.01) = 0.42;
uniform float pixel_density : hint_range(8.0, 128.0, 1.0) = 32.0;
uniform float edge_width : hint_range(0.01, 0.25, 0.005) = 0.09;
uniform vec4 edge_color_inner : source_color = vec4(1.0, 0.92, 0.45, 1.0);
uniform vec4 edge_color_outer : source_color = vec4(1.0, 0.25, 0.05, 1.0);
uniform float edge_glow : hint_range(1.0, 3.0, 0.05) = 1.65;
uniform float vertical_bias : hint_range(-1.0, 1.0, 0.05) = 0.25;
uniform float auto_animate_speed : hint_range(0.0, 2.0, 0.05) = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.53);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);

	vec2 grid_uv = floor(UV * pixel_density) / pixel_density;
	float n = value_noise(grid_uv * 9.0) * 0.65 + hash21(grid_uv * 43.0) * 0.35;
	float threshold_field = clamp(n + (1.0 - grid_uv.y - 0.5) * vertical_bias * 0.5, 0.0, 1.0);

	float prog = dissolve_amount;
	if (auto_animate_speed > 0.0) {
		prog = 0.5 + 0.5 * sin(TIME * auto_animate_speed);
	}

	float cutoff = mix(-edge_width, 1.0 + edge_width, prog);
	float alive = step(cutoff, threshold_field);
	float edge_t = clamp((threshold_field - cutoff) / max(edge_width, 0.001), 0.0, 1.0);
	float is_edge = alive * (1.0 - step(edge_width, threshold_field - cutoff));

	vec3 burn_rgb = mix(edge_color_outer.rgb, edge_color_inner.rgb, edge_t) * edge_glow;
	vec3 final_rgb = mix(tex.rgb, burn_rgb, is_edge);

	COLOR = vec4(final_rgb, tex.a * alive) * v_modulate;
}
