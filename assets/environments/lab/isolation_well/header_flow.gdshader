shader_type canvas_item;
render_mode unshaded;

#include "res://assets/environments/lab/isolation_well/wetland_palette.gdshaderinc"

uniform float flow_phase = 0.0;
uniform float pressure = 0.0;
varying vec2 frame_position;
varying vec4 vertex_tint;

void vertex() {
	frame_position = VERTEX;
	vertex_tint = COLOR;
}

void fragment() {
	// The hose hangs from two fixed collars. The crest expands only the rubber between them.
	float along = clamp((frame_position.x - 146.0) / 193.0, 0.0, 1.0);
	float belly = sin(PI * along);
	float centerline = 62.0 + 40.0 * belly;
	float distance_from_hose = frame_position.y - centerline;
	float band = 1.0 - smoothstep(7.0, 17.0, abs(distance_from_hose));
	float front = 1.0 - smoothstep(0.02, 0.23, abs(along - flow_phase));
	float pulse = front * band * belly * belly;
	float bend = pulse * (-3.4 - 3.1 * pressure - 0.26 * distance_from_hose);
	vec4 painted = texture(TEXTURE, UV + dFdy(UV) * bend) * vertex_tint;
	float gray = dot(painted.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 steel = wetland_grade(painted.rgb, 0.69, 1.0);
	float lit_hose = smoothstep(0.018, 0.12, painted.b - painted.g) * smoothstep(0.08, 0.25, gray);
	COLOR = vec4(mix(steel, vec3(0.39, 0.63, 0.77), pulse * lit_hose * 0.26), painted.a);
}
