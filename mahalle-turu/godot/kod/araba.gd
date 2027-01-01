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
var _ivme := 0.0
var _don := 0.0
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

var _m1 := MeshInstance3D.new()
var _m2 := MeshInstance3D.new()
var arac := 0
const TEKER := [Vector3(-0.75, 0.31, 1.3), Vector3(0.75, 0.31, 1.3), Vector3(-0.75, 0.31, -1.28), Vector3(0.75, 0.31, -1.28)]
func giydir(i: int, renk: Color) -> void:
	arac = i; boya.albedo_color = renk; _m1.mesh = Malzeme.m.govde[i]; _m2.mesh = Malzeme.m.parca[i]
	var t: Dictionary = ArabaModel.ARAC[i]; var o: float = t.get("teker", 1.0)
	for k in 4: teker[k].scale = Vector3.ONE * o; teker[k].position = Vector3(TEKER[k].x * t.get("gen", 1.0), 0.31 * o, TEKER[k].z)
	for l: Array in isiklar.values():
		for q: Node3D in l: q.position.y = q.get_meta("y") + t.get("kalk", 0.0); q.position.z = q.get_meta("z") + (0.33 if t.has("kes") and q.get_meta("z") < 0.0 else 0.0)
	tepe.position = Vector3(0, (1.40 - 0.93) * (t.get("yuk", 1.0) - 1.0) + t.get("kalk", 0.0), 0)

func _init(pd: Dunya) -> void: d = pd

func _ready() -> void:
	add_child(govde)
	boya = Malzeme.m.boya.duplicate(); _m1.material_override = boya; govde.add_child(_m1); govde.add_child(_m2)
	for w: Vector3 in TEKER:
		var t := MeshInstance3D.new(); t.mesh = Malzeme.m.teker; t.position = w; add_child(t); teker.append(t)
	giydir(0, boya.albedo_color)
	for s: float in [-0.53, 0.53]:
		_lamba("on", Vector3(s, 0.615, 2.15), Vector2(0.33, 0.15), Color(1, 0.96, 0.85), 4.0)
		_lamba("fren", Vector3(s * 0.94, 0.755, -2.185), Vector2(0.27, 0.15), Color(1, 0.08, 0.05), 3.0)
	tepe.mesh = Malzeme.m.tepe; tepe.visible = false; govde.add_child(tepe)
	leke = MeshInstance3D.new(); leke.mesh = Malzeme.m.far; leke.position = Vector3(0, 0.02, 11.5); leke.visible = false; add_child(leke)
	far = SpotLight3D.new(); far.position = Vector3(0, 0.75, 2.2); far.rotation = Vector3(deg_to_rad(-5), PI, 0)
	far.spot_range = 48; far.spot_angle = 34; far.light_energy = 9; far.light_color = Color(1, 0.94, 0.8); far.visible = false; govde.add_child(far)

func _lamba(ad: String, o: Vector3, e: Vector2, r: Color, g: float) -> void:
	var q := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(e.x, e.y, 0.015); q.mesh = b; q.position = o
	var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color = r * g; q.material_override = s
	q.set_meta("y", o.y); q.set_meta("z", o.z)
	q.visible = false; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; govde.add_child(q)
	if not isiklar.has(ad): isiklar[ad] = []
	isiklar[ad].append(q)

func koy(pp: Vector2, pa: float) -> void:
	p = pp; a = pa; _v = Vector2.ZERO; _dir = 0; _sap = 0; hiz = 0; _saglam = Vector2.INF; hayalet = 5.0; poz(0)

func adim(dt: float, g: Dictionary, oteki: Array) -> void:
	carpma = 0.0
	var n := ceili(dt / 0.009)
	for i in n: _alt(dt / n, g, oteki)
	if hayalet > 0.0:
		hayalet -= dt
		if hayalet <= 0.0: # biriyle üst üsteyken katılaşma
			for o: Dictionary in oteki:
				if (o.p as Vector2).distance_to(p) < 5.5: hayalet = 0.5
	poz(dt)

func _alt(dt: float, g: Dictionary, oteki: Array) -> void:
	var f := Vector2(sin(a), cos(a))
	var r := Vector2(-f.y, f.x)
	var vf := _v.dot(f)
	var vr := _v.dot(r)
	var v0 := vf
	var gaz: float = 0.0 if bos_depo else g.gaz * (0.7 if bakimsiz else 1.0)
	if gaz > 0.0: vf += (9.0 if vf < -0.3 else 5.4 * (1.0 - clampf(vf / 41.0, 0, 1))) * gaz * dt
	if g.fren > 0.0: vf = maxf(0.0, vf - 10.5 * dt) if vf > 0.4 else maxf(-8.0, vf - 3.6 * dt)
	if g.el: vf -= signf(vf) * minf(absf(vf), 7.0 * dt)
	vf -= vf * (0.0009 * absf(vf) + (0.01 if gaz > 0.0 else 0.035)) * dt * 3.0
	var e := d.egim(p)
	var yokus := -e.dot(f) * 8.0
	if not g.el and not (g.fren > 0.0 and absf(vf) < 0.4) and (absf(vf) > 0.15 or absf(yokus) > 0.6 or gaz > 0.0): vf += yokus * dt
	elif gaz <= 0.0 and g.fren <= 0.0 and absf(vf) < 0.15: vf = 0.0
	var ist: float = g.yon * 0.58 / (1.0 + absf(vf) / 10.0)
	_dir += clampf(ist - _dir, -2.2 * dt, 2.2 * dt)
	var kay: bool = g.drift and absf(vf) > 4.0
	var yw := -vf * tan(_dir) / 2.55
	var lim = (13.0 if kay else 8.5 * g.get("tutus", 1.0)) / maxf(1.0, absf(vf))
	yw = clampf(yw * (1.7 if kay else 1.0), -lim, lim)
	_sap += (yw - _sap) * minf(1.0, (5.0 if kay else 11.0) * dt)
	a += _sap * dt
	var tut: float = (3.6 if kay else (5.0 if g.el else 15.0 * g.get("tutus", 1.0))) * dt
	vr -= clampf(vr, -tut, tut)
	if kay and gaz > 0.0: vf += 1.5 * dt
	_ivme = (vf - v0) / dt; hiz = vf
	_v = f * vf + r * vr
	p += _v * dt
	_carp(oteki)
	for b: Dictionary in d.yakin("binalar", p, 1.0):
		if Geometry2D.is_point_in_polygon(p, b.r):
			if _saglam != Vector2.INF: p = _saglam; _v = Vector2.ZERO
			return
	_saglam = p

func _it(o: float, q: Vector2, en: float, ov := Vector2.ZERO) -> void:
	var f := Vector2(sin(a), cos(a))
	var n := p + f * o - q
	var l := n.length()
	if l >= en or l < 0.00001: return
	n /= l
	p += n * (en - l)
	var vn := (_v - ov).dot(n)
	if vn < 0.0:
		_v -= n * vn * 1.22; carpma = maxf(carpma, -vn)
		a += clampf((f.y * n.x - f.x * n.y) * o * -vn * 0.012, -0.05, 0.05)

func _carp(oteki: Array) -> void:
	for o: float in [1.32, 0.0, -1.32]:
		var q := p + Vector2(sin(a), cos(a)) * o
		for s: Dictionary in d.yakin("duvarlar", q, 0.84): _it(o, Geometry2D.get_closest_point_to_segment(p + Vector2(sin(a), cos(a)) * o, s.a, s.b), 0.84)
		for s: Dictionary in d.yakin("direk", q, 2.0): _it(o, s.p, 0.84 + s.r)
		if hayalet > 0.0: continue
		for k: Dictionary in oteki:
			if k.hayalet or (k.p as Vector2).distance_to(p) > 7.0: continue
			for w: float in [1.2, -1.2]: _it(o, k.p + Vector2(sin(k.a), cos(k.a)) * w, 1.68, Vector2(sin(k.a), cos(k.a)) * k.v)

static func zemine(dd: Dunya, q: Vector2, aa: float) -> Transform3D:
	var e := dd.egim(q)
	var n := Vector3(-e.x, 1, -e.y).normalized()
	var f := Vector3(sin(aa), 0, cos(aa)); f = (f - n * f.dot(n)).normalized()
	return Transform3D(Basis(n.cross(f), n, f), Vector3(q.x, dd.y(q) + 0.03, q.y))

func poz(dt: float) -> void:
	transform = zemine(d, p, a)
	_don += hiz * dt / 0.31
	var k := minf(1.0, 7.0 * dt)
	govde.rotation.x += (clampf(_ivme * -0.0055, -0.05, 0.05) - govde.rotation.x) * k
	govde.rotation.z += (clampf(_sap * hiz * -0.006, -0.06, 0.06) - govde.rotation.z) * k
	for i in 4: teker[i].rotation = Vector3(_don, -_dir * 1.1 if i < 2 else 0.0, 0)
	for m: GeometryInstance3D in [govde.get_child(0), govde.get_child(1)]: m.transparency = 0.45 if hayalet > 0.0 else 0.0

func isik(fren: bool, acik: bool) -> void:
	far.visible = acik; leke.visible = acik
	for q: Node3D in isiklar.on: q.visible = acik
	for q: Node3D in isiklar.fren: q.visible = fren or acik
