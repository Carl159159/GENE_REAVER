shader_type canvas_item;

uniform vec4 sprite_bounds;
uniform vec2 root;
uniform vec2 outward;
uniform vec2 fade;
uniform float knee_drop = 0.0;
uniform vec4 pincer = vec4(0.0);
uniform float pincer_closure = 0.0;
varying vec2 part_position;
varying vec4 sprite_tint;

void vertex() {
	part_position = (VERTEX - sprite_bounds.xy) / sprite_bounds.zw;
	sprite_tint = COLOR;
}

float lower_pincer(vec2 point) {
	float separation = pincer.z - 0.16 * max(point.x - pincer.x, 0.0);
	return smoothstep(separation - 0.004, separation + 0.004, point.y)
		* smoothstep(pincer.x - 0.03, pincer.x + 0.11, point.x);
}

vec4 part_sample(sampler2D atlas, vec2 uv, vec2 point, vec2 span) {
	vec2 inside = step(vec2(0.0), point) * step(point, vec2(1.0));
	vec4 paint = texture(atlas, uv + (clamp(point, vec2(0.0), vec2(1.0)) - part_position) * span);
	paint.a *= inside.x * inside.y;
	return paint;
}

void fragment() {
	vec4 original = COLOR;
	vec2 span = sprite_bounds.zw * TEXTURE_PIXEL_SIZE;
	if (knee_drop > 0.0) {
		// Keep the hip and sole fixed. Lower the knee where it turns away from the pelvis.
		float offset_y = knee_drop * smoothstep(0.16, 0.76, part_position.x);
		vec2 source_point = vec2(part_position.x, (part_position.y - offset_y) / (1.0 - offset_y));
		original = part_sample(TEXTURE, UV, source_point, span) * sprite_tint;
	}
	if (pincer_closure > 0.001) {
		vec2 hinge = pincer.xy;
		vec2 delta = (part_position - hinge) * sprite_bounds.zw;
		float angle = pincer.w * pincer_closure;
		mat2 inverse_turn = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
		vec2 source_point = hinge + (inverse_turn * delta) / sprite_bounds.zw;
		vec4 moving = part_sample(TEXTURE, UV, source_point, span) * sprite_tint;
		moving.a *= lower_pincer(source_point);
		original.a *= 1.0 - lower_pincer(part_position);
		float overlap = moving.a * (1.0 - original.a);
		float alpha = original.a + overlap;
		original = vec4((original.rgb * original.a + moving.rgb * overlap) / max(alpha, 0.0001), alpha);
	}
	float distance_from_root = dot(part_position - root, outward);
	float body_weight = 1.0 - smoothstep(fade.x, fade.y, distance_from_root);
	float tone = dot(original.rgb, vec3(0.29, 0.59, 0.12));
	vec3 fur = mix(vec3(0.055, 0.046, 0.059), vec3(0.34, 0.30, 0.35), smoothstep(0.026, 0.62, tone));
	COLOR = vec4(mix(original.rgb, fur, body_weight * smoothstep(0.016, 0.10, tone)), original.a);
}
