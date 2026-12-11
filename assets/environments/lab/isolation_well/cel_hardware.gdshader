shader_type canvas_item;
render_mode unshaded;

#include "res://assets/environments/lab/isolation_well/wetland_palette.gdshaderinc"

uniform bool control_face = false;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

float luminance(vec3 color) {
	return dot(color, vec3(0.25, 0.62, 0.13));
}

float ink_band(float value) {
	float scaled = clamp(value, 0.0, 1.0) * 5.0;
	return (floor(scaled) + smoothstep(0.29, 0.68, fract(scaled))) / 5.0;
}

void fragment() {
	vec4 original = texture(TEXTURE, UV);
	vec2 footprint = max(vec2(length(dFdx(UV)), length(dFdy(UV))) * 2.3, TEXTURE_PIXEL_SIZE);
	vec4 left = texture(TEXTURE, UV - vec2(footprint.x, 0.0));
	vec4 right = texture(TEXTURE, UV + vec2(footprint.x, 0.0));
	vec4 top = texture(TEXTURE, UV - vec2(0.0, footprint.y));
	vec4 bottom = texture(TEXTURE, UV + vec2(0.0, footprint.y));
	vec3 average = (original.rgb * 2.0 + mix(original.rgb, left.rgb, left.a)
		+ mix(original.rgb, right.rgb, right.a) + mix(original.rgb, top.rgb, top.a)
		+ mix(original.rgb, bottom.rgb, bottom.a)) / 6.0;
	float soften = smoothstep(0.035, 0.16, luminance(original.rgb));
	vec3 paint = mix(original.rgb, average, soften * 0.78);

	float level = ink_band(luminance(paint));
	vec3 steel = mix(vec3(0.034, 0.064, 0.117), vec3(0.30, 0.55, 0.72), pow(level, 0.82));
	float red = paint.r - paint.b;
	float green = paint.g - max(paint.r, paint.b);
	float violet = min(paint.r, paint.b) - paint.g;
	float warm = smoothstep(0.16, 0.46, red) * smoothstep(0.37, 0.67, paint.r);
	float aqua = smoothstep(0.075, 0.26, min(paint.b, paint.g) - paint.r);
	float lime = max(smoothstep(0.05, 0.24, green), smoothstep(0.09, 0.27,
		min(paint.r, paint.g) - paint.b) * smoothstep(0.06, 0.20, paint.g - paint.r));
	float purple = smoothstep(0.03, 0.17, violet);
	vec3 enamel = mix(steel, mix(vec3(0.04, 0.19, 0.25), vec3(0.26, 0.76, 0.74), level), aqua);
	enamel = mix(enamel, mix(vec3(0.05, 0.22, 0.16), vec3(0.63, 0.95, 0.33), level), lime);
	enamel = mix(enamel, mix(vec3(0.10, 0.06, 0.25), vec3(0.60, 0.31, 0.87), level), purple);
	if (control_face) {
		vec3 active = mix(vec3(0.10, 0.28, 0.48), vec3(0.29, 0.92, 0.76), smoothstep(0.18, 0.92, level));
		enamel = mix(enamel, active, warm);
	}

	COLOR = vec4(wetland_grade(enamel, 0.76, 1.0), original.a) * tint;
}
