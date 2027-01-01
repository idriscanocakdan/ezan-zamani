shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;
// Temas gölgesi: duvar dibini ve araba altını yere oturtur.
void vertex() { POSITION = PROJECTION_MATRIX * vec4((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz * (1.0 - 6.0 * 0.0012), 1.0); }
void fragment() { ALBEDO = vec3(0.012, 0.014, 0.02); ALPHA = COLOR.a; }
