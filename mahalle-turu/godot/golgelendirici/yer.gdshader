shader_type spatial;
// Yol, kaldırım, çim: doku dünya konumundan gelir, "kat" üst üste binen yüzeylerin titreşmesini önler.
render_mode skip_vertex_transform, cull_disabled;
uniform sampler2D renk : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_d : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 ton : source_color = vec3(1.0);
uniform float olcek = 4.0;
uniform float kat = 0.0;
uniform float puruz = 0.9;
varying vec3 dunya;
void vertex() {
	dunya = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz * (1.0 - kat * 0.0012);
	NORMAL = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	TANGENT = normalize((MODELVIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz);
	BINORMAL = normalize((MODELVIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz);
}
void fragment() {
	vec2 u = dunya.xz / olcek;
	float buyuk = texture(renk, u * 0.073).g;
	ALBEDO = texture(renk, u).rgb * ton * COLOR.rgb * mix(0.82, 1.16, buyuk);
	NORMAL_MAP = texture(normal_d, u).rgb;
	NORMAL_MAP_DEPTH = 0.8;
	ROUGHNESS = puruz;
	SPECULAR = 0.3;
}
