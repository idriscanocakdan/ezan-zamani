class_name Zemin
extends Node3D
# Fizik motorunun dokunduğu dünya: arazi, kaldırım, duvar ve direkler. Arabanın çevresinde parça parça kurulur.
const B := 30.0 # iki arazi hücresi
var d: Dunya
var _c: Cografya
var par := {} # Vector2i -> StaticBody3D
func _init(pd: Dunya) -> void: d = pd
static func yer(p: Vector2) -> Vector2i: return Vector2i((p / B).floor())
func hazir(p: Vector2) -> bool: return par.has(yer(p))
func guncelle(p: Vector2, v: Vector2, hemen := false) -> void:
	if _c != d.c: _c = d.c; temizle()
	var l := [yer(p)]
	for o: Vector2 in [v * 0.6, v * 1.3, Vector2(9, 9), Vector2(-9, 9), Vector2(9, -9), Vector2(-9, -9)]:
		if not yer(p + o) in l: l.append(yer(p + o))
	for k: Vector2i in l:
		if not par.has(k) and _kur(k) and not hemen and k != l[0]: break # karede bir parça
	if par.size() > 24:
		for k: Vector2i in par.keys():
			if ((Vector2(k) + Vector2(0.5, 0.5)) * B).distance_to(p) > 110.0: par[k].queue_free(); par.erase(k)
func temizle() -> void:
	for n: Node in par.values(): n.queue_free()
	par.clear()
func _kur(k: Vector2i) -> bool:
	var o := Vector2(k) * B
	for q: Vector2 in [o + Vector2(0.1, 0.1), o + Vector2(B - 0.1, 0.1), o + Vector2(0.1, B - 0.1), o + Vector2(B - 0.1, B - 0.1)]:
		if d.karo(q) == null: return false
	var ka := d.karo(o + Vector2(B, B) * 0.5); var b := StaticBody3D.new(); b.add_to_group("Road"); b.position = Vector3(o.x, 0, o.y)
	var u := func(q: Vector2, h: float) -> Vector3: return Vector3(q.x - o.x, ka.y(q) + h, q.y - o.y)
	var y := PackedVector3Array()
	for i in 2:
		for j in 2:
			var g := Karo.G; var q := o + Vector2(i, j) * g # çizilen araziyle aynı köşegen
			var A: Vector3 = u.call(q, 0.03); var C: Vector3 = u.call(q + Vector2(g, g), 0.03)
			y.append_array([A, u.call(q + Vector2(g, 0), 0.03), C, A, C, u.call(q + Vector2(0, g), 0.03)])
	var orta := o + Vector2(B, B) * 0.5; var r := B * 0.72
	for s: Dictionary in d.yakin("bordur", orta, r):
		var m: Vector2 = (s.r[0] + s.r[2]) * 0.5
		if yer(m) != k: continue
		var A: Vector3 = u.call(s.r[0], Karo.KAL_Y); var C: Vector3 = u.call(s.r[2], Karo.KAL_Y)
		y.append_array([A, u.call(s.r[1], Karo.KAL_Y), C, A, C, u.call(s.r[3], Karo.KAL_Y)])
	_ekle(b, y)
	var w := PackedVector3Array()
	for s: Dictionary in d.yakin("duvarlar", orta, r):
		var A: Vector3 = u.call(s.a, -1.5); var C: Vector3 = u.call(s.b, -1.5); var U := Vector3(0, 5.5, 0)
		w.append_array([A, C, C + U, A, C + U, A + U])
	if w.size(): _ekle(b, w)
	for s: Dictionary in d.yakin("direk", orta, r):
		if yer(s.p) != k: continue
		var z := CollisionShape3D.new(); var sil := CylinderShape3D.new(); sil.radius = maxf(s.r, 0.08); sil.height = 4.0; z.shape = sil; z.position = u.call(s.p, 1.6); b.add_child(z)
	add_child(b); par[k] = b
	return true
func _ekle(b: StaticBody3D, y: PackedVector3Array) -> void:
	var z := CollisionShape3D.new(); var s := ConcavePolygonShape3D.new(); s.backface_collision = true; s.set_faces(y); z.shape = s; b.add_child(z)
