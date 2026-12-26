// Screen-space cutaway for the fixed orthographic view. Keep the base of each wall.
uniform vec3 actor = vec3(0.0,-100.0,0.0);
varying vec3 relative_view;

float occlusion(vec3 offset) {
	float distance_to_body = length(vec2(offset.x, max(abs(offset.y)-0.62,0.0)));
	return smoothstep(0.22,0.65,offset.z) * (1.0-smoothstep(0.67,1.38,distance_to_body));
}
float screen_dither(vec2 xy) {
	vec2 bit = mod(floor(xy),vec2(2.0));
	return 0.09 + 0.25*(2.0*mod(bit.x+bit.y,2.0)+bit.y);
}
