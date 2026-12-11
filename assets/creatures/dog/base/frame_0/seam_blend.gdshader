shader_type canvas_item;

uniform vec2 direction = vec2(0.0, 1.0);
uniform vec2 limits = vec2(0.09, 0.48);
uniform vec3 fur_light : source_color = vec3(0.34, 0.30, 0.35);
uniform vec3 fur_shadow : source_color = vec3(0.23, 0.20, 0.25);
uniform float fade_edge = 1.0;
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 art = texture(TEXTURE, UV);
	float travel = dot(UV, direction);
	float edge = smoothstep(limits.x, limits.y, travel);
	float light = smoothstep(0.035, 0.60, dot(art.rgb, vec3(0.28, 0.61, 0.11)));
	vec3 root = mix(fur_shadow, fur_light, light);
	vec3 color = mix(root, art.rgb, edge);
	float alpha = art.a * mix(1.0, smoothstep(0.0, 0.42, edge), fade_edge);
	COLOR = vec4(color, alpha) * tint;
}
