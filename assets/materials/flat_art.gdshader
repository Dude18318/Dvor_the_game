shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://assets/materials/interior_cut.gdshaderinc"
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
uniform vec4 region;
uniform float skew = 0.0;
uniform vec2 rug = vec2(0.0);
uniform bool mirror = false;

void vertex() {
	relative_view = mat3(VIEW_MATRIX) * ((MODEL_MATRIX * vec4(VERTEX,1.0)).xyz-actor);
}

void fragment() {
	if (occlusion(relative_view) > screen_dither(FRAGCOORD.xy)) { discard; }
	vec2 uv = UV;
	if (mirror) { uv.x = 1.0-uv.x; }
	if (rug.x > 0.0) {
		uv = vec2(uv.x*rug.x+(1.0-uv.y)*(1.0-rug.x),uv.x*rug.y+uv.y*(1.0-rug.y));
	} else {
		uv.y = (1.0-uv.x)*skew + uv.y*(1.0-skew);
	}
	vec3 c = texture(atlas,(region.xy+uv*region.zw)/vec2(textureSize(atlas,0))).rgb;
	float pink = min(c.r,c.b)-c.g;
	if (pink > .30) { discard; }
	if (pink > .065) { c.rb -= vec2(pink-.065); }
	ALBEDO = c;
}
