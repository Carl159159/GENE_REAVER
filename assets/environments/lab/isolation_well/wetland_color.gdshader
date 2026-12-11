shader_type canvas_item;
render_mode unshaded;

#include "res://assets/environments/lab/isolation_well/wetland_palette.gdshaderinc"

uniform float saturation = 0.69;
uniform float intensity = 1.0;

void fragment() {
	COLOR.rgb = wetland_grade(COLOR.rgb, saturation, intensity);
}
