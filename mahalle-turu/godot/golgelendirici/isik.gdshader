shader_type spatial;
// Gece yere düşen ışık: telefonda yüzlerce gerçek lamba yerine toplamalı parlama.
render_mode unshaded, blend_add, depth_draw_never, skip_vertex_transform, shadows_disabled, fog_disabled, cull_disabled;
uniform float guc = 0.0;
uniform vec3 renk : source_color = vec3(1.0, 0.72, 0.40);
void vertex() { VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz * 0.990; }
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float k = max(0.0, 1.0 - r); k *= k * (3.0 - 2.0 * k);
	ALBEDO = renk * k * guc;
}
