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
	float ay = fract(sin(dot(floor(UV * 3.0) + ton * 37.0, vec2(12.9, 78.2))) * 43758.5);
	ALBEDO = c.rgb * 1.7 * mix(vec3(0.86, 0.95, 0.80), vec3(1.14, 1.06, 0.82), ay) * mix(0.8, 1.0, ton);
	AO = clamp(ton * ton * 1.1, 0.15, 1.0); AO_LIGHT_AFFECT = 0.5;
	vec2 px = UV * vec2(textureSize(doku, 0)); float mip = max(0.0, 0.5 * log2(max(dot(dFdx(px), dFdx(px)), dot(dFdy(px), dFdy(px)))));
	ALPHA = c.a * (1.0 + mip * 0.25); // uzakta yapraklar seyrelmesin
	 ALPHA_SCISSOR_THRESHOLD = 0.42;
	ROUGHNESS = 0.8; SPECULAR = 0.15;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	BACKLIGHT = vec3(0.18, 0.24, 0.05);
}
