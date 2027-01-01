class_name Hava
extends Node3D
# Gerçek güneş, ay ışığı, bulut, yağmur, kar ve sis.
var gunes := DirectionalLight3D.new()
var env := Environment.new()
var gok := ShaderMaterial.new()
var yagis := GPUParticles3D.new()
var durum := {"bulut": 0.3, "yagis": 0.0, "kar": false, "sis": 0.0, "sicaklik": null}
var _h := {"bulut": 0.3, "yagis": 0.0, "sis": 0.0}
var saat_kay := 0.0 # yalnızca denemede kullanılır
var gece := 0.0
var _yon := Vector3.UP
var _gok_t := 0.0
var web := RenderingServer.get_current_rendering_method() == "gl_compatibility" # bu çizici gölgeyi daha koyu verir
const GOK := "shader_type sky;
uniform vec3 g = vec3(0,1,0); uniform float bulut = 0.3; uniform float gece = 0.0; uniform float zaman = 0.0;
uniform sampler2D acik : filter_linear, repeat_enable; uniform sampler2D parcali : filter_linear, repeat_enable; uniform sampler2D kapali : filter_linear, repeat_enable; // gerçek gökyüzü fotoğrafları, karekökle sıkıştırılmış
vec3 foto(sampler2D t, vec3 d, float don){ vec2 u = vec2(atan(d.x, d.z) / TAU + don, acos(clamp(d.y, 0.0, 1.0)) / PI * 2.0 * 0.985); vec3 k = textureLod(t, u, 0.0).rgb; return k * k * 4.0; }
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
float n(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
float fb(vec2 p){ float s=0.0,a=0.5; for(int i=0;i<5;i++){ s+=a*n(p); p=p*2.03+7.1; a*=0.5; } return s; }
void sky(){
	vec3 d = EYEDIR; float y = max(d.y, 0.0), e = g.y; float gun = smoothstep(-0.10, 0.22, e), al = smoothstep(-0.16, 0.0, e)*(1.0-smoothstep(0.05,0.34,e));
	vec3 ust = mix(vec3(0.014,0.024,0.062), vec3(0.11,0.29,0.66), gun), uf = mix(vec3(0.085,0.082,0.120), vec3(0.58,0.74,0.90), gun); // gece ufukta şehrin ışığı
	float yk = pow(clamp(dot(normalize(vec3(d.x,0.0,d.z)+1e-5), normalize(vec3(g.x,0.0,g.z)+1e-5))*0.5+0.5,0.0,1.0), 2.5);
	uf = mix(uf, mix(vec3(0.34,0.25,0.36), vec3(1.0,0.46,0.17), yk), al*0.85);
	vec3 c = mix(uf, ust, pow(y, 0.48));
	c += vec3(1.0,0.55,0.25)*al*yk*pow(1.0-y,6.0)*0.35;
	float a = max(dot(d, g), 0.0);
	vec2 yp = d.xz/(d.y+0.35)*150.0; vec2 yh = floor(yp); float yr = h(yh), yl = length(fract(yp)-0.5-0.3*(vec2(h(yh+3.0),h(yh+7.0))-0.5));
	float yil = step(0.985, yr) * (1.0-smoothstep(0.03,0.10+0.14*fract(yr*900.0),yl)) * (0.35+0.65*fract(yr*3000.0)) * step(0.04,d.y) * (1.0-smoothstep(-0.2,-0.05,e)) * (1.0-bulut);
	c += vec3(yil)*0.8;
	vec2 q = d.xz/(y+0.18)*0.9 + zaman*0.004; float k = fb(q*1.5);
	float m = smoothstep(0.78-bulut*0.62, 1.0-bulut*0.52, k) * smoothstep(0.0,0.14,d.y);
	float ic = fb(q*1.5 + g.xz*0.22);
	vec3 bk = mix(vec3(0.03,0.035,0.05), mix(vec3(1.0), vec3(0.50,0.54,0.60), clamp(ic*bulut*1.5,0.0,1.0)), gun);
	bk = mix(bk, vec3(1.0,0.60,0.42)*max(gun,0.35), al*yk*0.7);
	c += vec3(1.0,0.93,0.8)*(pow(a,1400.0)*9.0 + pow(a,60.0)*0.25)*gun*(1.0-m*0.95);
	c = mix(c, bk, m*0.94); COLOR = mix(c, vec3(0.50,0.54,0.58)*mix(0.05,1.0,gun), smoothstep(0.8,1.0,bulut)*0.55);
	if (gun > 0.01) { // gündüz: gerçek gökyüzü, güneş fotoğraftakiyle aynı yöne döndürülür
		float don = 0.5 - atan(g.x, g.z) / TAU;
		vec3 fo = mix(foto(acik, d, don) * vec3(0.92, 1.0, 1.10), foto(parcali, d, don), smoothstep(0.12, 0.38, bulut)); fo = mix(fo, foto(kapali, d, don) * 1.15, smoothstep(0.55, 0.9, bulut));
		fo = mix(fo, uf * 0.95, exp(-y * 16.0) * 0.55); // ufuk pusu
		fo = mix(fo, fo * mix(vec3(0.75, 0.62, 0.72), vec3(1.25, 0.72, 0.42), yk) + uf * 0.25, al * 0.85);
		COLOR = mix(COLOR, fo, gun);
	}
	if (d.y < 0.0) COLOR = uf*0.75;
	if (AT_CUBEMAP_PASS) { // yansımalarda ufukta evler, altta sıcak tonlu sokak görünür
		float evler = 0.06 + 0.16 * h(vec2(floor(atan(d.x, d.z) * 9.0), 3.0));
		vec3 yer = mix(vec3(0.012,0.014,0.02), vec3(0.30,0.265,0.225) * (0.45 + 0.75 * clamp(g.y * 2.0, 0.0, 1.0)), gun);
		COLOR = mix(COLOR, yer * mix(1.1, 0.8, step(0.0, d.y)), 1.0 - smoothstep(evler - 0.02, evler + 0.02, d.y));
	}
}"

func _ready() -> void:
	gunes.shadow_enabled = true; gunes.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	gunes.directional_shadow_max_distance = 130; gunes.directional_shadow_split_1 = 0.22; gunes.shadow_bias = 0.04; gunes.shadow_normal_bias = 1.4; gunes.shadow_blur = 1.4
	gunes.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY; add_child(gunes)
	var s := Shader.new(); s.code = GOK; gok.shader = s
	for ad: String in ["acik", "parcali", "kapali"]: gok.set_shader_parameter(ad, load("res://gorsel/gok_%s.jpg" % ad))
	var k := Sky.new(); k.sky_material = gok; k.radiance_size = Sky.RADIANCE_SIZE_128; k.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY; env.sky = k; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.fog_enabled = true; env.fog_aerial_perspective = 0.7; env.fog_sun_scatter = 0.15; env.fog_sky_affect = 0.0
	env.adjustment_enabled = true; env.adjustment_saturation = 1.08; env.adjustment_contrast = 1.0; env.tonemap_agx_contrast = 1.1 if web else 1.45; if web: env.adjustment_saturation = 0.94
	env.glow_enabled = true; env.glow_intensity = 0.35; env.glow_bloom = 0.02
	var w := WorldEnvironment.new(); w.environment = env; add_child(w)
	yagis.amount = 1400; yagis.lifetime = 1.1; yagis.visibility_aabb = AABB(Vector3(-20, -16, -20), Vector3(40, 32, 40)); yagis.emitting = false
	yagis.local_coords = false; yagis.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(yagis)

func simdi() -> float: return Time.get_unix_time_from_system() + saat_kay

func ayarla(h: Dictionary) -> void:
	durum.merge(h, true)
	var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = Vector3(17, 1, 17)
	var q := QuadMesh.new(); var t := StandardMaterial3D.new()
	t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; t.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; t.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.direction = Vector3.DOWN; m.spread = 2.0
	if durum.kar: q.size = Vector2(0.05, 0.05); t.albedo_color = Color(1, 1, 1, 0.85); m.initial_velocity_min = 1.6; m.initial_velocity_max = 2.6; m.gravity = Vector3(0.4, 0, 0); yagis.lifetime = 5.0; m.turbulence_enabled = true
	else: q.size = Vector2(0.012, 0.55); t.albedo_color = Color(0.78, 0.84, 0.92, 0.34); m.initial_velocity_min = 13; m.initial_velocity_max = 16; m.gravity = Vector3(0, -9, 0); yagis.lifetime = 0.9
	t.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; t.distance_fade_min_distance = 2.5; t.distance_fade_max_distance = 7.0
	q.material = t; yagis.draw_pass_1 = q; yagis.process_material = m
	yagis.amount_ratio = clampf(0.25 + durum.yagis * 0.3, 0.0, 1.0); yagis.emitting = durum.yagis > 0.05
	var islak: float = clampf(durum.yagis * 0.8, 0.0, 1.0) if not durum.kar else 0.0
	Malzeme.islat(islak, 1.0 if islak > 0.0 else 0.0)

func guncelle(dt: float, la: float, lo: float, nerede: Vector3, hemen := false) -> void:
	var k := 1.0 if hemen else minf(1.0, dt * 0.3)
	for a: String in _h: _h[a] = lerpf(_h[a], durum[a], k)
	var g := Gunes.yon(simdi(), la, lo)
	_gok_t -= dt
	if _gok_t <= 0.0 or hemen: _gok_t = 2.0; gok.set_shader_parameter("g", g); gok.set_shader_parameter("bulut", _h.bulut); gok.set_shader_parameter("zaman", fmod(Time.get_ticks_msec() / 1000.0, 3600.0))
	var gun := smoothstep(-0.05, 0.22, g.y)
	gece = 1.0 - smoothstep(-0.06, 0.05, g.y)
	var kapali: float = smoothstep(0.55, 1.0, _h.bulut)
	# gece ışık aydan gelir: gökyüzünde sabit yüksek bir yön
	var ay := Vector3(0.35, 0.8, 0.45).normalized()
	_yon = g if g.y > 0.015 else ay
	gunes.look_at_from_position(Vector3.ZERO, -_yon, Vector3.UP if absf(_yon.y) < 0.99 else Vector3.RIGHT)
	gunes.light_color = Color(1.0, 0.50, 0.24).lerp(Color(1.0, 0.94, 0.85), smoothstep(0.0, 0.38, g.y)) if g.y > 0.015 else Color(0.72, 0.78, 0.95)
	gunes.light_energy = lerpf(0.25, 4.3 if not web else 2.3, smoothstep(0.01, 0.3, g.y)) * (1.0 - kapali * 0.82) if g.y > 0.015 else 0.20 * (1.0 - kapali * 0.5)
	var alcak := smoothstep(0.03, 0.14, g.y) * (1.0 - smoothstep(0.38, 0.75, g.y)) * (1.0 - kapali) # alçak güneş: pus ve ışık huzmesi
	Malzeme.gunes(_yon, alcak, 0.085); Malzeme.m.pus = 0.10 + 0.12 * clampf(_h.yagis + _h.sis * 2.0, 0.0, 1.0)
	gunes.light_specular = lerpf(0.5, 0.04, gece) * (1.0 - kapali * 0.6)
	gunes.shadow_opacity = 1.0 - kapali * 0.5
	env.ambient_light_energy = lerpf(1.55, 1.25 if web else 1.05, gun); env.ambient_light_sky_contribution = lerpf(0.55, 0.22, gece); env.glow_enabled = gece > 0.3 or alcak > 0.25
	env.ambient_light_color = Color(0.27, 0.285, 0.36).lerp(Color(0.70, 0.63, 0.55), gun)
	env.tonemap_exposure = lerpf(2.3, 1.05, gun) if web else lerpf(2.1, 1.0, gun)
	env.fog_sun_scatter = 0.12 + 0.30 * alcak
	env.fog_density = 0.0013 + _h.sis * 0.022 + clampf(_h.yagis, 0.0, 3.0) * 0.0014
	env.fog_light_color = Color(0.075, 0.08, 0.12).lerp(Color(0.66, 0.75, 0.84), gun).lerp(Color(0.72, 0.52, 0.42), smoothstep(-0.1, 0.0, g.y) * (1.0 - smoothstep(0.04, 0.25, g.y)) * 0.6)
	Malzeme.m.cephe.set_shader_parameter("gunes_yon", _yon); Malzeme.m.cephe.set_shader_parameter("gunes_guc", gunes.light_energy / (2.3 if web else 4.3) * gun)
	Malzeme.gece(gece); yagis.global_position = nerede + Vector3(0, 9, 0)
