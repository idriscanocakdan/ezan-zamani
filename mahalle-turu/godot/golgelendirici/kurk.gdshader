shader_type spatial;
// Kabuk kabuk kürk: UV2.x katman (0 deri, 1 uç). COLOR.r tüy boyu, COLOR.g beyaz bölge, COLOR.b göz/burun.
uniform vec3 koyu : source_color = vec3(0.45, 0.16, 0.05);
uniform vec3 acik : source_color = vec3(0.86, 0.46, 0.17);
uniform vec3 beyaz : source_color = vec3(0.93, 0.89, 0.82);
uniform vec3 goz : source_color = vec3(0.55, 0.62, 0.16);
uniform float cizgi = 1.0;
varying vec3 p;
float h(vec3 q) { q = fract(q * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yxz + 33.33); return fract((q.x + q.y) * q.z); }
void vertex() {
	p = VERTEX; float s = UV2.x;
	VERTEX += NORMAL * s * 0.013 * COLOR.r + vec3(0.0, -0.007, -0.002) * s * s * COLOR.r;
	VERTEX.x += sin(TIME * 1.3) * 0.006 * smoothstep(0.26, 0.40, p.y); // baş hafif oynar
	VERTEX *= 1.0 + 0.006 * sin(TIME * 2.2) * smoothstep(0.02, 0.15, p.y); // soluk alır
}
void fragment() {
	float s = UV2.x; vec3 c = p * 260.0; vec3 f = fract(c) - 0.5; float r = h(floor(c));
	if (s > 0.01 && (r < s * 0.92 || length(f) > 0.78 * (1.0 - s * 0.72))) discard;
	float d = sin(p.y * 92.0 + sin(p.x * 46.0) * 1.3 + p.z * 62.0 + sin(p.z * 31.0) * 1.1);
	d = mix(d, sin(p.x * 230.0 + 1.57) * 0.9, smoothstep(0.335, 0.35, p.y) * step(0.07, p.z)); // alındaki çizgiler
	vec3 a = mix(acik, koyu, smoothstep(0.35, 0.75, d) * cizgi); a = mix(a, beyaz, smoothstep(0.35, 0.65, COLOR.g + (r - 0.5) * 0.25));
	ALBEDO = a * (0.42 + 0.62 * s) * (0.82 + 0.34 * r); ROUGHNESS = 0.9; SPECULAR = 0.12; BACKLIGHT = a * 0.25 * s;
	if (COLOR.b > 0.5) { // göz ve burun
		float e = COLOR.b > 0.9 ? 1.0 : 0.0;
		ALBEDO = mix(vec3(0.55, 0.24, 0.20), mix(goz, vec3(0.01), smoothstep(0.0038, 0.0026, abs(abs(p.x) - 0.0275))), e); ROUGHNESS = mix(0.6, 0.05, e); SPECULAR = 0.6; BACKLIGHT = vec3(0.0);
	}
}
