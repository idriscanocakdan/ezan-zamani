class_name Malzeme
# Bütün karoların paylaştığı malzemeler ve modeller.
static var m := {}

static func yer(doku: String, kat: float, olcek: float, ton := Color.WHITE, puruz := 0.9) -> ShaderMaterial:
	var s := ShaderMaterial.new()
	s.shader = load("res://golgelendirici/yer.gdshader")
	s.set_shader_parameter("renk", load("res://gorsel/%s_renk.jpg" % doku))
	s.set_shader_parameter("normal_d", load("res://gorsel/%s_normal.jpg" % doku))
	s.set_shader_parameter("kat", kat); s.set_shader_parameter("olcek", olcek)
	s.set_shader_parameter("ton", ton); s.set_shader_parameter("puruz", puruz)
	return s

static func duz(puruz := 0.8, metal := 0.0) -> StandardMaterial3D:
	var s := StandardMaterial3D.new()
	s.vertex_color_use_as_albedo = true; s.vertex_color_is_srgb = true
	s.roughness = puruz; s.metallic = metal
	return s

static func hazirla() -> void:
	if not m.is_empty(): return
	m.zemin = yer("asfalt", 0.0, 5.0, Color(1.05, 1.03, 0.98)); m.zemin.set_shader_parameter("soluk", 0.7); m.zemin.set_shader_parameter("karisik", true); m.zemin.set_shader_parameter("renk2", load("res://gorsel/cim_renk.jpg"))
	m.cim = yer("cim", 1.0, 3.0, Color(0.72, 0.95, 0.70))
	m.cim_acik = yer("cim", 1.5, 3.0, Color(0.8, 1.0, 0.72))
	m.meydan = yer("meydan", 2.0, 3.0, Color(1.08, 1.05, 0.99)); m.meydan.set_shader_parameter("soluk", 0.85); m.meydan.set_shader_parameter("desenli", true)
	m.kaldirim = yer("kaldirim", 3.0, 1.5, Color(0.92, 0.90, 0.86)); m.kaldirim.set_shader_parameter("soluk", 0.8)
	m.asfalt = yer("asfalt", 4.0, 4.0, Color(0.86, 0.87, 0.90), 0.85)
	m.asfalt.set_shader_parameter("catlakli", true); m.asfalt.set_shader_parameter("catlak", load("res://gorsel/catlak.jpg"))
	m.carsi = yer("kaldirim", 3.2, 2.4, Color(0.92, 0.90, 0.87)); m.carsi.set_shader_parameter("soluk", 1.0)
	m.kusak = yer("kaldirim", 4.2, 1.0, Color(1.18, 1.15, 1.10)); m.kusak.set_shader_parameter("soluk", 0.9)
	m.tasyol = yer("tas2", 4.0, 2.2, Color(1.0, 0.95, 0.87), 0.9); m.tasyol.set_shader_parameter("soluk", 0.45)
	m.golge = ShaderMaterial.new(); m.golge.shader = load("res://golgelendirici/golge.gdshader")
	m.tas = duz(0.95); m.tas.albedo_texture = load("res://gorsel/tas_renk.jpg"); m.tas.normal_enabled = true; m.tas.normal_texture = load("res://gorsel/tas_normal.jpg"); m.tas.normal_scale = 1.4
	m.cam = StandardMaterial3D.new(); m.cam.albedo_color = Color(0.07, 0.085, 0.10); m.cam.metallic = 0.3; m.cam.roughness = 0.04; m.cam.metallic_specular = 0.9
	m.cizgi = yer("asfalt", 5.0, 5.0, Color(1.5, 1.5, 1.45), 0.7)
	m.su = ShaderMaterial.new(); m.su.shader = load("res://golgelendirici/su.gdshader"); m.su.set_shader_parameter("dalga", load("res://gorsel/dalga.png"))
	m.islak = {}; m.pus = 0.10
	for ad: String in ["asfalt", "kaldirim", "meydan", "tasyol", "carsi", "zemin"]:
		var s := ShaderMaterial.new(); s.shader = load("res://golgelendirici/islak.gdshader"); s.set_shader_parameter("dalga", load("res://gorsel/dalga.png")); s.set_shader_parameter("kat", m[ad].get_shader_parameter("kat")); m.islak[ad] = s
	m.huzme_l = ShaderMaterial.new(); m.huzme_l.shader = load("res://golgelendirici/huzme.gdshader")
	m.huzme_g = m.huzme_l.duplicate(); m.huzme_g.set_shader_parameter("gunesli", true); m.huzme_g.set_shader_parameter("renk", Color(1.0, 0.86, 0.62))
	m.kum = yer("zemin", 1.4, 6.0, Color(0.80, 0.84, 0.90)); m.kum.set_shader_parameter("soluk", 0.6)
	m.trafik_m = ShaderMaterial.new(); m.trafik_m.shader = load("res://golgelendirici/trafik.gdshader")
	m.tepe_m = ShaderMaterial.new(); m.tepe_m.shader = load("res://golgelendirici/tepe.gdshader")
	m.cephe = ShaderMaterial.new(); m.cephe.shader = load("res://golgelendirici/cephe.gdshader")
	m.cephe.set_shader_parameter("tas", load("res://gorsel/tas2_renk.jpg")); m.cephe.set_shader_parameter("siva", load("res://gorsel/siva_renk.jpg")); m.cephe.set_shader_parameter("siva_n", load("res://gorsel/siva_normal.jpg"))
	m.cephe.set_shader_parameter("detay", load("res://gorsel/detay.jpg"))
	m.kiremit = duz(0.85); m.kiremit.albedo_texture = load("res://gorsel/kiremit_renk.jpg"); m.kiremit.normal_enabled = true; m.kiremit.normal_texture = load("res://gorsel/kiremit_normal.jpg")
	m.kiremit.uv1_scale = Vector3(0.4, 0.4, 0.4)
	m.esya = duz(0.75)
	m.bakir = StandardMaterial3D.new(); m.bakir.albedo_color = Color(0.80, 0.50, 0.35); m.bakir.metallic = 1.0; m.bakir.roughness = 0.24
	m.kabuk = duz(0.95); m.kabuk.albedo_texture = load("res://gorsel/kabuk_renk.jpg"); m.kabuk.normal_enabled = true; m.kabuk.normal_texture = load("res://gorsel/kabuk_normal.jpg"); m.kabuk.normal_scale = 1.3; m.kabuk.uv1_triplanar = true; m.kabuk.uv1_scale = Vector3(0.9, 0.55, 0.9)
	m.rogar = StandardMaterial3D.new(); m.rogar.albedo_texture = load("res://gorsel/rogar.jpg"); m.rogar.roughness = 0.6; m.rogar.metallic = 0.3
	m.es = {} # Poly Haven modelleri (CC0), telefona göre sadeleştirildi
	for ad: String in ["sandalye", "masa", "tabure", "kasa", "saksi", "saksi2", "cop", "klima", "ortulu", "tahta", "fener", "sira"]:
		var me: ArrayMesh = load("res://model/esya/%s.res" % ad); var t := StandardMaterial3D.new(); t.albedo_texture = load("res://gorsel/esya_%s.jpg" % ad); t.roughness = 0.75; t.vertex_color_use_as_albedo = true; me.surface_set_material(0, t); m.es[ad] = me
	m.tabela = StandardMaterial3D.new(); m.tabela.albedo_texture = load("res://gorsel/tabela.png"); m.tabela.roughness = 0.5
	m.tabela.emission_enabled = true; m.tabela.emission_texture = m.tabela.albedo_texture; m.tabela.emission_energy_multiplier = 0.0
	m.yaprak = ShaderMaterial.new(); m.yaprak.shader = load("res://golgelendirici/yaprak.gdshader"); m.yaprak.set_shader_parameter("doku", load("res://gorsel/yaprak.png"))
	m.boya = duz(0.32, 0.15); m.boya.clearcoat_enabled = true; m.boya.clearcoat = 1.0; m.boya.clearcoat_roughness = 0.05
	m.aksam = duz(0.35, 0.1); m.insan = duz(0.85); m.ic = duz(0.75); m.ic.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.lamba_isik = StandardMaterial3D.new(); m.lamba_isik.albedo_color = Color(0.9, 0.88, 0.8); m.lamba_isik.emission_enabled = true; m.lamba_isik.emission = Color(1, 0.78, 0.45); m.lamba_isik.emission_energy_multiplier = 0.0
	m.agac = agac(11, 6.5, 2.4, 64); m.agac2 = agac(23, 7.5, 2.0, 58); m.cinar = agac(5, 17.0, 7.5, 200); m.ulu = agac(8, 30.0, 12.0, 620); m.fistik = fistik()
	m.isik_m = ShaderMaterial.new(); m.isik_m.shader = load("res://golgelendirici/isik.gdshader"); m.isik = leke(m.isik_m, 9.0, 9.0)
	m.far_m = m.isik_m.duplicate(); m.far_m.set_shader_parameter("renk", Color(1, 0.95, 0.82)); m.far = leke(m.far_m, 5.5, 13.0)
	_trafik()
	m.lamba = lamba(); m.bank = bank()
	var ay := Yigin.new() # insanların ayak altı gölgesi
	for a in 14:
		ay.ucgen(Vector3(0, 0.03, 0), Vector3(cos(TAU * a / 14) * 0.46, 0.03, sin(TAU * a / 14) * 0.46), Vector3(cos(TAU * (a + 1) / 14) * 0.46, 0.03, sin(TAU * (a + 1) / 14) * 0.46), Vector3.UP)
		for k in range(ay.v.size() - 3, ay.v.size()): ay.c[k] = Color(0, 0, 0, 0.55 if Vector2(ay.v[k].x, ay.v[k].z).length() < 0.1 else 0.0)
	m.ayak = ArrayMesh.new(); ay.ekle(m.ayak, m.golge)
	m.govde = []; m.parca = []; m.ozel_teker = {}
	for t in ArabaModel.ARAC.size():
		var a := ArabaModel.yap(t); m.govde.append(a[0]); m.parca.append(a[1])
		if ArabaModel.ARAC[t].has("model"): var tk: ArrayMesh = load("res://model/arac/%s_teker.res" % ArabaModel.ARAC[t].model); tk.surface_set_material(0, m.aksam); m.ozel_teker[t] = tk
	m.teker = ArabaModel.teker(); m.park_teker = ArabaModel.teker(true); m.park = []
	for t: int in [0, 1, 2, 3]: m.park.append(ArabaModel.yap(t, true))
	m.tabela_ad = JSON.parse_string(FileAccess.get_file_as_string("res://gorsel/tabela.json"))

static var huzme := 1.0 # düşük kalitede kapanır
static var yansima := true
static func islat(k: float, damla: float) -> void:
	for ad: String in ["asfalt", "kaldirim", "meydan", "tasyol", "carsi", "zemin", "kusak", "cizgi"]:
		var a: ShaderMaterial = m[ad]; a.set_shader_parameter("islak", k); a.next_pass = m.islak[ad] if yansima and k > 0.05 and m.islak.has(ad) else null
		if m.islak.has(ad): m.islak[ad].set_shader_parameter("islak", k); m.islak[ad].set_shader_parameter("damla", damla)
static func gunes(yon: Vector3, guc: float, pus: float) -> void: # alçak güneşte yaprakların arasından ışık iner
	m.huzme_g.set_shader_parameter("gunes_yon", yon); m.huzme_g.set_shader_parameter("guc", huzme * guc * pus)
static func gece(k: float) -> void:
	m.huzme_l.set_shader_parameter("guc", k * huzme * m.pus)
	m.cephe.set_shader_parameter("gece", k); m.tabela.emission_energy_multiplier = k * 0.9; m.lamba_isik.emission_energy_multiplier = k * 5.0; m.isik_m.set_shader_parameter("guc", k * 0.95); m.far_m.set_shader_parameter("guc", 0.05 + k * 0.28)

static func _silindir(y: Yigin, a: Vector3, b: Vector3, r0: float, r1: float, col: Color, s := 7) -> void:
	var d := (b - a).normalized()
	var x := d.cross(Vector3.RIGHT if absf(d.x) < 0.9 else Vector3.BACK).normalized()
	var z := x.cross(d)
	for i in s:
		var t0 := TAU * i / s
		var t1 := TAU * (i + 1) / s
		var n0 := x * cos(t0) + z * sin(t0)
		var n1 := x * cos(t1) + z * sin(t1)
		y.dort(a + n0 * r0, b + n0 * r1, b + n1 * r1, a + n1 * r0, (n0 + n1).normalized(), col)

static func fistik() -> ArrayMesh: # fıstık çamı: uzun çıplak gövde, şemsiye taç
	var r := RandomNumberGenerator.new(); r.seed = 3
	var g := Yigin.new(); var l := Yigin.new(); var gov := Color("#e8c8b4")
	_silindir(g, Vector3(0, -0.4, 0), Vector3(0.35, 8.6, 0.1), 0.34, 0.2, gov, 8)
	for i in 7:
		var t := TAU * i / 7.0 + r.randf() * 0.4
		_silindir(g, Vector3(0.3, r.randf_range(7.2, 8.6), 0.1), Vector3(cos(t) * 3.0, r.randf_range(10.2, 11.2), sin(t) * 3.0), 0.13, 0.04, gov, 5)
	for i in 190:
		var t := r.randf() * TAU; var u := sqrt(r.randf())
		var p := Vector3(cos(t) * u * 4.1, 10.2 + (1.0 - u * u) * 2.4 * r.randf_range(0.35, 1.0), sin(t) * u * 4.1)
		var nr := Vector3(p.x * 0.16, 1.0 if p.y > 10.7 else -0.3, p.z * 0.16).normalized()
		var yz := Vector3(r.randfn(), r.randfn() + 1.0, r.randfn()).normalized()
		var x := yz.cross(Vector3.RIGHT).normalized() * r.randf_range(0.7, 1.05); var q := x.cross(yz).normalized() * x.length()
		l.dort(p - x - q, p + x - q, p + x + q, p - x + q, nr, Color(0.52, 0.62, 0.50) * lerpf(0.6, 1.05, clampf((p.y - 10.0) / 2.4, 0.0, 1.0)), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
	var me := ArrayMesh.new(); g.ekle(me, m.kabuk); l.ekle(me, m.yaprak); return me
static func agac(tohum: int, boy: float, tac: float, kart: int) -> ArrayMesh:
	var r := RandomNumberGenerator.new(); r.seed = tohum
	var g := Yigin.new()
	var l := Yigin.new()
	var kalin := boy * 0.022 + 0.05
	if boy > 12.0: kalin = 0.75
	if boy > 25.0: kalin = 1.1
	var gov := Color("#c9c2b8") if boy < 12.0 else Color("#fff4dc")
	var ust := Vector3(0, boy * 0.42, 0)
	_silindir(g, Vector3(0, -0.4, 0), ust, kalin * 1.35, kalin * 0.8, gov, 9)
	var merkez := Vector3(0, boy * 0.68, 0)
	for i in (9 if boy > 12.0 else 5):
		var t := TAU * i / (9 if boy > 12.0 else 5) + r.randf() * 0.5
		var uc := merkez + Vector3(cos(t) * tac * 0.6, r.randf_range(-0.12, 0.2) * boy, sin(t) * tac * 0.6)
		_silindir(g, ust - Vector3(0, r.randf() * boy * 0.1, 0), uc, kalin * 0.45, kalin * 0.12, gov, 5)
	for i in kart:
		var d := Vector3(r.randfn(), r.randfn(), r.randfn()).normalized()
		var p := merkez + Vector3(d.x * tac, d.y * boy * 0.27, d.z * tac) * pow(r.randf(), 0.4) * 0.86
		var e := (1.25 if boy < 12.0 else 2.3) * r.randf_range(0.8, 1.2)
		var nr := ((p - merkez) * Vector3(1.0 / tac, 1.0 / (boy * 0.27), 1.0 / tac) + Vector3(0, 0.45, 0)).normalized()
		var yz := Vector3(r.randfn(), r.randfn() * 0.8, r.randfn()).normalized()
		var x := yz.cross(Vector3.UP).normalized() * e
		var q := x.cross(yz).normalized() * e
		var ic := clampf((p - merkez).length() / tac, 0.0, 1.0)
		var ton := Color.WHITE * lerpf(0.55, 1.0, ic) * lerpf(0.78, 1.08, clampf((p.y - merkez.y) / (boy * 0.27) * 0.5 + 0.5, 0.0, 1.0))
		var s0 := l.v.size()
		l.dort(p - x - q, p + x - q, p + x + q, p - x + q, nr, ton, Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
		for k in range(s0, l.v.size()): l.n[k] = (nr + (l.v[k] - p).normalized() * 0.35).normalized()
	var h := Yigin.new(); h.iki = true
	for i in (3 if boy < 12.0 else 7):
		var t := r.randf() * TAU; var u := tac * sqrt(r.randf()) * 0.75; var p := merkez + Vector3(cos(t) * u, -boy * 0.05, sin(t) * u)
		h.dort(p, p, p, p, Vector3.UP, Color.WHITE, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(r.randf_range(0.25, 0.7) * (1.0 if boy < 12.0 else 1.8), boy * 1.15))
	var me := ArrayMesh.new()
	g.ekle(me, m.kabuk); l.ekle(me, m.yaprak); h.ekle(me, m.huzme_g)
	return me

static func _trafik() -> void: # ön yüz +z
	var g := Yigin.new(); var l := Yigin.new()
	var c := Color("#2b2f33")
	_silindir(g, Vector3.ZERO, Vector3(0, 3.5, 0), 0.07, 0.06, Color("#8b9195"), 8)
	g.kutu(Vector3(0, 3.1, 0.05), Vector3.RIGHT, Vector3.BACK, Vector3(0.36, 1.02, 0.24), c, true)
	for k in 3:
		var o := Vector3(0, 3.42 - k * 0.32, 0.18)
		g.kutu(o + Vector3(0, 0.14, 0.08), Vector3.RIGHT, Vector3.BACK, Vector3(0.28, 0.02, 0.18), c, true)
		for a in 12: l.ucgen(o, o + Vector3(cos(TAU * a / 12), sin(TAU * a / 12), 0) * 0.125, o + Vector3(cos(TAU * (a + 1) / 12), sin(TAU * (a + 1) / 12), 0) * 0.125, Vector3.BACK, Color.WHITE, Vector2(k, 0), Vector2(k, 0), Vector2(k, 0))
	m.trafik = ArrayMesh.new(); g.ekle(m.trafik, m.esya); m.trafik_i = ArrayMesh.new(); l.ekle(m.trafik_i, m.trafik_m)
	var e := Yigin.new()
	_silindir(e, Vector3.ZERO, Vector3(0, 4.3, 0), 0.08, 0.07, Color("#9aa0a4"), 8)
	e.kutu(Vector3(0, 4.1, 0.1), Vector3.RIGHT, Vector3.BACK, Vector3(0.5, 0.42, 0.6), Color("#f0b400"), true)
	e.kutu(Vector3(0, 4.1, 0.41), Vector3.RIGHT, Vector3.BACK, Vector3(0.26, 0.26, 0.03), Color("#101214"))
	for z: Array in [[0.40, 0.05, Color("#c8141c")], [0.31, 0.065, Color.WHITE]]:
		for a in 20: e.ucgen(Vector3(0, 2.75, z[1]), Vector3(cos(TAU * a / 20) * z[0], 2.75 + sin(TAU * a / 20) * z[0], z[1]), Vector3(cos(TAU * (a + 1) / 20) * z[0], 2.75 + sin(TAU * (a + 1) / 20) * z[0], z[1]), Vector3.BACK, z[2])
	m.eds = ArrayMesh.new(); e.ekle(m.eds, m.esya)
	var t := Yigin.new()
	for s: float in [-1.0, 1.0]:
		var n0 := t.v.size(); t.kutu(Vector3(0.24 * s, 1.49, -0.25), Vector3.RIGHT, Vector3.BACK, Vector3(0.44, 0.11, 0.2), Color.WHITE)
		for a in range(n0, t.v.size()): t.u[a] = Vector2(0.0 if s < 0.0 else 1.0, 0)
	m.tepe = ArrayMesh.new(); t.ekle(m.tepe, m.tepe_m)

static func leke(mat: Material, x: float, z: float) -> ArrayMesh:
	var g := Yigin.new()
	g.dort(Vector3(-x, 0, -z), Vector3(x, 0, -z), Vector3(x, 0, z), Vector3(-x, 0, z), Vector3.UP, Color.WHITE, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))
	var me := ArrayMesh.new(); g.ekle(me, mat)
	return me

static func lamba() -> ArrayMesh:
	var g := Yigin.new()
	var l := Yigin.new()
	var c := Color("#4a5054")
	_silindir(g, Vector3.ZERO, Vector3(0, 6.6, 0), 0.085, 0.05, c, 8)
	_silindir(g, Vector3(0, 6.5, 0), Vector3(0, 6.9, 1.5), 0.045, 0.035, c, 6)
	g.kutu(Vector3(0, 6.93, 1.75), Vector3.RIGHT, Vector3.BACK, Vector3(0.24, 0.09, 0.6), c)
	g.kutu(Vector3(0, 0.3, 0), Vector3.RIGHT, Vector3.BACK, Vector3(0.24, 0.6, 0.24), c)
	l.kutu(Vector3(0, 6.87, 1.75), Vector3.RIGHT, Vector3.BACK, Vector3(0.2, 0.04, 0.5), Color.WHITE, true)
	var me := ArrayMesh.new(); g.ekle(me, m.esya); l.ekle(me, m.lamba_isik)
	var h := Yigin.new(); var o := Vector3(0, 6.84, 1.75) # havada görünen ışık konisi
	for a in 14:
		var e := Vector3(cos(TAU * a / 14), 0, sin(TAU * a / 14)); var f := Vector3(cos(TAU * (a + 1) / 14), 0, sin(TAU * (a + 1) / 14)); var b := h.v.size()
		h.dort(o + e * 0.12, o + f * 0.12, o + f * 2.3 - Vector3(0, 6.6, 0), o + e * 2.3 - Vector3(0, 6.6, 0), (e + f).normalized(), Color.WHITE, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1))
		for k in range(b, h.v.size()): var w := h.v[k] - o; h.n[k] = Vector3(w.x, 0.3 * Vector2(w.x, w.z).length(), w.z).normalized()
	h.ekle(me, m.huzme_l)
	return me

static func bank() -> ArrayMesh:
	var g := Yigin.new()
	for i in 4: g.kutu(Vector3(0, 0.46, -0.18 + i * 0.12), Vector3.RIGHT, Vector3.BACK, Vector3(1.7, 0.04, 0.1), Color("#8d6239"), true)
	for i in 3: g.kutu(Vector3(0, 0.62 + i * 0.13, -0.27 - i * 0.03), Vector3.RIGHT, Vector3.BACK, Vector3(1.7, 0.1, 0.03), Color("#8d6239"), true)
	for s: float in [-0.68, 0.68]: g.kutu(Vector3(s, 0.22, -0.05), Vector3.RIGHT, Vector3.BACK, Vector3(0.06, 0.46, 0.42), Color("#2e3134"))
	var me := ArrayMesh.new(); g.ekle(me, m.esya)
	return me
