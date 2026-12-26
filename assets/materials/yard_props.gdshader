shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D atlas : source_color, filter_nearest, repeat_disable;
uniform vec4 region;
uniform bool magenta = true;
uniform float tint = 1.0;

void fragment() {
	vec3 c = texture(atlas, (region.xy + UV * region.zw) / vec2(textureSize(atlas, 0))).rgb;
	float spill = magenta ? min(c.r,c.b) - c.g : c.g - max(c.r,c.b);
	if (spill > (magenta ? 0.20 : 0.19)) { discard; }
	if (magenta && spill > 0.025) {
		c.rb = min(c.rb, vec2(c.g+0.03));
	}
	if (!magenta) { c.g = min(c.g, max(c.r,c.b)+0.055); }
	ALBEDO = c * tint;
}
