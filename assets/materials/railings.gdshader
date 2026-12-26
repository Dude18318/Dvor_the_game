shader_type spatial;
render_mode cull_disabled;
varying vec2 local;
void vertex() { local = VERTEX.xy; }
void fragment() {
	float x = abs(fract(local.x*5.0)-.5);
	float y = abs(local.y);
	float frame = abs(fract(local.x*.5)-.5);
	if (x>.105 && abs(y-.27)>.033 && frame>.022 && abs(y-.19)>.017) {discard;}
	ALBEDO = vec3(.17,.37,.265) * (1.0 + .19*sign(local.y) + .18*step(.06,x));
}
