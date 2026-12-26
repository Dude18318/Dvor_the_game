shader_type spatial;

// Measure the distance to the viewing ray through the hero in metres.
// The orthographic camera keeps that distance independent of zoom.
uniform vec3 focus;
uniform vec4 tint : source_color;
uniform sampler2D facade : source_color, filter_nearest, repeat_enable, hint_default_white;
uniform vec2 uv_scale;
uniform vec2 uv_offset;

void fragment() {
	vec3 center = (VIEW_MATRIX * vec4(focus, 1.0)).xyz;
	if (VERTEX.z > center.z - 0.5) {
		float radius = length(VERTEX.xy - center.xy);
		float stipple = fract(dot(floor(FRAGCOORD.xy), vec2(0.375, 0.625)));
		if (radius < 2.3 + stipple * 0.55) discard;
	}
	ALBEDO = tint.rgb * texture(facade, UV * uv_scale + uv_offset).rgb;
	ROUGHNESS = 1.0;
}
