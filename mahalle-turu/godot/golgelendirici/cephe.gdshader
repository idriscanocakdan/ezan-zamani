shader_type spatial;
// Cephe: UV metre cinsinden (x duvar boyunca, y yerden yukarı), UV2 = duvar boyu, bina boyu. COLOR.a < 0.5 ise altı dükkân.
uniform sampler2D siva : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D siva_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float gece = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float kutu(vec2 p, vec2 a, vec2 b, vec2 e) { vec2 q = smoothstep(a - e, a + e, p) * (1.0 - smoothstep(b - e, b + e, p)); return q.x * q.y; }
varying flat vec3 tohum;
void vertex() { tohum = vec3(floor(UV2.x * 7.0), floor(UV2.y * 5.0), floor(COLOR.r * 60.0)); }
void fragment() {
	vec2 e = max(fwidth(UV), vec2(0.004));
	float uzak = clamp(max(e.x, e.y) * 2.2, 0.0, 1.0);
	float n = max(1.0, floor(UV2.x / 2.9)), gen = UV2.x / n, goz = floor(UV.x / gen);
	float altk = 3.5, kat = UV.y < altk ? 0.0 : 1.0 + floor((UV.y - altk) / 3.0);
	vec2 p = vec2(UV.x - goz * gen - gen * 0.5, kat < 0.5 ? UV.y : mod(UV.y - altk, 3.0));
	float r = h(vec2(goz, kat) + tohum.xy), rb = h(tohum.xz);
	bool dukkan = COLOR.a < 0.5 && kat < 0.5;
	vec3 duvar = pow(COLOR.rgb, vec3(2.2)) * 0.92 * (texture(siva, UV * 0.28).rgb * 0.5 + 0.62);
	duvar *= mix(0.74, 1.0, smoothstep(0.0, 1.3, UV.y)); // zemine yakın kir
	duvar *= 1.0 - 0.10 * texture(siva, UV * vec2(0.13, 0.021)).r * smoothstep(UV2.y - 5.0, UV2.y, UV.y);
	float cam = 0.0, cer = 0.0, derin = 0.0; vec3 ic = vec3(0.05, 0.065, 0.08); float isik = 0.0;
	bool ust = UV.y > UV2.y - 0.45;
	if (!ust && UV2.x > 1.8) {
		if (dukkan) {
			float w = gen * 0.5 - 0.14;
			float dis = kutu(p, vec2(-w, 0.28), vec2(w, 2.62), e);
			cam = kutu(p, vec2(-w + 0.07, 0.36), vec2(w - 0.07, 2.54), e) * (1.0 - kutu(p, vec2(-0.03, 0.3), vec2(0.03, 2.6), e));
			cer = dis - cam;
			float raf = step(0.5, fract(p.y * 1.55)) * step(0.35, h(floor(vec2(p.x * 5.5, p.y * 1.55)) + tohum.yx));
			ic = mix(vec3(0.16, 0.14, 0.12), 0.38 * vec3(h(vec2(goz, 1.0) + floor(p * 5.5)), h(vec2(goz, 2.0) + floor(p * 5.5)), h(vec2(goz, 3.0) + floor(p * 5.5))), raf * (1.0 - uzak));
			ic = mix(vec3(dot(ic, vec3(0.33))) * vec3(1.1, 1.0, 0.88), ic, 0.35);
			isik = 0.35;
			duvar = mix(duvar, vec3(0.30, 0.29, 0.28), 0.7);
		} else {
			float w = rb > 0.5 ? 0.62 : 0.8, a = rb > 0.72 ? 0.3 : 0.92;
			if (kat < 0.5) a = 1.15;
			float b = 2.35;
			if (kat < 0.5 && goz == floor(n * 0.5)) { a = 0.05; w = 0.62; }
			float dis = kutu(p, vec2(-w, a), vec2(w, b), e);
			cam = kutu(p, vec2(-w + 0.07, a + 0.07), vec2(w - 0.07, b - 0.07), e) * (1.0 - kutu(p, vec2(-0.03, a), vec2(0.03, b), e));
			cer = dis - cam;
			derin = dis * (1.0 - smoothstep(b - 0.26, b - 0.07, p.y) * 0.0) ;
			float perde = smoothstep(0.25, 0.3, r) * step(mix(0.1, 0.7, r) * w, abs(p.x));
			ic = mix(ic, vec3(0.62, 0.58, 0.5) * (0.75 + 0.25 * sin(p.x * 60.0) * (1.0 - uzak)), perde * 0.55);
			if (r > 0.86) { ic = vec3(0.55, 0.54, 0.5) * (0.85 + 0.15 * step(0.5, fract(p.y * 16.0))); cam *= 0.4; cer = dis - cam; } // panjur
			float pervaz = kutu(p, vec2(-w - 0.1, a - 0.1), vec2(w + 0.1, a), e);
			duvar = mix(duvar, vec3(0.74, 0.72, 0.68), pervaz);
			duvar *= 1.0 - 0.45 * kutu(p, vec2(-w - 0.02, b - 0.02), vec2(w + 0.05, b + 0.05), e);
			isik = step(0.62, h(vec2(kat, goz) + tohum.zy));
			if (kat > 0.5) duvar *= 1.0 - 0.16 * kutu(vec2(0.0, p.y), vec2(-1.0, 0.0), vec2(1.0, 0.1), e);
		}
	} else if (ust) duvar *= 0.9;
	float golge = 1.0 - 0.5 * smoothstep(0.0, 0.3, p.y - (dukkan ? 2.3 : 2.05)) * (cam);
	ALBEDO = mix(mix(duvar, rb > 0.4 ? vec3(0.86) : vec3(0.28, 0.2, 0.15), cer), ic * golge, cam);
	ROUGHNESS = mix(0.92, 0.07, cam);
	SPECULAR = mix(0.25, 0.75, cam);
	METALLIC = cam * 0.25;
	EMISSION = vec3(1.0, 0.70, 0.38) * isik * cam * gece * (0.28 + ic * 1.7) * (0.6 + 0.8 * r);
	NORMAL_MAP = mix(texture(siva_n, UV * 0.28).rgb, vec3(0.5, 0.5, 1.0), cam);
	NORMAL_MAP_DEPTH = 0.7;
}
