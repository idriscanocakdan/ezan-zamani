shader_type spatial;
// Trafik ışığı: herkes evrensel saate baktığı için aynı anda aynı rengi görür. COLOR.r kaydırma, COLOR.g grup, UV.x lamba.
render_mode unshaded, shadows_disabled;
uniform float saat = 0.0;
void fragment() {
	float t = mod(saat + COLOR.r * 40.0 + (COLOR.g > 0.5 ? 20.0 : 0.0), 40.0);
	float yanan = t < 17.0 ? 2.0 : (t < 20.0 ? 1.0 : 0.0), l = floor(UV.x + 0.5);
	vec3 r = l < 0.5 ? vec3(1.0, 0.05, 0.03) : (l < 1.5 ? vec3(1.0, 0.55, 0.02) : vec3(0.05, 0.95, 0.35));
	ALBEDO = r * (abs(l - yanan) < 0.5 ? 2.6 : 0.07);
}
