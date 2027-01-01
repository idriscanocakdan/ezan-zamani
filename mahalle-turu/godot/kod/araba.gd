class_name Araba
extends Node3D
# Oyuncunun arabası: tekerlekli sürüş, kayma, yokuş ve çarpışma.
var d: Dunya
var p := Vector2.ZERO
var a := 0.0
var hiz := 0.0
var _v := Vector2.ZERO
var _dir := 0.0
var _sap := 0.0
var _don := [0.0, 0.0, 0.0, 0.0]
var vites := 0
var devir := 0.2 # 0..1, motor sesi ve ibre için
var _saglam := Vector2.INF
var bos_depo := false
var bakimsiz := false
var hayalet := 0.0 # doğduktan sonra çarpışmasız geçen süre
var carpma := 0.0
var govde := Node3D.new()
var boya: StandardMaterial3D
var teker := []
var far: SpotLight3D
var leke: MeshInstance3D
var isiklar := {}
var tepe := MeshInstance3D.new()
var kokpit := Node3D.new() # araç içi görünüm
var direksiyon := Node3D.new()
var ibre := Node3D.new()
const GOZ := Vector3(0.36, 1.20, -0.12) # sürücü solda oturur
func _kokpit_kur() -> void:
	var y := Yigin.new(); var X := Vector3.RIGHT; var Z := Vector3.BACK; var sy := Color("#26282c"); var bej := Color("#8d8577")
	y.dort(Vector3(-0.80, 0.93, 0.62), Vector3(0.80, 0.93, 0.62), Vector3(0.74, 0.97, 1.22), Vector3(-0.74, 0.97, 1.22), Vector3.UP, sy) # torpido üstü
	y.dort(Vector3(-0.80, 0.93, 0.62), Vector3(0.80, 0.93, 0.62), Vector3(0.80, 0.50, 0.50), Vector3(-0.80, 0.50, 0.50), Vector3(0, 0.2, -1).normalized(), sy.lightened(0.07))
	y.kutu(Vector3(0, 0.80, 0.585), X, Z, Vector3(1.56, 0.03, 0.02), bej, true)
	y.kutu(Vector3(0.36, 0.955, 0.66), X, Z, Vector3(0.46, 0.13, 0.20), Color("#1b1c1f"), true) # gösterge siperi
	y.kutu(Vector3(-0.02, 0.84, 0.585), X, Z, Vector3(0.25, 0.15, 0.03), Color("#0c0d10"), true); y.kutu(Vector3(-0.02, 0.84, 0.568), X, Z, Vector3(0.22, 0.10, 0.004), Color("#2f4f7d"), true) # radyo
	for s: float in [-0.66, -0.28, 0.16, 0.70]: y.kutu(Vector3(s, 0.87, 0.60), X, Z, Vector3(0.11, 0.05, 0.03), Color("#101114"), true)
	y.kutu(Vector3(0, 0.56, 0.18), X, Z, Vector3(0.22, 0.20, 0.8), sy.lightened(0.04)); Malzeme._silindir(y, Vector3(0, 0.64, 0.30), Vector3(0, 0.80, 0.27), 0.012, 0.014, Color("#8a8e92"), 8); y.kutu(Vector3(0, 0.82, 0.265), X, Z, Vector3(0.05, 0.06, 0.05), Color("#141416"), true)
	for s: float in [-1.0, 1.0]:
		y.kutu(Vector3(0.79 * s, 0.72, -0.1), X, Z, Vector3(0.07, 0.46, 1.5), sy.lightened(0.05)); y.kutu(Vector3(0.755 * s, 0.78, -0.05), X, Z, Vector3(0.03, 0.10, 0.6), bej, true)
		for a in 5: # ön direk, tavana doğru
			var A := Vector3(0.76 * s, 0.95, 1.02).lerp(Vector3(0.60 * s, 1.44, 0.22), a / 5.0); var B := Vector3(0.76 * s, 0.95, 1.02).lerp(Vector3(0.60 * s, 1.44, 0.22), (a + 1) / 5.0); Malzeme._silindir(y, A, B, 0.032, 0.032, sy.lightened(0.12), 8)
	y.dort(Vector3(-0.62, 1.45, 0.24), Vector3(0.62, 1.45, 0.24), Vector3(0.62, 1.47, -0.9), Vector3(-0.62, 1.47, -0.9), Vector3.DOWN, Color("#b9b3a6"))
	y.kutu(Vector3(0, 1.35, 0.36), X, Z, Vector3(0.24, 0.065, 0.02), Color("#141518"), true); y.kutu(Vector3(0, 1.35, 0.348), X, Z, Vector3(0.22, 0.05, 0.004), Color("#8fa6b5"), true)
	for s: float in [-0.085, 0.085]: # göstergeler, sürücüye bakar
		var o := Vector3(0.36 + s, 0.965, 0.553)
		for i in 20:
			var t := TAU * i / 20; var t1 := TAU * (i + 1) / 20; y.ucgen(o, o + Vector3(cos(t), sin(t), 0) * 0.058, o + Vector3(cos(t1), sin(t1), 0) * 0.058, Vector3.FORWARD, Color("#0b0d12"))
		for i in 9: var t := deg_to_rad(225.0 - i * 33.75); y.kutu(o + Vector3(-cos(t), sin(t), 0) * 0.048 - Vector3(0, 0, 0.002), Vector3(-cos(t), sin(t), 0), Z, Vector3(0.011, 0.003, 0.002), Color.WHITE, true)
	var g := ArrayMesh.new(); y.ekle(g, Malzeme.m.ic); var n := MeshInstance3D.new(); n.mesh = g; kokpit.add_child(n)
	y = Yigin.new() # direksiyon
	for i in 28:
		var t := TAU * i / 28; var t1 := TAU * (i + 1) / 28; Malzeme._silindir(y, Vector3(cos(t), sin(t), 0) * 0.185, Vector3(cos(t1), sin(t1), 0) * 0.185, 0.0155, 0.0155, Color("#17181b"), 8)
	for t: float in [0.0, PI, -PI / 2]: y.kutu(Vector3(cos(t), sin(t), 0) * 0.10, Vector3(cos(t), sin(t), 0), Z, Vector3(0.16, 0.035, 0.016), Color("#2b2d31"), true)
	y.kutu(Vector3(0, 0, -0.008), X, Z, Vector3(0.12, 0.085, 0.03), Color("#222428"), true)
	g = ArrayMesh.new(); y.ekle(g, Malzeme.m.ic); n = MeshInstance3D.new(); n.mesh = g; direksiyon.add_child(n); var tasi := Node3D.new(); tasi.position = Vector3(0.36, 0.865, 0.42); tasi.rotation.x = 0.42; tasi.add_child(direksiyon); kokpit.add_child(tasi)
	y = Yigin.new(); y.kutu(Vector3(0, 0.02, 0), X, Z, Vector3(0.004, 0.05, 0.003), Color("#ff5a36"), true); g = ArrayMesh.new(); y.ekle(g, Malzeme.m.ic); n = MeshInstance3D.new(); n.mesh = g; ibre.add_child(n); ibre.position = Vector3(0.445, 0.965, 0.549); kokpit.add_child(ibre)
	kokpit.visible = false; govde.add_child(kokpit)
func iceriden(ic: bool) -> void:
	kokpit.visible = ic; _m1.visible = not ic; _m2.visible = not ic

var _m1 := MeshInstance3D.new()
var _m2 := MeshInstance3D.new()
var arac := 0
const TEKER := [Vector3(-0.75, 0.31, 1.3), Vector3(0.75, 0.31, 1.3), Vector3(-0.75, 0.31, -1.28), Vector3(0.75, 0.31, -1.28)]
func giydir(i: int, renk: Color) -> void:
	arac = i; boya.albedo_color = renk; _m1.mesh = Malzeme.m.govde[i]; _m2.mesh = Malzeme.m.parca[i]
	var t: Dictionary = ArabaModel.ARAC[i]
	for k in 4: ArabaModel.teker_tak(teker[k], i, TEKER[k]); _ty[k] = teker[k].position.y
	for l: Array in isiklar.values():
		for q: Node3D in l: var w: Vector3 = ArabaModel.yer(i)[q.get_meta("ad")]; q.position = Vector3(w.x * q.get_meta("s"), w.y, w.z)
	tepe.position = Vector3(0, t.tav + 0.0 + t.get("kalk", 0.0) - 1.40, 0)

func _init(pd: Dunya) -> void: d = pd; zemin = Zemin.new(pd); fizik = AracFizik.new()

func _ready() -> void:
	for n: Node3D in [zemin, fizik]: n.top_level = true; add_child(n)
	add_child(govde)
	boya = Malzeme.m.boya.duplicate(); _m1.material_override = boya; govde.add_child(_m1); govde.add_child(_m2)
	for w: Vector3 in TEKER:
		var t := MeshInstance3D.new(); t.mesh = Malzeme.m.teker; t.position = w; add_child(t); teker.append(t)
	for s: float in [-0.53, 0.53]:
		_lamba("on", Vector3(s, 0.615, 2.15), Vector2(0.24, 0.06), Color(1, 0.96, 0.85), 4.0)
		_lamba("fren", Vector3(s * 0.94, 0.755, -2.185), Vector2(0.25, 0.034), Color(1, 0.05, 0.03), 1.7)
	giydir(0, boya.albedo_color); _kokpit_kur()
	tepe.mesh = Malzeme.m.tepe; tepe.visible = false; govde.add_child(tepe)
	leke = MeshInstance3D.new(); leke.mesh = Malzeme.m.far; leke.position = Vector3(0, 0.02, 11.5); leke.visible = false; add_child(leke)
	far = SpotLight3D.new(); far.position = Vector3(0, 0.75, 2.2); far.rotation = Vector3(deg_to_rad(-5), PI, 0)
	far.spot_range = 48; far.spot_angle = 34; far.light_energy = 9; far.light_color = Color(1, 0.94, 0.8); far.visible = false; govde.add_child(far)

func _lamba(ad: String, o: Vector3, e: Vector2, r: Color, g: float) -> void:
	var q := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(e.x, e.y, 0.015); q.mesh = b; q.position = o
	var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color = r * g; q.material_override = s
	q.set_meta("ad", ad); q.set_meta("s", signf(o.x)); q.rotation.y = signf(o.x) * (0.34 if o.z > 0.0 else -0.26)
	q.visible = false; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; govde.add_child(q)
	if not isiklar.has(ad): isiklar[ad] = []
	isiklar[ad].append(q)

var fizik: AracFizik # Easy Vehicle Physics (MIT): dört tekerin yayı, tutuşu ve motoru ayrı hesaplanır
var zemin: Zemin
var _yp := Vector2.INF # en son yazdıklarımız; dışarıdan değiştirilirse araba oraya konur
var _yv := Vector2.INF
var _ya := INF
var _ters := 0.0
var _ty := [0.31, 0.31, 0.31, 0.31] # takılı tekerin dingil yüksekliği
func koy(pp: Vector2, pa: float) -> void:
	p = pp; a = pa; vites = 0; devir = 0.14; _v = Vector2.ZERO; _dir = 0; _sap = 0; hiz = 0; _saglam = Vector2.INF; _ters = 0.0
	zemin.guncelle(p, Vector2.ZERO, true); fizik.koy(zemine(d, p, a).rotated_local(Vector3.UP, PI).translated(Vector3(0, 0.05, 0))); _yaz(); transform = zemine(d, p, a)
func _yaz() -> void: _yp = p; _yv = _v; _ya = a

func adim(_dt: float, g: Dictionary, _oteki: Array) -> void:
	if p != _yp or a != _ya: var v := _v; koy(p, a); _v = v
	if _v != _yv: fizik.hizlan(Vector3(_v.x, 0, _v.y))
	zemin.guncelle(p, _v)
	if not zemin.hazir(p): fizik.dur(); return
	fizik.sur(0.0 if bos_depo else g.gaz * (0.7 if bakimsiz else 1.0), g.fren, -g.yon, g.el, g.drift, g.get("tutus", 1.0))
	var t := fizik.ara(); var i := -t.basis.z; transform = t.rotated_local(Vector3.UP, PI)
	p = Vector2(t.origin.x, t.origin.z)
	if absf(i.y) < 0.9: a = atan2(i.x, i.z)
	_v = Vector2(fizik.linear_velocity.x, fizik.linear_velocity.z); hiz = -(fizik.linear_velocity * t.basis).z; _sap = fizik.angular_velocity.y
	_dir = -(fizik.tk[0].rotation.y + fizik.tk[1].rotation.y) * 0.5
	vites = maxi(0, fizik.current_gear - 1); devir = clampf(0.14 + 0.86 * (fizik.motor_rpm - fizik.idle_rpm) / (fizik.max_rpm - fizik.idle_rpm), 0.14, 1.0)
	carpma = fizik.darbe; fizik.darbe = 0.0; _yaz()
	_ters = _ters + _dt if t.basis.y.y < 0.35 and absf(hiz) < 2.0 or t.origin.y < d.y(p) - 1.5 else 0.0
	if _ters > 1.2: koy(_saglam if _saglam != Vector2.INF else p, a); return # devrildi: düzelt
	for b: Dictionary in d.yakin("binalar", p, 1.0):
		if Geometry2D.is_point_in_polygon(p, b.r):
			if _saglam != Vector2.INF: koy(_saglam, a)
			return
	_saglam = p; poz(_dt)

static func zemine(dd: Dunya, q: Vector2, aa: float) -> Transform3D:
	var e := dd.egim(q)
	var n := Vector3(-e.x, 1, -e.y).normalized()
	var f := Vector3(sin(aa), 0, cos(aa)); f = (f - n * f.dot(n)).normalized()
	return Transform3D(Basis(n.cross(f), n, f), Vector3(q.x, dd.y(q) + 0.03, q.y))

func poz(dt: float) -> void:
	direksiyon.rotation.z = -_dir * 5.0; ibre.rotation.z = deg_to_rad(-135.0 + clampf(absf(hiz) * 3.6 / 160.0, 0, 1) * 270.0)
	leke.global_transform = zemine(d, p, a).translated_local(Vector3(0, 0.02, 11.5))
	for i in 4: # teker kendi yayı kadar iner kalkar
		_don[i] = fposmod(_don[i] + fizik.tk[i].spin * dt, TAU); teker[i].position.y = _ty[i] + fizik.tk[i].position.y - fizik.tk[i].spring_current_length - 0.31
		teker[i].rotation = Vector3(_don[i], fizik.tk[i].rotation.y, 0)

func isik(fren: bool, acik: bool) -> void:
	far.visible = acik; leke.visible = acik
	for q: Node3D in isiklar.on: q.visible = acik
	for q: Node3D in isiklar.fren: q.visible = fren or acik
