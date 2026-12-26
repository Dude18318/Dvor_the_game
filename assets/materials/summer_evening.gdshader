shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float softness : hint_range(0.0, 1.0) = 0.54;
uniform float warmth : hint_range(0.0, 1.5) = 0.95;
uniform float diffusion : hint_range(0.0, 0.5) = 0.18;
uniform float vignette : hint_range(0.0, 0.4) = 0.17;

float brightness(vec3 color) {
	return dot(color, vec3(0.2126, 0.7152, 0.0722));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 step_uv = SCREEN_PIXEL_SIZE * 0.65;
	vec3 base = textureLod(screen, uv, 0.0).rgb;
	vec3 nearby = 0.25 * (
		textureLod(screen, uv + step_uv, 0.0).rgb +
		textureLod(screen, uv - step_uv, 0.0).rgb +
		textureLod(screen, uv + vec2(step_uv.x, -step_uv.y), 0.0).rgb +
		textureLod(screen, uv + vec2(-step_uv.x, step_uv.y), 0.0).rgb);
	// Keep the dark outlines of sprites while taking the harshness out of fine detail.
	float edge = abs(brightness(base - nearby));
	vec3 color = mix(base, nearby, softness * (1.0 - 0.7 * smoothstep(0.09, 0.36, edge)));
	float light = brightness(color);
	vec3 haze = textureLod(screen, uv, 3.5).rgb;
	float sun = smoothstep(0.37, 0.85, light);
	float shade = 1.0 - smoothstep(0.15, 0.58, light);
	color = mix(vec3(light), color, 0.93);
	color += warmth * (sun * vec3(0.085, 0.017, -0.074) + shade * vec3(0.023, 0.021, 0.077));
	color += diffusion * smoothstep(0.45, 0.86, brightness(haze)) * haze * (1.0 - color);
	// Roll off the palest concrete and lift the deepest blacks.
	color = color * 0.935 + vec3(0.021, 0.012, 0.022);
	vec2 centered = (uv - 0.5) * 2.0;
	float corners = smoothstep(0.18, 1.95, dot(centered, centered));
	color *= 1.0 - vignette * corners;
	COLOR = vec4(color, 1.0);
}
