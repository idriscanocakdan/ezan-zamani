class_name Insan
extends Node3D
# Yürüyen insan: oyuncu, hikâye kişileri ve sokaktakiler. Ön yüz +z, boy 1.74 m.
const TEN := ["#e3b08a", "#d9a27b", "#c98e66", "#edc19f"]
var _g := Node3D.new()
var _kalca := []
var _diz := []
var _omuz := []
var _dirsek := []
var _bas := Node3D.new()
var _faz := 0.0
var _konus := 0.0
var konusuyor := false
static func lof(y: Yigin, h: Array, s := 12) -> void: # halkalar: [y, x yarıçapı, z yarıçapı, renk, z kayması]
	for a in h.size() - 1:
		var p: Array = h[a]; var q: Array = h[a + 1]
		for i in s:
			var t0 := TAU * i / s; var t1 := TAU * (i + 1) / s
			var A := Vector3(cos(t0) * p[1], p[0], sin(t0) * p[2] + p[4]); var B := Vector3(cos(t1) * p[1], p[0], sin(t1) * p[2] + p[4])
			var C := Vector3(cos(t1) * q[1], q[0], sin(t1) * q[2] + q[4]); var D := Vector3(cos(t0) * q[1], q[0], sin(t0) * q[2] + q[4])
			var eg: float = (float(p[1]) - float(q[1])) / maxf(absf(float(q[0]) - float(p[0])), 0.01) * signf(float(q[0]) - float(p[0]))
			var n0 := Vector3(cos(t0) / maxf(p[1], 0.02) * 0.1, eg * 0.7, sin(t0) / maxf(p[2], 0.02) * 0.1).normalized(); var n1 := Vector3(cos(t1) / maxf(p[1], 0.02) * 0.1, eg * 0.7, sin(t1) / maxf(p[2], 0.02) * 0.1).normalized()
			_uc(y, A, B, C, n0, n1, n1, p[3]); _uc(y, A, C, D, n0, n1, n0, p[3])
static func _uc(y: Yigin, a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, r: Color) -> void:
	var k := y.v.size(); var ort := (na + nb + nc).normalized(); var ters := (b - a).cross(c - a).dot(ort) > 0.0
	y.ucgen(a, b, c, ort, r)
	y.n[k] = na; y.n[k + 1] = nc if ters else nb; y.n[k + 2] = nb if ters else nc
func _parca(ust: Node3D, y: Yigin, o := Vector3.ZERO) -> Node3D:
	var m := MeshInstance3D.new(); var g := ArrayMesh.new(); y.ekle(g, Malzeme.m.insan); m.mesh = g; m.position = o; ust.add_child(m); return m
# g: {kadin, ten, sac, sacmod: kisa/uzun/yazma/kasket/kel, ust, alt, ayak, onluk, etek, biyik, boy, kilo}
func _init(g: Dictionary) -> void:
	add_child(_g); var K: bool = g.get("kadin", false); var w: float = g.get("kilo", 1.0) * (0.92 if K else 1.0)
	var ten := Color(g.get("ten", TEN[0])); var sac := Color(g.get("sac", "#33241c")); var ust := Color(g.get("ust", "#2f5d8a")); var alt := Color(g.get("alt", "#2b3240")); var ayak := Color(g.get("ayak", "#2a2522"))
	_g.scale = Vector3.ONE * float(g.get("boy", 0.95 if K else 1.0))
	var y := Yigin.new() # gövde
	lof(y, [[0.86, 0.0, 0.0, alt, 0.0], [0.87, 0.15 * w, 0.11 * w, alt, 0.0], [0.97, (0.175 if K else 0.165) * w, 0.122 * w, ust, 0.0], [1.10, (0.145 if K else 0.165) * w, 0.11 * w, ust, 0.0], [1.26, 0.172 * w, 0.120 * w, ust, 0.012 if K else 0.004], [1.36, 0.176 * w, 0.106 * w, ust, 0.0], [1.41, 0.158 * w, 0.088 * w, ust, -0.004], [1.445, 0.105, 0.070, ust, -0.010], [1.465, 0.060, 0.058, ust.darkened(0.2), -0.008], [1.467, 0.047, 0.048, ten, -0.008], [1.56, 0.043, 0.047, ten, 0.0]], 14)
	if g.get("etek", false): lof(y, [[1.0, 0.16 * w, 0.118 * w, alt, 0.0], [0.80, 0.215 * w, 0.17 * w, alt, 0.0], [0.34, 0.25 * w, 0.22 * w, alt, 0.0]], 14)
	if g.has("onluk"):
		var ok := Color(g.onluk); y.dort(Vector3(-0.12, 1.33, 0.13 * w), Vector3(0.12, 1.33, 0.13 * w), Vector3(0.17, 0.62, 0.155 * w), Vector3(-0.17, 0.62, 0.155 * w), Vector3.BACK, ok)
	else:
		for a in 4: y.kutu(Vector3(0, 1.05 + a * 0.1, 0.118 * w), Vector3.RIGHT, Vector3.BACK, Vector3(0.016, 0.016, 0.02), ust.darkened(0.45))
	_parca(_g, y)
	# baş
	_bas.position = Vector3(0, 1.53, 0.005); _g.add_child(_bas); y = Yigin.new()
	lof(y, [[0.0, 0.0, 0.0, ten, 0.02], [0.012, 0.045, 0.05, ten, 0.03], [0.05, 0.066, 0.078, ten, 0.018], [0.10, 0.076, 0.092, ten, 0.008], [0.15, 0.078, 0.096, ten, 0.0], [0.20, 0.066, 0.082, ten, -0.004], [0.232, 0.035, 0.045, ten, -0.006], [0.24, 0.0, 0.0, ten, -0.006]], 14)
	y.ucgen(Vector3(-0.013, 0.082, 0.1), Vector3(0.013, 0.082, 0.1), Vector3(0, 0.088, 0.123), Vector3(0, -0.5, 1), ten.darkened(0.08)); y.ucgen(Vector3(-0.013, 0.082, 0.1), Vector3(0, 0.13, 0.097), Vector3(0, 0.088, 0.123), Vector3(-1, 0, 0.7), ten); y.ucgen(Vector3(0.013, 0.082, 0.1), Vector3(0, 0.13, 0.097), Vector3(0, 0.088, 0.123), Vector3(1, 0, 0.7), ten)
	for s: float in [-1.0, 1.0]:
		y.kutu(Vector3(0.029 * s, 0.124, 0.090), Vector3.RIGHT, Vector3.BACK, Vector3(0.024, 0.011, 0.008), Color("#f2efe9"), true); y.kutu(Vector3(0.029 * s, 0.124, 0.092), Vector3.RIGHT, Vector3.BACK, Vector3(0.011, 0.011, 0.008), Color("#33261d"), true)
		y.kutu(Vector3(0.030 * s, 0.144, 0.091), Vector3(1, -0.12 * s, 0).normalized(), Vector3.BACK, Vector3(0.033, 0.007, 0.008), sac.darkened(0.1), true); y.kutu(Vector3(0.079 * s, 0.112, 0.0), Vector3.RIGHT, Vector3.BACK, Vector3(0.016, 0.046, 0.028), ten.darkened(0.06), true)
	y.kutu(Vector3(0, 0.054, 0.090), Vector3.RIGHT, Vector3.BACK, Vector3(0.042, 0.010, 0.010), Color("#a65648") if K else ten.darkened(0.28), true)
	if g.get("biyik", false): y.kutu(Vector3(0, 0.068, 0.097), Vector3.RIGHT, Vector3.BACK, Vector3(0.062, 0.014, 0.014), sac, true)
	var mod: String = g.get("sacmod", "uzun" if K else "kisa")
	if mod in ["kisa", "uzun"]: # alnı açık bırakan saç kabuğu
		lof(y, [[0.035, 0.050, 0.045, sac, -0.040], [0.07, 0.076, 0.062, sac, -0.036], [0.12, 0.083, 0.072, sac, -0.034], [0.165, 0.086, 0.094, sac, -0.014], [0.21, 0.078, 0.092, sac, -0.006], [0.245, 0.045, 0.055, sac, -0.006], [0.256, 0.0, 0.0, sac, -0.008]], 14)
		if mod == "uzun": lof(y, [[0.18, 0.084, 0.072, sac, -0.03], [0.08, 0.090, 0.055, sac, -0.048], [-0.05, 0.088, 0.045, sac, -0.058], [-0.13, 0.055, 0.028, sac, -0.062], [-0.15, 0.0, 0.0, sac, -0.06]], 12)
	elif mod == "yazma": # Karadeniz yazması
		var yz := Color(g.get("yazma", "#f2ede2"))
		lof(y, [[-0.05, 0.098, 0.088, yz, -0.012], [0.03, 0.089, 0.076, yz, -0.030], [0.12, 0.089, 0.082, yz, -0.026], [0.185, 0.085, 0.100, yz, -0.008], [0.225, 0.064, 0.080, yz, -0.006], [0.256, 0.0, 0.0, yz, -0.008]], 14); lof(y, [[-0.02, 0.05, 0.03, yz, 0.06], [-0.07, 0.11, 0.06, yz, 0.06], [-0.14, 0.0, 0.0, yz, 0.09]], 10)
	elif mod == "kasket":
		var ks := Color(g.get("kasket", "#54504a")); lof(y, [[0.10, 0.080, 0.068, sac, -0.034], [0.175, 0.084, 0.098, sac, -0.008]], 14)
		lof(y, [[0.172, 0.090, 0.106, ks, 0.0], [0.205, 0.106, 0.120, ks, 0.006], [0.240, 0.075, 0.088, ks, 0.004], [0.252, 0.0, 0.0, ks, 0.0]], 14); y.kutu(Vector3(0, 0.180, 0.125), Vector3.RIGHT, Vector3(0, -0.25, 1).normalized(), Vector3(0.13, 0.012, 0.07), ks.darkened(0.2), true)
	_parca(_bas, y)
	for s: float in [1.0, -1.0]: # bacak ve kol
		var bc: Color = alt if not g.get("etek", false) else Color("#2c2a2c")
		var k := Node3D.new(); k.position = Vector3(0.085 * s, 0.90, 0); _g.add_child(k); _kalca.append(k); y = Yigin.new(); lof(y, [[0.03, 0.082 * w, 0.092 * w, bc, 0.0], [-0.20, 0.072 * w, 0.080 * w, bc, 0.0], [-0.42, 0.054, 0.060, bc, 0.0]], 10); _parca(k, y)
		var d := Node3D.new(); d.position = Vector3(0, -0.42, 0); k.add_child(d); _diz.append(d); y = Yigin.new(); lof(y, [[0.03, 0.054, 0.060, bc, 0.0], [-0.14, 0.052, 0.060, bc, -0.008], [-0.40, 0.046, 0.052, bc, 0.0]], 10)
		lof(y, [[-0.38, 0.040, 0.048, ayak, 0.0], [-0.43, 0.048, 0.10, ayak, 0.045], [-0.475, 0.052, 0.128, ayak, 0.055], [-0.48, 0.0, 0.0, ayak, 0.05]], 10); _parca(d, y)
		var o := Node3D.new(); o.position = Vector3(0.183 * s * w, 1.375, 0); _g.add_child(o); _omuz.append(o); y = Yigin.new(); lof(y, [[0.052, 0.0, 0.0, ust, 0.0], [0.042, 0.026, 0.030, ust, 0.0], [0.015, 0.045, 0.048, ust, 0.0], [-0.04, 0.050, 0.054, ust, 0.0], [-0.14, 0.046, 0.050, ust, 0.0], [-0.27, 0.039, 0.042, ust, 0.0]], 10); _parca(o, y)
		var r := Node3D.new(); r.position = Vector3(0, -0.27, 0); o.add_child(r); _dirsek.append(r); y = Yigin.new(); var uz: bool = g.get("uzunkol", true)
		lof(y, [[0.02, 0.043, 0.045, ust if uz else ten, 0.0], [-0.22, 0.034, 0.036, ust if uz else ten, 0.0], [-0.225, 0.026, 0.028, ten, 0.0], [-0.27, 0.022, 0.040, ten, 0.006], [-0.35, 0.018, 0.030, ten, 0.012], [-0.37, 0.0, 0.0, ten, 0.012]], 10); _parca(r, y)
func canlan(dt: float, hiz: float) -> void: # adım boyu hızla uzar, ayak kaymaz
	var h := absf(hiz); var kos := clampf((h - 2.6) / 3.0, 0.0, 1.0); var ac := clampf(h / 1.4, 0.0, 1.0)
	_faz = fposmod(_faz + dt * h / lerpf(1.45, 2.5, kos) * TAU, TAU); _konus += dt
	for i in 2:
		var s := sin(_faz + PI * i); var c := cos(_faz + PI * i)
		_kalca[i].rotation.x = -s * lerpf(0.42, 0.85, kos) * ac - 0.10 * kos
		_diz[i].rotation.x = (maxf(0.0, c) * lerpf(0.75, 1.55, kos) + 0.06 + 0.25 * kos) * ac
		_omuz[i].rotation = Vector3(s * lerpf(0.36, 0.85, kos) * ac, 0, (0.10 if i == 0 else -0.10))
		_dirsek[i].rotation = Vector3(-lerpf(0.15, 1.45, kos) * ac - 0.14, 0, (-0.07 if i == 0 else 0.07))
	_g.position.y = absf(cos(_faz)) * lerpf(0.018, 0.05, kos) * ac - 0.012 * ac; _g.rotation.x = 0.13 * kos
	_bas.rotation = Vector3(sin(_konus * 5.0) * 0.05 if konusuyor else 0.0, sin(_konus * 0.6) * 0.12 * (1.0 - ac), 0)
	if konusuyor: _omuz[1].rotation.x = -0.5 - sin(_konus * 3.1) * 0.25; _dirsek[1].rotation.x = -1.1 - sin(_konus * 4.3) * 0.3
static func rastgele(R: RandomNumberGenerator) -> Dictionary:
	var k := R.randf() < 0.5; var yas := R.randf()
	var g := {"kadin": k, "ten": TEN[R.randi() % 4], "sac": ["#2a1d16", "#4a3322", "#171412", "#8a8680"][3 if yas > 0.8 else R.randi() % 3], "ust": ["#8c2f2b", "#2f5d8a", "#3d6b4b", "#d8d2c4", "#5a4a6b", "#b98a3e", "#2a2c33", "#7d8b95"][R.randi() % 8], "alt": ["#2b3240", "#3b352e", "#1f2024", "#6b6250", "#37475c"][R.randi() % 5], "boy": R.randf_range(0.90, 1.0) * (0.96 if k else 1.0), "kilo": R.randf_range(0.92, 1.2)}
	if k and yas > 0.55: g.sacmod = "yazma"; g.etek = true; g.yazma = ["#f2ede2", "#c9a3a0", "#9fb4c4", "#d9c48c", "#7a2f3a"][R.randi() % 5]
	elif not k and yas > 0.7: g.sacmod = "kasket"; g.biyik = true
	return g
