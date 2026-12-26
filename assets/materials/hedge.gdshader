shader_type spatial;
render_mode cull_disabled;
#include "res://assets/materials/breeze.gdshaderinc"
uniform sampler2D leaves : source_color, filter_nearest, repeat_disable;
varying flat vec2 seed;
void vertex() {
	seed = MODEL_MATRIX[3].xz;
	VERTEX.x += 0.078 * (1.0-UV.y) * breeze(seed,TIME);
}
float random_cell(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031, .103, .0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
void fragment() {
	vec2 uv = floor(UV*vec2(42.,32.))/vec2(42.,32.);
	float r = random_cell(seed);
	float shade = random_cell(uv*42.+seed);
	float radius = length((uv-.5)*vec2(1.88,1.95));
	if (radius > .89+.17*shade) { discard; }
	vec2 atlas_uv = vec2(60.,105.) + vec2(uv.x*106.,uv.y*134.);
	vec3 c = texture(leaves,atlas_uv/vec2(textureSize(leaves,0))).rgb;
	if (min(c.r,c.b)-c.g>.14) { discard; }
	c *= vec3(.87,1.,.81) * (1.28-.42*uv.y+.25*r);
	vec2 cell = uv*vec2(8.,6.)+seed;
	float cluster = random_cell(floor(cell));
	vec2 petal = abs(fract(cell)-.5);
	if (cluster > .72 && petal.x+petal.y < .29 && uv.y < .8) {
		c = cluster > .88 ? vec3(.99,.87,.63) : vec3(.93,.42,.34);
	}
	ALBEDO = c;
}
