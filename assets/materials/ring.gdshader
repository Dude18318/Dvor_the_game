shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec4 tint : source_color = vec4(1.0,0.05,0.03,0.3);
uniform float edge = 0.06;
void fragment(){
 float r = length(UV * 2.0 - 1.0);
 if (r > 1.0) discard;
 ALBEDO = tint.rgb;
 ALPHA = r > 1.0-edge ? 0.92 : tint.a;
}
