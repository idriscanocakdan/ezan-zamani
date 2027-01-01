shader_type spatial;
render_mode unshaded, shadows_disabled;
void fragment() { float s = step(0.5, fract(TIME * 2.2)); bool m = UV.x > 0.5; ALBEDO = m ? vec3(0.05, 0.2, 1.0) * mix(0.25, 3.5, s) : vec3(1.0, 0.04, 0.03) * mix(3.5, 0.25, s); }
