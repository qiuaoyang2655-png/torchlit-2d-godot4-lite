shader_type canvas_item;
// TorchLit 2D — 06 Hologram Ghost
// Sci-fi projection / spectral ghost with moving scanlines, slice jitter, and flicker.

uniform vec4 holo_color : source_color = vec4(0.18, 0.88, 1.0, 1.0);
uniform float tint_strength : hint_range(0.0, 1.0, 0.02) = 0.82;
uniform float alpha_scale : hint_range(0.1, 1.0, 0.02) = 0.72;
uniform float scanline_density : hint_range(20.0, 240.0, 2.0) = 96.0;
uniform float scanline_speed : hint_range(0.0, 12.0, 0.25) = 2.5;
uniform float scanline_strength : hint_range(0.0, 1.0, 0.02) = 0.38;
uniform float jitter_amount : hint_range(0.0, 0.08, 0.002) = 0.012;
uniform float jitter_frequency : hint_range(1.0, 24.0, 0.5) = 8.0;
uniform float chromatic_offset : hint_range(0.0, 0.02, 0.001) = 0.005;
uniform float flicker_strength : hint_range(0.0, 0.5, 0.02) = 0.14;

float rand_row(float y) {
	return fract(sin(y * 127.1 + floor(TIME * jitter_frequency) * 311.7) * 43758.5453);
}

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec2 uv = UV;

	float row = floor(uv.y * 28.0);
	float trig = step(0.88, rand_row(row));
	float shift = (rand_row(row + 19.3) - 0.5) * 2.0 * jitter_amount * trig;
	uv.x += shift;

	vec4 tex_c = texture(TEXTURE, clamp(uv, vec2(0.0), vec2(1.0)));
	float a_r = texture(TEXTURE, clamp(uv + vec2(chromatic_offset, 0.0), vec2(0.0), vec2(1.0))).a;
	float a_b = texture(TEXTURE, clamp(uv - vec2(chromatic_offset, 0.0), vec2(0.0), vec2(1.0))).a;

	float lum = dot(tex_c.rgb, vec3(0.299, 0.587, 0.114));
	float scan = 0.5 + 0.5 * sin((uv.y + TIME * scanline_speed * 0.05) * scanline_density * 6.28318);
	float scan_mod = mix(1.0 - scanline_strength, 1.0, scan);

	float flicker = 1.0 - flicker_strength * (0.5 + 0.5 * sin(TIME * 27.0) * sin(TIME * 7.3));
	float sweep = smoothstep(0.0, 0.12, 1.0 - abs(fract(uv.y - TIME * 0.45) - 0.5) * 2.0) * 0.35;

	vec3 tinted = mix(tex_c.rgb, holo_color.rgb * mix(0.45, 1.45, lum), tint_strength);
	tinted += vec3(a_r * 0.25, 0.0, a_b * 0.25) * holo_color.rgb;
	tinted += holo_color.rgb * sweep;

	float final_a = max(tex_c.a, max(a_r, a_b) * 0.4) * alpha_scale * scan_mod * flicker;
	COLOR = vec4(tinted * scan_mod, final_a) * v_modulate;
}
