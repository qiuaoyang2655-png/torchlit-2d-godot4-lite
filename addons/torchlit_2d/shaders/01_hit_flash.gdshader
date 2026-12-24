shader_type canvas_item;
// TorchLit 2D — 01 Hit Flash
// Clean impact flash for damage ticks, crits, and parry cues.
// Supports solid tint blend, pulse oscillation, and HDR brightness boost.

uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float flash_amount : hint_range(0.0, 1.0, 0.01) = 0.85;
uniform float brightness_boost : hint_range(1.0, 3.0, 0.05) = 1.25;
uniform float pulse_speed : hint_range(0.0, 20.0, 0.5) = 0.0;
uniform float edge_softness : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform bool preserve_luminance = false;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);

	float pulse = 1.0;
	if (pulse_speed > 0.0) {
		pulse = 0.5 + 0.5 * sin(TIME * pulse_speed);
	}

	float amt = clamp(flash_amount * pulse, 0.0, 1.0);
	float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));

	vec3 target_rgb = flash_color.rgb * brightness_boost;
	if (preserve_luminance) {
		target_rgb *= mix(0.65, 1.35, lum);
	}

	if (edge_softness > 0.0) {
		float edge = smoothstep(0.0, edge_softness, tex.a);
		amt *= mix(1.0, edge, 0.5);
	}

	vec3 final_rgb = mix(tex.rgb, target_rgb, amt * flash_color.a);
	COLOR = vec4(final_rgb, tex.a) * v_modulate;
}
