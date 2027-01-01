shader_type spatial;
// Yol, kaldırım, çim: doku dünya konumundan gelir, "kat" üst üste binen yüzeylerin titreşmesini önler.
render_mode skip_vertex_transform, cull_disabled;
uniform sampler2D renk : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_d : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 ton : source_color = vec3(1.0);
uniform float olcek = 4.0;
uniform float kat = 0.0;
uniform float puruz = 0.9;
uniform float soluk = 0.0;
uniform float islak = 0.0;
uniform bool catlakli = false;
uniform sampler2D catlak : repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool karisik = false;
uniform bool desenli = false; // meydan: gri taş içinde kırmızı kuşaklar
uniform sampler2D renk2 : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 dunya;
float h_(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n_(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h_(i), h_(i + vec2(1, 0)), f.x), mix(h_(i + vec2(0, 1)), h_(i + vec2(1, 1)), f.x), f.y); }
float birikinti(vec2 p) { return smoothstep(0.56, 0.66, n_(p * 0.33) * 0.62 + n_(p * 0.9 + 7.0) * 0.28 + n_(p * 3.1) * 0.10); } // iki gölgelendiricide aynı
void vertex() {
	dunya = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz * (1.0 - kat * 0.0012);
	NORMAL = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	TANGENT = normalize((MODELVIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz);
	BINORMAL = normalize((MODELVIEW_MATRIX * vec4(0.0, 0.0, -1.0, 0.0)).xyz);
}
void fragment() {
	vec2 u = dunya.xz / olcek;
	float buyuk = texture(renk, u * 0.073).g;
	vec3 r = texture(renk, u).rgb;
	r = mix(r, vec3(dot(r, vec3(0.35, 0.5, 0.15))), soluk) * ton;
	if (catlakli) { float cz = texture(catlak, u * 0.55).r * 2.0; r *= mix(1.0, cz, 0.75); r *= mix(0.80, 1.05, smoothstep(0.42, 0.5, texture(catlak, u * 0.021 + 0.3).r + (buyuk - 0.5) * 0.5)); }
	if (karisik) { float k = smoothstep(0.35, 0.65, COLOR.a + (buyuk - 0.35) * 0.9); r = mix(r, texture(renk2, u * 1.6).rgb * vec3(0.66, 0.92, 0.62), k); }
	if (desenli) {
		vec2 b = abs(fract(dunya.xz / 14.0) - 0.5) * 14.0; float ku = max(smoothstep(6.0, 6.05, b.x), smoothstep(6.0, 6.05, b.y));
		r = mix(r, r * vec3(1.02, 0.56, 0.47), ku);
	}
	ALBEDO = r * COLOR.rgb * mix(0.82, 1.16, buyuk);
	NORMAL_MAP = texture(normal_d, u).rgb;
	NORMAL_MAP_DEPTH = 0.8;
	float leke = smoothstep(0.52, 0.72, texture(renk, u * 0.19 + 0.37).g) * smoothstep(0.45, 0.6, buyuk); ALBEDO *= 1.0 - 0.22 * leke; // su lekesi, toz
	ROUGHNESS = puruz * (1.0 - 0.25 * leke);
	SPECULAR = 0.3;
	if (islak > 0.01) { // ıslak zemin koyulaşır, birikinti ayna gibi olur (yansıma: islak.gdshader)
		float su = birikinti(dunya.xz) * islak;
		ALBEDO *= mix(1.0, 0.62, islak) * mix(1.0, 0.72, su);
		ROUGHNESS = mix(mix(ROUGHNESS, 0.52, islak), 0.05, su); SPECULAR = mix(mix(0.3, 0.10, islak), 0.55, su);
		NORMAL_MAP_DEPTH = mix(0.8, 0.06, su);
	}
}
