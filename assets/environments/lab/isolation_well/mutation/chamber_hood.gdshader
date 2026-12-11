shader_type canvas_item;
render_mode unshaded;

uniform float chamber_power = 0.0;
uniform vec2 window_flash = vec2(0.0);
uniform float light_progress = 0.0;

float rounded_pane(vec2 point, vec2 extent, float curve) {
	vec2 q = abs(point) - extent + curve;
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - curve;
}

float hairline(vec2 point, vec2 start, vec2 end) {
	vec2 span = end - start;
	float progress = clamp(dot(point - start, span) / dot(span, span), 0.0, 1.0);
	float distance = length((point - mix(start, end, progress)) * vec2(1.0, 0.53));
	return 1.0 - smoothstep(0.0008, 0.0025, distance);
}

vec3 inspection_glass(vec2 point, float pulse, float direction) {
	float angled = point.x - point.y * 1.6;
	float reflected = 1.0 - smoothstep(0.011, 0.026, abs(angled + 0.032));
	float light_axis = mix(-0.14, 0.12, light_progress) * direction;
	float inside = 1.0 - smoothstep(0.012, 0.080, abs(angled - light_axis));
	float bright = clamp(chamber_power * (0.10 + 0.18 * inside) + pulse * (0.63 + 0.31 * inside), 0.0, 1.0);
	vec3 glass = mix(vec3(0.031, 0.075, 0.105), vec3(0.82, 0.96, 0.67), bright);
	float live_reflection = 1.0 - smoothstep(0.007, 0.024, abs(angled - light_axis));
	glass = mix(glass, vec3(0.99, 0.99, 0.82), live_reflection * pulse * 0.48);
	return mix(glass, vec3(0.92, 0.99, 0.90), reflected * (0.064 + pulse * 0.23));
}

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	vec3 ink = source.rgb;
	float brightness = dot(ink, vec3(0.22, 0.62, 0.16));
	float exposure = smoothstep(0.035, 0.47, brightness);
	vec3 steel = mix(vec3(0.031, 0.054, 0.085), vec3(0.39, 0.57, 0.66), exposure);

	float rubber = smoothstep(0.045, 0.135, ink.r - ink.g) * smoothstep(0.039, 0.17, ink.b - ink.g);
	steel = mix(steel, mix(vec3(0.09, 0.074, 0.08), vec3(0.44, 0.37, 0.33), exposure), rubber);
	float trim = smoothstep(0.15, 0.43, min(ink.g, ink.b) - ink.r);
	float shoulder_mark = smoothstep(0.397, 0.415, UV.y) * (1.0 - smoothstep(0.545, 0.559, UV.y))
		* (1.0 - smoothstep(0.16, 0.22, min(UV.x, 1.0 - UV.x)));
	vec3 metal_trim = mix(vec3(0.54, 0.62, 0.67), vec3(0.40, 0.29, 0.22), shoulder_mark);
	steel = mix(steel, metal_trim, trim * 0.85);
	float indicator = smoothstep(0.044, 0.30, ink.g - ink.b);
	steel = mix(steel, mix(vec3(0.09, 0.21, 0.17), vec3(0.60, 0.76, 0.41), exposure), indicator);

	// Keep the reflected edge narrow and let the chipped parts of the paint interrupt it.
	float painted_plate = smoothstep(0.10, 0.26, ink.b - ink.r) * smoothstep(0.13, 0.25, brightness) * (1.0 - trim);
	float shoulder = smoothstep(0.341, 0.361, UV.y) * (1.0 - smoothstep(0.489, 0.503, UV.y));
	float split = smoothstep(0.646, 0.664, UV.y) * (1.0 - smoothstep(0.761, 0.784, UV.y));
	float highlight_edge = 0.205 - (UV.y - 0.40) * 0.071;
	float stroke = 1.0 - smoothstep(0.006, 0.020, abs(UV.x - highlight_edge));
	float nick = 0.56 + 0.44 * step(0.22, fract(sin(floor(UV.y * 229.0) * 27.15) * 1563.32));
	steel = mix(steel, vec3(0.69, 0.77, 0.79), painted_plate * stroke * (shoulder + split) * nick * 0.47);

	float lower_band = smoothstep(0.836, 0.846, UV.y) * (1.0 - smoothstep(0.871, 0.878, UV.y));
	float band_edges = smoothstep(0.038, 0.055, UV.x) * (1.0 - smoothstep(0.946, 0.966, UV.x));
	steel = mix(steel, vec3(0.30, 0.23, 0.20), lower_band * band_edges * smoothstep(0.025, 0.12, brightness) * 0.68);

	float scratch = hairline(UV, vec2(0.704, 0.415), vec2(0.728, 0.430))
		+ hairline(UV, vec2(0.728, 0.430), vec2(0.734, 0.447))
		+ hairline(UV, vec2(0.248, 0.712), vec2(0.272, 0.704))
		+ hairline(UV, vec2(0.273, 0.706), vec2(0.283, 0.704))
		+ hairline(UV, vec2(0.728, 0.763), vec2(0.744, 0.749));
	steel = mix(steel, vec3(0.62, 0.67, 0.68), min(scratch, 1.0) * painted_plate * 0.40);

	vec2 left = (UV - vec2(0.380, 0.590)) * vec2(1.0, 0.5);
	vec2 right = (UV - vec2(0.618, 0.590)) * vec2(1.0, 0.5);
	const vec2 pane = vec2(0.103, 0.0185);
	float left_shape = rounded_pane(left, pane, 0.008);
	float right_shape = rounded_pane(right, pane, 0.008);
	float reflection = 1.0 - smoothstep(0.002, 0.043, min(left_shape, right_shape));
	steel = mix(steel, vec3(0.69, 0.86, 0.70), reflection * max(window_flash.x, window_flash.y) * 0.13);
	steel = mix(steel, inspection_glass(left, window_flash.x, 1.0), 1.0 - smoothstep(-0.001, 0.001, left_shape));
	steel = mix(steel, inspection_glass(right, window_flash.y, -1.0), 1.0 - smoothstep(-0.001, 0.001, right_shape));
	COLOR = vec4(steel, source.a);
}
