class_name Kalabalik
extends Node3D
# Kaldırımda yürüyen Ünyeliler. Yalnızca oyuncunun çevresinde bulunurlar.
const SAYI := 12
var d: Dunya
var l := []
var _t := 0.0
var _R := RandomNumberGenerator.new()
func _init(pd: Dunya) -> void: d = pd
func temizle() -> void:
	for o: Dictionary in l: o.n.queue_free()
	l.clear()
func _nokta(o: Dictionary) -> Array: # [nokta, yön]
	var k: int = o.k; var A: Vector2 = o.yol.p[k]; var B: Vector2 = o.yol.p[k + 1]; var u := (B - A).normalized()
	return [A + u * o.u + Vector2(-u.y, u.x) * o.yan * (o.yol.en / 2.0 + 1.15), u * o.s]
func _cekil(o: Dictionary, dt: float, p: Vector2, ar: Araba, suruyor: bool) -> void: # oyuncuya omuz verir, gelen arabadan kaçar
	var it := Vector2.ZERO; var v := 1.2
	if not suruyor and o.q.distance_to(p) < 0.7: it = (o.q - p).normalized() * 0.8; v = 3.0
	elif suruyor and absf(ar.hiz) > 1.0:
		var f := Vector2(sin(ar.a), cos(ar.a)) * signf(ar.hiz); var r: Vector2 = o.q - ar.p; var yan := f.orthogonal(); var u := r.dot(f); var e := r.dot(yan)
		if u > -2.6 and u < 3.5 + absf(ar.hiz) * 1.1 and absf(e) < 1.7: it = yan * (2.1 * (signf(e) if e != 0.0 else 1.0) - e) + o.it; v = 5.5
	o.it = o.it.move_toward(it, v * dt) if it == Vector2.ZERO or Yaya.gecer(d, o.q + (it - o.it).limit_length(0.5)) else o.it
func guncelle(dt: float, p: Vector2, gece: float, ar: Araba, suruyor: bool) -> void:
	_t -= dt; var ist := int(SAYI * (0.35 if gece > 0.5 else 1.0))
	if _t < 0.0 and l.size() < ist:
		_t = 0.12
		for _n in 4: if _dogur(p, _n < 3): break
	for o: Dictionary in l.duplicate():
		o.u += o.s * o.v * dt; var L: float = o.yol.p[o.k].distance_to(o.yol.p[o.k + 1])
		if o.u > L or o.u < 0.0:
			var y: int = o.k + (1 if o.s > 0.0 else -1)
			if y < 0 or y >= o.yol.p.size() - 1: o.s = -o.s; o.u = clampf(o.u, 0.0, L)
			else: o.k = y; o.u = 0.0 if o.s > 0.0 else o.yol.p[y].distance_to(o.yol.p[y + 1])
		var q := _nokta(o); var z: Vector2 = q[0]; _cekil(o, dt, p, ar, suruyor); o.q = o.q.lerp(z + o.it, minf(1.0, dt * 9.0))
		if z.distance_to(p) > 95.0: o.n.queue_free(); l.erase(o); continue
		o.bak -= dt
		if o.bak < 0.0: o.bak = 0.4; if not Yaya.gecer(d, z): o.s = -o.s; o.u += o.s * 1.2
		o.n.position = Vector3(o.q.x, Yaya.zemin(d, o.q), o.q.y); o.n.rotation.y = lerp_angle(o.n.rotation.y, atan2(q[1].x, q[1].y), minf(1.0, dt * 6.0))
		var uz := z.distance_to(p); o.can = o.get("can", 0.0) + dt # uzaktakiler seyrek canlanır
		if uz < 55.0 and o.can > (0.0 if uz < 14.0 else 0.05 if uz < 30.0 else 0.1): o.n.canlan(o.can, o.v); o.can = 0.0
func _gorunur(a: Vector2, b: Vector2) -> bool:
	for s: Dictionary in d.yakin("duvarlar", (a + b) / 2.0, a.distance_to(b) / 2.0):
		if Geometry2D.segment_intersects_segment(a, b, s.a, s.b) != null: return false
	return true
func _dogur(p: Vector2, gorsun := false) -> bool: # önce oyuncunun gördüğü sokaklar
	var s := d.yakin("yollar_i", p, 75.0); if s.is_empty(): return false
	var e: Dictionary = s[_R.randi() % s.size()]; var k: int = -1
	for i in e.yol.p.size() - 1:
		if e.yol.p[i].distance_to(e.a) < 0.1: k = i
	if k < 0 or e.yol.tur == "primary": return false
	var o := {"yol": e.yol, "k": k, "u": _R.randf() * e.a.distance_to(e.b), "s": 1.0 if _R.randf() < 0.5 else -1.0, "yan": 1.0 if _R.randf() < 0.5 else -1.0, "v": _R.randf_range(0.9, 1.5), "bak": 0.0, "it": Vector2.ZERO}
	var z: Vector2 = _nokta(o)[0]
	if z.distance_to(p) < 9.0 or (gorsun and z.distance_to(p) > 55.0) or not Yaya.gecer(d, z) or (gorsun and not _gorunur(p, z)): return false
	o.q = z; o.n = Insan.new(Insan.rastgele(_R)); o.n.position = Vector3(z.x, d.y(z), z.y); add_child(o.n); l.append(o)
	for m: Node in o.n.find_children("*", "MeshInstance3D", true, false): (m as MeshInstance3D).visibility_range_end = 70.0; (m as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return true
