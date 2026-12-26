shader_type spatial;
render_mode unshaded;
#include "res://assets/materials/interior_cut.gdshaderinc"
uniform int finish = 0;
uniform vec3 base : source_color;
varying vec3 point;
varying vec3 normal_world;

float grain(vec2 p) {
	vec3 a = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	a += dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
void vertex() {
	point = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	relative_view = mat3(VIEW_MATRIX) * (point-actor);
	normal_world = MODEL_NORMAL_MATRIX * NORMAL;
}
void fragment() {
	if (point.y > 0.16 && occlusion(relative_view) > screen_dither(FRAGCOORD.xy)) { discard; }
	vec3 c = base;
	vec2 p = point.xz;
	if (finish == 1) {
		// Stagger short parquet strips and alternate the grain direction.
		vec2 board = mat2(vec2(.707,.707),vec2(-.707,.707))*p*5.;
		vec2 cell = floor(board/4.);
		if (mod(cell.x+cell.y,2.)>.5) { board = board.yx; }
		vec2 f = fract(board/vec2(4.,1.));
		c *= .88+.25*grain(floor(board/vec2(4.,1.)));
		c *= .95+.09*grain(vec2(floor(board.y*14.),floor(board.x*.65)));
		if (f.y<.042 || f.x<.012) { c *= .72; }
	} else if (finish == 2 || finish == 3) {
		vec2 tile = p*2.4;
		vec2 f = abs(fract(tile)-.5);
		float d = max(f.x,f.y);
		if (finish == 2) {
			float r = f.x+f.y;
			if ((r < .5 && r > .34) || r < .12) { c *= vec3(.75,.64,.56); }
		} else { c *= .8+.24*grain(floor(tile)); }
		if (d>.474) { c *= .63; }
	} else if (finish == 4 || finish == 5) {
		vec2 wall = vec2(point.x+point.z,point.y);
		if (abs(normal_world.y)>.5) {
			c = vec3(.94,.88,.74);
		} else if (finish == 5 && point.y < 1.58) {
			vec2 tile = fract(wall*3.8);
			c = vec3(.84,.77,.61);
			if (min(tile.x,tile.y)<.045) { c *= .72; }
		} else {
			vec2 motif = wall*vec2(2.5,2.1);
			motif.x += floor(motif.y)*.5;
			vec2 f = abs(fract(motif)-.5);
			if (f.x+f.y*.65 < .081 || length(f-vec2(.076,.108)) < .039) { c *= .89; }
			c *= .84+.16*smoothstep(0.,1.6,point.y);
		}
		c *= normal_world.x>.5 ? .92 : 1.;
	}
	float n = grain(floor((point.xz+point.y)*50.));
	ALBEDO = c*(.969+n*.058);
}
