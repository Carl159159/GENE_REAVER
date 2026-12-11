shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec4 ink = COLOR;
	float lightness = max(max(ink.r, ink.g), ink.b);
	COLOR = vec4(mix(vec3(0.12, 0.36, 0.72), vec3(0.72, 0.95, 1.0), lightness), ink.a);
}
