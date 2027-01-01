shader_type spatial;
// Yağmurda yolun üstüne eklenen ikinci geçiş: su birikintileri evleri, lambaları ve gökyüzünü yansıtır.
render_mode skip_vertex_transform, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D ekran : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D derin : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D dalga : repeat_enable, filter_linear_mipmap;
uniform float kat = 0.0;
uniform float islak = 0.0;
uniform float damla = 0.0;
varying vec3 dunya;
void vertex() {
	dunya = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz * (1.0 - kat * 0.0012 - 0.0003);
	NORMAL = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
float h_(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n_(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h_(i), h_(i + vec2(1, 0)), f.x), mix(h_(i + vec2(0, 1)), h_(i + vec2(1, 1)), f.x), f.y); }
float birikinti(vec2 p) { return smoothstep(0.56, 0.66, n_(p * 0.33) * 0.62 + n_(p * 0.9 + 7.0) * 0.28 + n_(p * 3.1) * 0.10); } // iki gölgelendiricide aynı
vec3 yer(vec2 uv, mat4 ip) {
	float d = textureLod(derin, uv, 0.0).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 v = ip * vec4(vec3(uv, d) * 2.0 - 1.0, 1.0);
#else
	vec4 v = ip * vec4(uv * 2.0 - 1.0, d, 1.0);
#endif
	return v.xyz / v.w;
}
void fragment() {
	float uz = length(VERTEX);
	if (uz > 70.0) discard;
	float su = birikinti(dunya.xz) * islak; // birikinti
	vec2 n = (texture(dalga, dunya.xz * 0.35 + TIME * 0.02).rg - 0.5) * mix(0.10, 0.02, su);
	vec2 dz = dunya.xz * 3.0; float t = TIME * 1.6 + h_(floor(dz)) * 7.0; vec2 m = fract(dz) - 0.5 - 0.25 * (vec2(h_(floor(dz) + floor(t)), h_(floor(dz) + 9.0 + floor(t))) - 0.5); // damla halkası
	float hl = length(m); n += m / max(hl, 0.02) * sin((hl - fract(t) * 0.4) * 60.0) * smoothstep(0.06, 0.0, abs(hl - fract(t) * 0.4)) * (1.0 - fract(t)) * 0.10 * damla * step(uz, 14.0);
	vec3 N = normalize(NORMAL * (dot(NORMAL, -VERTEX) < 0.0 ? -1.0 : 1.0) + (VIEW_MATRIX * vec4(n.x, 0.0, n.y, 0.0)).xyz);
	vec3 g = normalize(VERTEX), r = reflect(g, N);
	float fr = mix(0.05, 1.0, pow(1.0 - max(dot(-g, N), 0.0), 4.0));
	vec3 p = VERTEX; float adim = 0.35 + uz * 0.02; vec3 c = vec3(0.0); float bul = 0.0;
	for (int i = 0; i < 14; i++) {
		p += r * adim; adim *= 1.32;
		vec4 q = PROJECTION_MATRIX * vec4(p, 1.0); if (q.w <= 0.0) break;
		vec2 uv = q.xy / q.w * 0.5 + 0.5;
		if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) break;
		float fark = yer(uv, INV_PROJECTION_MATRIX).z - p.z;
		if (fark > 0.0 && fark < adim * 1.6 + 0.3) {
			c = textureLod(ekran, uv, mix(2.5, 0.5, su)).rgb; bul = smoothstep(0.0, 0.10, min(min(uv.x, 1.0 - uv.x), 1.0 - uv.y)); break;
		}
	}
	ALBEDO = min(c, vec3(4.0));
	ALPHA = clamp(bul * fr * mix(0.28, 1.0, su) * islak * (1.0 - smoothstep(45.0, 70.0, uz)), 0.0, 0.92);
}
