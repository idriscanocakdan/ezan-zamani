shader_type spatial;
render_mode cull_disabled;
uniform sampler2D doku : source_color, filter_linear_mipmap_anisotropic;
varying float ton;
void vertex() {
	ton = COLOR.r;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX += vec3(sin(TIME * 1.3 + w.x * 0.6 + w.z), 0.0, cos(TIME * 1.1 + w.z * 0.7)) * 0.018 * VERTEX.y * 0.4;
}
void fragment() {
	vec4 c = texture(doku, UV);
	ALBEDO = c.rgb * ton * 1.75;
	ALPHA = c.a; ALPHA_SCISSOR_THRESHOLD = 0.42;
	ROUGHNESS = 0.8; SPECULAR = 0.15;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	BACKLIGHT = vec3(0.10, 0.15, 0.03);
}
