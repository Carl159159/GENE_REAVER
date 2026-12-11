vec3 wetland_grade(vec3 paint, float saturation, float intensity) {
	float value = dot(paint, vec3(0.2126, 0.7152, 0.0722));
	vec3 slate = value * vec3(0.91, 1.01, 1.08);
	return mix(slate, paint, saturation) * intensity;
}
