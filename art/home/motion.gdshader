shader_type canvas_item;
render_mode unshaded;

const vec2 ASPECT = vec2(1.7778, 1.0);

float spot(vec2 pos, vec2 center, vec2 scale) {
	return 1.0 - smoothstep(0.0, 1.0, length((pos - center) / scale));
}

float bubbles(vec2 point, vec2 outlet, float seed, float height) {
	float bubbles_light = 0.0;
	for (int index = 0; index < 5; index++) {
		float layer = float(index);
		float age = fract(TIME * 0.35 + layer * 0.21 + seed);
		vec2 center = outlet + vec2(sin(age * 6.0 + layer * 1.9) * 0.012, -height * age);
		float radius = mix(0.002, 0.0046, fract(layer * 0.36 + seed));
		float distance = length((point - center) * ASPECT);
		float edge = 1.0 - smoothstep(radius * 0.27, radius * 0.46, abs(distance - radius));
		bubbles_light += edge * sin(age * PI);
	}
	return bubbles_light;
}

void fragment() {
	vec2 point = (UV - 0.5) * (0.994 + 0.003 * cos(TIME * 0.41)) + 0.5;
	float chest = spot(point, vec2(0.588, 0.520), vec2(0.093, 0.165));
	vec2 source = point + vec2(0.0, sin(TIME * 2.1) * chest * 0.0046);
	vec3 paint = texture(TEXTURE, source).rgb;
	vec2 center = (point - vec2(0.632, 0.425)) * ASPECT;
	float ring = 1.0 - smoothstep(0.014, 0.085, abs(length(center) - 0.247));
	float sweep = pow(0.5 + 0.5 * cos(atan(center.y, center.x) - TIME * 1.06), 8.0);
	float teal = smoothstep(0.09, 0.33, min(paint.g, paint.b) - paint.r);
	paint += vec3(0.14, 0.28, 0.24) * ring * sweep * teal;
	float air = bubbles(point, vec2(0.851, 0.305), 0.11, 0.131) + bubbles(point, vec2(0.942, 0.272), 0.52, 0.115);
	paint = mix(paint, vec3(0.68, 0.97, 0.88), min(1.0, air) * teal * 0.63);
	COLOR = vec4(paint, 1.0);
}
