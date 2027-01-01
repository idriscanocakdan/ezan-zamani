shader_type spatial;
// Cephe: UV metre cinsinden (x duvar boyunca, y yerden yukarı), UV2 = duvar boyu, bina boyu.
// COLOR.a: 0 altı dükkân, 1/3 sağır yan duvar, 2/3 eski Ünye evi, 1 apartman.
uniform sampler2D siva : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D siva_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D tas : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D detay : source_color, filter_linear_mipmap_anisotropic; // solda kepenk, sağda ahşap çift kapı
uniform float gece = 0.0;
uniform vec3 gunes_yon = vec3(0.3, 0.8, 0.5);
uniform float gunes_guc = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float kutu(vec2 p, vec2 a, vec2 b, vec2 e) { vec2 q = smoothstep(a - e, a + e, p) * (1.0 - smoothstep(b - e, b + e, p)); return q.x * q.y; }
varying flat vec3 tohum;
varying flat float tip;
void vertex() { tohum = vec3(floor(UV2.x * 7.0), floor(UV2.y * 5.0), floor(COLOR.r * 60.0)); tip = floor(COLOR.a * 3.0 + 0.5); }
void fragment() {
	vec2 e = max(fwidth(UV), vec2(0.004));
	float uzak = clamp(max(e.x, e.y) * 2.2, 0.0, 1.0);
	float n = max(1.0, floor(UV2.x / 2.9)), gen = UV2.x / n, goz = clamp(floor(UV.x / gen), 0.0, n - 1.0);
	float altk = 3.5, kat = UV.y < altk ? 0.0 : 1.0 + floor((UV.y - altk) / 3.0);
	vec2 p = vec2(UV.x - goz * gen - gen * 0.5, kat < 0.5 ? UV.y : mod(UV.y - altk, 3.0));
	float r = h(vec2(goz, kat) + tohum.xy), rb = h(tohum.zz + 3.0), hb = h(vec2(goz, 7.0) + tohum.zx), stil = h(tohum.zz + 11.0);
	bool dukkan = tip < 0.5 && kat < 0.5, sagir = tip > 0.5 && tip < 1.5, eski = tip > 1.5 && tip < 2.5;
	// bakış ışını duvarın içine doğru: pencere boşluğu ve arkasındaki oda gerçek derinlikte görünür
	vec3 yuk = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	float vz = max(dot(VIEW, NORMAL), 0.12);
	vec2 isin = -vec2(dot(VIEW, -TANGENT), dot(VIEW, yuk)) / vz;
	vec3 doku = texture(siva, UV * 0.28).rgb;
	float leke = texture(siva, UV * vec2(0.55, 0.035) + tohum.zz * 0.13).r, bulut = texture(siva, UV * 0.041 + tohum.zx * 0.07).g;
	vec3 boya = pow(COLOR.rgb, vec3(2.2)) * 0.92, duvar = boya;
	float cam = 0.0, cer = 0.0; vec3 ic = vec3(0.05, 0.065, 0.08); float isik = 0.0, pr = 0.92, golge_ = 0.0; vec3 cerr = rb > 0.4 ? vec3(0.84) : vec3(0.23, 0.15, 0.1);
	bool ust = UV.y > UV2.y - 0.45;
	// cephe düzeni
	if (!eski && !sagir && kat > 0.5) {
		if (stil < 0.28 && hb > 0.55) duvar = mix(boya, vec3(0.50, 0.27, 0.16), 0.55); // düşey renk bandı
		else if (stil > 0.72 && stil < 0.88) duvar = mix(duvar, vec3(0.80), kutu(vec2(0.0, p.y), vec2(-1.0, 2.72), vec2(1.0, 3.2), e) + kutu(vec2(0.0, p.y), vec2(-1.0, -0.1), vec2(1.0, 0.12), e));
	}
	duvar *= doku * 0.5 + 0.62;
	if (sagir && h(tohum.zz + 19.0) < 0.22) { // sıvasız yan duvar: delikli tuğla, arada beton kiriş ve kolon
		vec2 t = vec2(UV.x / 0.26 + 0.5 * mod(floor(UV.y / 0.2), 2.0), UV.y / 0.2); vec2 f = fract(t);
		float derz = max(1.0 - smoothstep(0.03, 0.08, f.x), 1.0 - smoothstep(0.05, 0.12, f.y)) * (1.0 - smoothstep(0.02, 0.09, e.y));
		vec3 tug = vec3(0.50, 0.215, 0.115) * (0.78 + 0.42 * mix(h(floor(t)), 0.5, uzak)) * (0.7 + doku.r * 0.6);
		float bet = max(step(mod(UV.y - altk + 3.0, 3.0), 0.45), step(abs(fract(UV.x / 4.2) - 0.5), 0.05));
		duvar = mix(mix(tug, vec3(0.40, 0.38, 0.35), derz), vec3(0.42, 0.41, 0.385) * (0.6 + doku.r * 0.7), bet); pr = 0.97;
	}
	if (eski) { // ahşap çatkı: köşe dikmeleri, kat ve saçak kuşakları
		float kx = min(UV.x, UV2.x - UV.x), ah = max(step(kx, 0.17), max(step(abs(UV.y - altk), 0.11), step(UV2.y - 0.6, UV.y)));
		if (kat > 1.5) ah = max(ah, step(p.y, 0.11));
		duvar = mix(duvar, vec3(0.13, 0.068, 0.045) * (0.7 + doku.r * 0.6), ah);
	}
	if (eski && UV.y < 3.3 && h(tohum.zz + 23.0) < 0.55) duvar = texture(tas, UV / 2.4).rgb * 0.95;
	if (!ust && !sagir && UV2.x > 1.8) {
		float w, a, b = 2.35, derinlik = eski ? 0.10 : 0.17;
		if (dukkan) { w = gen * 0.5 - 0.14; a = 0.28; b = 2.62; derinlik = 0.22; duvar = mix(duvar, vec3(0.30, 0.29, 0.28) * (0.7 + doku.r * 0.5), 0.75); }
		else if (eski) { w = 0.46; a = kat < 0.5 ? 1.2 : 0.72; cerr = vec3(0.115, 0.06, 0.04); }
		else {
			w = hb < 0.5 ? min(0.92, gen * 0.5 - 0.25) : (hb < 0.82 ? 0.64 : 0.30); a = hb < 0.5 ? 0.82 : (hb < 0.82 ? 0.95 : 1.45);
			if (hb > 0.62 && hb < 0.74) a = 0.12; // balkon kapısı
			if (kat < 0.5) a = max(a, 1.15);
		}
		if (!dukkan && kat < 0.5 && goz == floor(n * 0.5)) { a = 0.05; w = 0.62; }
		float bos = kutu(p, vec2(-w, a), vec2(w, b), e);
		vec2 q = p + isin * derinlik * (1.0 - uzak);
		float icte = kutu(q, vec2(-w, a), vec2(w, b), e);
		float orta = w > 0.4 ? kutu(q, vec2(-0.03, a), vec2(0.03, b), e) : 0.0;
		if (w > 0.85 && !dukkan) orta = max(kutu(q, vec2(-w * 0.34 - 0.03, a), vec2(-w * 0.34 + 0.03, b), e), kutu(q, vec2(w * 0.34 - 0.03, a), vec2(w * 0.34 + 0.03, b), e));
		if (eski) orta = max(orta, kutu(q, vec2(-w, 1.78), vec2(w, 1.84), e));
		float cp = kutu(q, vec2(-w + 0.065, a + 0.065), vec2(w - 0.065, b - 0.065), e) * (1.0 - orta);
		cam = bos * icte * cp; cer = bos * icte * (1.0 - cp);
		bool apkapi = !dukkan && kat < 0.5 && goz == floor(n * 0.5), kepenk = dukkan && h(vec2(goz, 31.0) + tohum.xz) < mix(0.13, 0.62, gece);
		if (apkapi || kepenk) { // gerçek kapı ve kepenk dokusu
			vec2 du = clamp(vec2((q.x + w) / (2.0 * w), 1.0 - (q.y - a) / (b - a)), 0.01, 0.99);
			vec3 dk = textureGrad(detay, vec2(du.x * 0.49 + (kepenk ? 0.005 : 0.505), du.y), dFdx(UV) * 0.3, dFdy(UV) * 0.3).rgb;
			vec3 dt = kepenk ? mix(vec3(1.15), mix(vec3(0.55, 0.75, 0.95), vec3(0.62, 0.86, 0.66), step(0.5, rb)), step(0.7, h(vec2(goz, 5.0) + tohum.yx))) : (rb > 0.55 ? vec3(1.5, 0.92, 0.58) : vec3(0.95, 1.05, 1.0));
			cerr = dk * dt; cer = bos * icte; cam = 0.0;
		}
		float pah = bos * (1.0 - icte); // duvar kalınlığı
		// cephe ayrıntısı: denizlik, söve, damla izi
		float den = kutu(p, vec2(-w - 0.1, a - 0.09), vec2(w + 0.1, a), e);
		if (eski) { float sov = kutu(p, vec2(-w - 0.13, a - 0.13), vec2(w + 0.13, b + 0.13), e); duvar = mix(duvar, vec3(0.19, 0.105, 0.06) * (0.7 + doku.r * 0.6), sov); }
		else if (!dukkan) {
			duvar = mix(duvar, vec3(0.70, 0.68, 0.64), den);
			float iz = kutu(p, vec2(-w - 0.08, a - 1.0), vec2(w + 0.08, a - 0.09), e + vec2(0.05, 0.0)) * smoothstep(0.42, 0.72, leke) * smoothstep(a - 1.0, a - 0.1, p.y);
			duvar *= 1.0 - 0.38 * iz;
		}
		duvar = mix(duvar, boya * 0.42, pah * (dukkan ? 0.4 : 1.0));
		{ // söve ve lento gölgesi: güneş camın üstüne duvar kalınlığını düşürür
			vec3 gv = (VIEW_MATRIX * vec4(gunes_yon, 0.0)).xyz; float gn = dot(gv, NORMAL);
			if (gn > 0.05) { vec2 k = q + vec2(dot(gv, -TANGENT), dot(gv, yuk)) / gn * derinlik; golge_ = bos * icte * (1.0 - kutu(k, vec2(-w, a), vec2(w, b), e)) * gunes_guc; }
		}
		if (uzak < 0.75 && cam > 0.0) { // camın ardındaki oda
			vec3 d = vec3(isin, 1.0); float der = dukkan ? 5.0 : 3.6;
			float tx = ((d.x > 0.0 ? gen * 0.5 : -gen * 0.5) - q.x) / (abs(d.x) < 0.001 ? 0.001 : d.x), ty = ((d.y > 0.0 ? 2.8 : 0.02) - q.y) / (abs(d.y) < 0.001 ? 0.001 : d.y);
			float t = min(min(tx, ty), der); vec3 v = vec3(q, 0.0) + d * t;
			vec3 oda = mix(vec3(0.62, 0.56, 0.46), vec3(0.50, 0.56, 0.58), h(vec2(kat, goz + 5.0) + tohum.yz));
			if (ty <= t) oda = d.y > 0.0 ? vec3(0.72) : vec3(0.28, 0.19, 0.12);
			else if (dukkan) { vec2 ru = vec2(t >= der ? v.x : v.z, v.y) * vec2(3.6, 2.1); float dol = step(0.3, h(floor(ru) + tohum.yx)); vec2 rf = fract(ru);
				vec3 mal = mix(vec3(0.42, 0.33, 0.24), vec3(h(floor(ru) + 1.0), h(floor(ru) + 2.0), h(floor(ru) + 3.0)), 0.14) * (0.6 + 0.6 * h(floor(ru) + 4.0));
				oda = mix(oda * 0.6, mal, dol * step(0.1, rf.x) * step(rf.y, 0.82) * step(v.y, 2.2)); }
			else if (t >= der && abs(v.x) < gen * 0.28 && v.y < 1.0) oda = vec3(0.24, 0.15, 0.10); // dolap, koltuk
			ic = oda * (0.34 / (1.0 + t * 0.55) + (dukkan ? 0.42 : 0.0));
			if (dukkan) { // camın hemen ardındaki sergi: kasalar, kutular, askıda ürünler
				vec2 s = q + isin * 0.45; vec2 g = vec2(s.x * 3.4 + tohum.z, s.y); float id = floor(g.x), hh = 0.95 + 0.55 * h(vec2(id, 3.0) + tohum.xy); vec2 f = vec2(fract(g.x), g.y);
				vec3 ur = mix(vec3(0.60, 0.47, 0.31), vec3(h(vec2(id, 1.0) + tohum.xy), h(vec2(id, 2.0) + tohum.yx), h(vec2(id, 5.0) + tohum.zx)), 0.22);
				float var_ = step(0.06, f.x) * step(f.x, 0.94) * step(f.y, hh) * step(0.18, h(vec2(id, 9.0) + tohum.xz));
				ic = mix(ic, ur * (0.34 + 0.20 * smoothstep(0.6, 1.6, f.y)) * (0.82 + 0.18 * step(0.12, fract(f.y * 3.6))), var_);
				float tv = smoothstep(0.10, 0.0, abs(mod(v.x, 1.6) - 0.8)) * step(2.6, v.y); ic += vec3(1.0, 0.94, 0.82) * tv * 0.8; // tavan ışığı
			}
		}
		if (!dukkan) {
			float perde = step(0.22, r) * step(mix(0.15, 0.95, h(vec2(r, rb))) * w, abs(q.x));
			ic = mix(ic, vec3(0.66, 0.63, 0.56) * (0.72 + 0.28 * sin(q.x * 52.0 + r * 9.0) * (1.0 - uzak)) * 0.62, perde * 0.85);
			if (r > 0.88 && !eski) { float in_ = mix(a, b, 0.25 + 0.6 * h(vec2(goz, kat) + 2.0)); float pj = step(in_, q.y); ic = mix(ic, vec3(0.60, 0.59, 0.55) * (0.82 + 0.18 * step(0.4, fract(q.y * 17.0))), pj); cer = max(cer, cam * pj * 0.9); cerr = mix(cerr, ic, pj); cam *= 1.0 - pj * 0.9; } // panjur
		}
		isik = dukkan ? 0.5 : step(0.65, h(vec2(kat, goz) + tohum.zy));
		if (dukkan && cam + cer > 0.0 && !(h(vec2(goz, 31.0) + tohum.xz) < mix(0.13, 0.62, gece))) { // camekân: alt parapet, kapı kanadı, üst kayıt
			cerr = rb > 0.66 ? vec3(0.07) : (rb > 0.33 ? vec3(0.50, 0.51, 0.52) : vec3(0.20, 0.10, 0.055));
			float wd = gen * 0.5 - 0.14, kp = hb > 0.5 ? 1.0 : -1.0, kx = p.x * kp; bool kapida = kx > wd - 0.95;
			float ek = max(kutu(p, vec2(-wd, 2.14), vec2(wd, 2.20), e), kutu(vec2(kx, p.y), vec2(wd - 0.98, 0.28), vec2(wd - 0.91, 2.62), e));
			if (kapida) ek = max(ek, kutu(vec2(kx, p.y), vec2(wd - 0.86, 0.95), vec2(wd - 0.82, 1.35), e));
			else ek = max(ek, 1.0 - smoothstep(0.62 - e.y, 0.62 + e.y, p.y));
			ek *= cam; cer = max(cer, ek); cam *= 1.0 - ek;
		}
	}
	if (abs(UV2.x - 1.0) < 0.01) { // cami: kesme taş duvar, kemerli pencereler
		vec2 tb = vec2(UV.x / 0.72 + 0.5 * mod(floor(UV.y / 0.36), 2.0), UV.y / 0.36); vec2 tf = fract(tb);
		float dz = (step(tf.x, 0.02) + step(tf.y, 0.045)) * (1.0 - uzak);
		duvar = vec3(0.60, 0.54, 0.43) * (0.80 + 0.3 * mix(h(floor(tb)), 0.5, uzak)) * (0.6 + doku.r * 0.6) * (1.0 - 0.35 * clamp(dz, 0.0, 1.0));
		vec2 m = vec2(mod(UV.x, 3.4) - 1.7, UV.y); float ac = step(1.2, m.y) * step(length(vec2(m.x, max(m.y - 2.9, 0.0))), 0.52), ce = step(1.05, m.y) * step(length(vec2(m.x, max(m.y - 2.9, 0.0))), 0.68);
		duvar = mix(duvar, vec3(0.72, 0.68, 0.60), ce);
		cam = ac * (1.0 - step(abs(m.x), 0.025)) * (1.0 - step(fract(m.y * 1.7), 0.06)); cer = ac - cam; cerr = vec3(0.25, 0.20, 0.16); ic = vec3(0.07, 0.08, 0.09); isik = 1.0;
	}
	// kir, yağmur izi ve köşe gölgesi: nemli Karadeniz havası
	float kir = mix(0.80, 1.0, smoothstep(0.0, 1.5, UV.y + (leke - 0.5) * 0.9));
	kir *= 1.0 - 0.34 * smoothstep(0.48, 0.8, leke) * smoothstep(UV2.y - 4.5, UV2.y - 0.3, UV.y);
	kir *= mix(0.88, 1.06, smoothstep(0.3, 0.7, bulut));
	kir *= mix(0.80, 1.0, smoothstep(0.0, 1.1, UV2.y - UV.y)); // saçak altı
	kir *= mix(0.86, 1.0, smoothstep(0.0, 0.5, min(UV.x, UV2.x - UV.x)));
	if (!sagir && !dukkan && abs(UV2.x - 1.0) > 0.01 && cam + cer < 0.5) {
		float kh = eski ? 0.62 : 0.55 + 0.25 * h(tohum.zz + 29.0), ka = 1.0 - smoothstep(kh - e.y, kh + e.y, UV.y);
		vec3 kd = h(tohum.zz + 31.0) < 0.5 || eski ? texture(tas, UV / 2.2).rgb * 0.95 : boya * 0.45 * (doku * 0.6 + 0.6);
		duvar = mix(duvar, kd, ka); duvar *= 1.0 - 0.35 * (1.0 - ka) * (1.0 - smoothstep(kh, kh + 0.05 + e.y, UV.y));
	}
	duvar *= kir;
	ALBEDO = mix(mix(duvar, cerr, cer), ic, cam);
	ROUGHNESS = mix(pr, 0.06, cam);
	SPECULAR = mix(0.2, 1.0, cam);
	ALBEDO *= 1.0 - 0.55 * golge_;
	AO = mix(0.45, 1.0, smoothstep(-0.1, 1.2, UV.y)) * mix(0.74, 1.0, smoothstep(0.0, 9.0, UV.y)) * mix(0.7, 1.0, smoothstep(0.0, 0.9, UV2.y - UV.y)); AO_LIGHT_AFFECT = 0.35;
	EMISSION = vec3(1.0, 0.70, 0.38) * isik * cam * gece * (0.18 + ic * 3.2) * (0.6 + 0.8 * r);
	if (dukkan) EMISSION += ic * cam * 0.45 * (1.0 - gece);
	{ // seken ışık: güneşli yol duvarın altını, karşı cephe gölgedeki yüzü ısıtır
		float gn = dot((VIEW_MATRIX * vec4(gunes_yon, 0.0)).xyz, NORMAL);
		EMISSION += ALBEDO * (1.0 - cam) * vec3(1.0, 0.82, 0.60) * gunes_guc * (0.16 * max(gunes_yon.y, 0.0) * (1.0 - smoothstep(0.0, 7.0, UV.y)) + 0.07 * (1.0 - smoothstep(-0.2, 0.3, gn)));
	}
	NORMAL_MAP = mix(texture(siva_n, UV * 0.28).rgb, vec3(0.5, 0.5, 1.0), cam);
	NORMAL_MAP.xy = 1.0 - NORMAL_MAP.xy;
	NORMAL_MAP_DEPTH = 0.9;
}
