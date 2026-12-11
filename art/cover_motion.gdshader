shader_type canvas_item;
render_mode unshaded;

uniform float cycle_override = -1.0;

const float CYCLE_SECONDS = 8.0;
const vec2 ASPECT = vec2(1.7778, 1.0);

float area(vec2 point, vec2 center, vec2 radius) {
	float distance = length((point - center) / radius);
	return 1.0 - smoothstep(0.10, 1.0, distance);
}

float noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = fract(point);
	blend = blend * blend * (3.0 - 2.0 * blend);
	vec4 ids = dot(cell, vec2(127.1, 311.7)) + vec4(0.0, 127.1, 311.7, 438.8);
	vec4 corners = fract(sin(ids) * 43758.5453);
	return mix(mix(corners.x, corners.y, blend.x), mix(corners.z, corners.w, blend.x), blend.y);
}

float vapor(vec2 point, vec2 outlet, vec2 bounds, float progress, float seed) {
	float plume = 0.0;
	for (int i = 0; i < 3; i++) {
		float index = float(i);
		float age = fract(progress * 2.0 + index / 3.0 + seed);
		vec2 center = outlet + bounds * vec2(0.28 * age + 0.18 * sin(age * PI + index), -0.74 * age);
		vec2 radius = bounds * mix(0.28, 0.82, age);
		vec2 local_uv = (point - center) / radius;
		float volume = 1.0 - smoothstep(0.05, 1.0, length(local_uv));
		float turbulence = noise(local_uv * 2.7 + vec2(index * 11.3, age * 2.4)) * 0.64
			+ noise(local_uv * 6.6 + vec2(seed * 17.0, age * 4.2)) * 0.36;
		plume += volume * smoothstep(0.18, 0.78, turbulence) * pow(sin(age * PI), 1.35);
	}
	return plume;
}

float bubbles(vec2 point, vec2 base, float progress, float seed) {
	float layer = 0.0;
	for (int i = 0; i < 5; i++) {
		float index = float(i);
		float age = fract(progress * 2.0 + index * 0.207 + seed);
		vec2 center = base + vec2(0.018 * sin(index * 2.4 + age * TAU), -0.165 * age);
		float radius = mix(0.0024, 0.0051, fract(seed * 2.9 + index * 0.417));
		float dist = length((point - center) * ASPECT);
		float rim = (1.0 - smoothstep(radius * 0.90, radius * 1.20, dist))
			* smoothstep(radius * 0.47, radius * 0.82, dist);
		layer += rim * pow(sin(age * PI), 0.8);
	}
	return layer;
}

void fragment() {
	float progress = cycle_override < 0.0 ? fract(TIME / CYCLE_SECONDS) : fract(cycle_override);
	float phase = TAU * progress;
	float idle = sin(phase * 2.0 - 0.35);
	vec2 point = (UV - 0.5) * (0.989 + 0.005 * cos(phase)) + 0.5
		+ vec2(0.0038 * sin(phase), 0.0028 * sin(phase * 2.0));

	vec2 source = point;
	// Keep the legs planted. The plate armor and chest rise together.
	float breathing = area(point, vec2(0.625, 0.442), vec2(0.197, 0.184));
	source.y += 0.010 * idle * breathing;
	source.x -= 0.0038 * idle * breathing;
	float ears = area(point, vec2(0.527, 0.252), vec2(0.082, 0.115));
	source.x += 0.0065 * sin(phase * 3.0 + 0.85) * ears;

	// The broad tip swings around the root by the hind leg.
	float tail = area(point, vec2(0.925, 0.393), vec2(0.133, 0.260));
	source += vec2(0.014 * sin(phase - 0.7), 0.016 * cos(phase - 0.7)) * tail;
	float webbing = area(point, vec2(0.535, 0.830), vec2(0.128, 0.109));
	source.x += 0.0045 * sin(phase * 2.0 + point.y * 8.0) * webbing;
	source.y += 0.0040 * idle * webbing;

	float glass = area(point, vec2(0.813, 0.165), vec2(0.045, 0.112))
		+ area(point, vec2(0.925, 0.161), vec2(0.046, 0.112));
	source.x += glass * 0.0047 * sin(phase * 2.0 + point.y * 59.0);
	source.y += glass * 0.0060 * sin(phase + point.x * 11.0);

	vec3 paint = texture(TEXTURE, source).rgb;
	vec2 scanner = (point - vec2(0.560, 0.459)) * ASPECT;
	float ring = smoothstep(0.204, 0.238, length(scanner))
		* (1.0 - smoothstep(0.304, 0.341, length(scanner)));
	float sweep = pow(0.5 + 0.5 * cos(atan(scanner.y, scanner.x) - phase * 2.0), 9.0);
	float teal_ink = smoothstep(0.07, 0.33, min(paint.g, paint.b) - paint.r);
	paint = mix(paint, vec3(0.68, 1.0, 0.93), ring * sweep * teal_ink * 0.38);

	float air = bubbles(point, vec2(0.813, 0.246), progress, 0.13)
		+ bubbles(point, vec2(0.925, 0.245), progress, 0.62);
	paint = mix(paint, vec3(0.63, 0.99, 0.82), clamp(air * 0.72, 0.0, 0.87));
	float steam = vapor(point, vec2(0.293, 0.954), vec2(0.164, 0.133), progress, 0.09)
		+ vapor(point, vec2(0.313, 0.788), vec2(0.112, 0.135), progress, 0.58)
		+ vapor(point, vec2(0.918, 0.762), vec2(0.127, 0.113), progress, 0.30);
	paint = mix(paint, vec3(0.30, 0.77, 0.81), smoothstep(0.27, 0.67, steam) * 0.28);
	paint *= mix(0.86, 1.0, smoothstep(0.21, 0.39, point.x));

	COLOR = vec4(paint, 1.0);
}
