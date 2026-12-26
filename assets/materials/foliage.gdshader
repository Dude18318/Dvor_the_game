shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://assets/materials/breeze.gdshaderinc"

uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
uniform bool laundry = false;
uniform float tint = 0.87;
varying flat vec2 origin;

void vertex() {
	vec2 location = MODEL_MATRIX[3].xz;
	float x = UV.x;
	float height = 1.0 - UV.y;
	float wind = breeze(location, TIME);
	if (laundry) {
		// The rope runs from (401,180) to (606,270) in the second cell.
		origin = vec2(336.0, 9.0);
		float below = UV.y - (0.48 + 0.26 * (x - 0.19) / 0.61 + 0.05 * sin((x-0.19)*5.15));
		float fabric = smoothstep(0.245,0.32,x) * (1.0-smoothstep(0.67,0.75,x));
		float hem = smoothstep(0.0,0.148,below) * fabric;
		float flutter = sin(TIME * 4.65 - x * 22.0 - below * 10.0);
		float lift = hem * (0.22 + 0.27 * wind + 0.083 * flutter);
		VERTEX.x -= lift;
		VERTEX.y += lift * lift * 0.66;
		VERTEX.z += hem * 0.12 * flutter;
		float crown = smoothstep(0.0, 0.50, -below);
		VERTEX.x += 0.16 * crown * breeze(location + vec2(x * 4.0,0.0), TIME);
	} else {
		// Pick a stable silhouette so the trunk never jumps between frames.
		float cell = mod(floor(location.x * 1.37 + location.y * 2.41), 8.0);
		vec4 centres = vec4(114.0, 464.0, 801.0, 1136.0);
		origin = vec2(centres[int(mod(cell,4.0))] - 69.0, 12.0 + floor(cell/4.0)*378.0);
		float bend = smoothstep(0.18, 1.0, height);
		float rustle = sin(14.0*height + 3.6*TIME + location.x);
		VERTEX.x += bend * (0.33*wind + 0.033*rustle);
		VERTEX.z += bend * 0.09 * wind;
	}
}

void fragment() {
	vec2 size = laundry ? vec2(336.0,355.0) : vec2(138.0,352.0);
	vec3 c = texture(atlas, (origin + UV * size) / vec2(textureSize(atlas,0))).rgb;
	float spill = min(c.r,c.b)-c.g;
	if (spill > 0.23 || (c.r > 0.66 && c.b > 0.65 && c.g < 0.38)) { discard; }
	if (spill > 0.05) { c.rb -= vec2(spill-0.05); }
	ALBEDO = c * tint;
}
