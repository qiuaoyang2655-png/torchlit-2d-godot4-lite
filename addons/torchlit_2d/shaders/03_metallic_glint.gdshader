shader_type canvas_item;
// TorchLit 2D — 03 Metallic Glint
// Sweeping dual-band diagonal specular shine ideal for blades, coins, armor, and UI icons.

uniform vec4 glint_color : source_color = vec4(1.0, 0.98, 0.88, 1.0);
uniform float glint_intensity : hint_range(0.0, 2.5, 0.05) = 1.1;
uniform float glint_width : hint_range(0.02, 0.5, 0.01) = 0.14;
uniform float glint_softness : hint_range(0.005, 0.25, 0.005) = 0.04;
uniform float glint_angle_deg : hint_range(-85.0, 85.0, 1.0) = 32.0;
uniform float sweep_speed : hint_range(0.1, 4.0, 0.05) = 0.9;
uniform float pause_interval : hint_range(1.0, 5.0, 0.1) = 2.4;
uniform float secondary_band_strength : hint_range(0.0, 1.0, 0.05) = 0.45;
uniform float luminance_mask : hint_range(0.0, 1.0, 0.05) = 0.15;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);

	float rad = radians(glint_angle_deg);
	vec2 dir = vec2(cos(rad), sin(rad));
	float proj = dot(UV - vec2(0.5), dir);

	float phase = mod(TIME * sweep_speed, pause_interval);
	float sweep_pos = mix(-1.1, 1.1, clamp(phase, 0.0, 1.0));

	float d1 = abs(proj - sweep_pos);
	float band1 = 1.0 - smoothstep(glint_width * 0.5, glint_width * 0.5 + glint_softness, d1);

	float d2 = abs(proj - (sweep_pos - glint_width * 1.45));
	float band2 = (1.0 - smoothstep(glint_width * 0.22, glint_width * 0.22 + glint_softness, d2)) * secondary_band_strength;

	float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float mask = mix(1.0, smoothstep(0.08, 0.85, lum), luminance_mask);

	float shine = clamp((band1 + band2) * mask, 0.0, 1.5);
	vec3 final_rgb = tex.rgb + glint_color.rgb * shine * glint_intensity * glint_color.a;

	COLOR = vec4(final_rgb, tex.a) * v_modulate;
}
