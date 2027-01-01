shader_type spatial;
// Irmak, göl ve deniz. COLOR.rg akış yönü (0.5 = durgun), COLOR.b deniz payı.
render_mode skip_vertex_transform, cull_disabled, shadows_disabled;
uniform sampler2D dalga : hint_normal, repeat_enable, filter_linear_mipmap;
varying vec3 dunya;
void vertex() {
	dunya = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 v = VERTEX; v.y += COLOR.b * (sin(dunya.x * 0.11 + TIME * 0.9) + sin(dunya.z * 0.16 + TIME * 1.2)) * 0.10;
	VERTEX = (MODELVIEW_MATRIX * vec4(v, 1.0)).xyz * 0.9982;
	NORMAL = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	TANGENT = normalize((MODELVIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz);
	BINORMAL = normalize((MODELVIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz);
}
void fragment() {
	float uzak = length(VERTEX);
	vec2 a = (COLOR.rg - 0.5) * 2.0, u = dunya.xz;
	vec2 n1 = texture(dalga, u / 6.0 - a * TIME * 0.30 + vec2(TIME * 0.012)).rg;
	vec2 n2 = texture(dalga, u / 15.0 - a * TIME * 0.11 - vec2(TIME * 0.016, TIME * 0.010)).rg;
	vec2 n3 = texture(dalga, u / 70.0 + vec2(TIME * 0.004)).rg;
	vec2 n = (n1 + n2 + n3) / 3.0;
	float kopuk = smoothstep(0.60, 0.70, n1.x * 0.5 + n2.y * 0.5) * clamp(length(a) * 1.4, 0.0, 1.0);
	ALBEDO = mix(mix(vec3(0.045, 0.13, 0.12), vec3(0.012, 0.10, 0.17), COLOR.b), vec3(0.72, 0.80, 0.80), kopuk * 0.55 / (1.0 + uzak / 90.0));
	NORMAL_MAP = vec3(n, 1.0); NORMAL_MAP_DEPTH = 1.3 / (1.0 + uzak / 45.0);
	ROUGHNESS = 0.10 + kopuk * 0.5 + clamp(uzak / 600.0, 0.0, 0.25); SPECULAR = 0.55;
}
