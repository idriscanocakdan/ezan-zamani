shader_type spatial;
// Havada görünen ışık. UV.y: ışığın boyunca (0 kaynak, 1 uç). gunesli: uçlar güneşin tersine uzar.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 renk : source_color = vec3(1.0, 0.76, 0.45);
uniform float guc = 0.0;
uniform bool gunesli = false;
uniform vec3 gunes_yon = vec3(0.0, 1.0, 0.0);
varying vec3 dunya;
void vertex() {
	if (gunesli) { // UV2: genişlik, boy
		vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 a = -gunes_yon;
		vec3 yan = normalize(cross(a, CAMERA_POSITION_WORLD - w));
		w += a * UV.y * UV2.y + yan * (UV.x - 0.5) * UV2.x;
		dunya = w; VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	} else dunya = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float u = length(VERTEX), k;
	if (gunesli) k = pow(sin(UV.x * 3.1416), 1.5) * smoothstep(0.0, 0.25, UV.y) * (1.0 - smoothstep(0.55, 1.0, UV.y));
	else k = pow(abs(dot(normalize(NORMAL), normalize(VERTEX))), 2.0) * pow(1.0 - UV.y, 1.6);
	ALBEDO = renk; ALPHA = k * guc * smoothstep(0.6, 4.0, u) * (1.0 - smoothstep(60.0, 110.0, u));
}
