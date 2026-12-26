shader_type spatial;
uniform sampler2D grass : source_color, filter_nearest, repeat_enable;
uniform sampler2D worn : source_color, filter_nearest, repeat_enable;
uniform sampler2D dirt : source_color, filter_nearest, repeat_enable;
uniform bool path = false;
varying vec2 pos;
varying vec2 local;
void vertex() { local = VERTEX.xz; pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xz; }

float grain(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	q += dot(q, q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

void fragment() {
	vec2 p = floor(pos*20.0)/20.0;
	float detail = grain(p*20.0);
	float noise = grain(floor(p*4.0))*0.36 + detail*0.64;
	float patch = sin(p.x*0.91 + sin(p.y)) + sin(p.y*1.3+p.x*.5);
	if (path) {
		float drift = 0.17*sin(local.y*.81) + 0.11*sin(local.y*1.57);
		float edge = abs(local.x + drift) + patch*.063;
		if (edge > .13+noise*.52) { discard; }
		ALBEDO = texture(dirt,p/6.0).rgb * vec3(.72,.72,.68) * (.86+detail*.23);
	} else {
		vec3 a = texture(grass,p/13.0).rgb;
		vec3 b = texture(worn,p/10.0).rgb;
		ALBEDO = mix(a,b,smoothstep(.28,1.85,patch+noise*.62)) * vec3(.74,.8,.72) * (.92+detail*.14);
	}
	ROUGHNESS = 1.0;
}
