class_name Patika
# Yürüyüş yolu: duvar, bina ve suyun çevresinden dolaşan A* araması. Kareleri kilitlememek için parça parça çalışır.
const H := 2.0
const YON := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
static func _gecit(d: Dunya, a: Vector2, b: Vector2) -> bool:
	if d.karo(b) == null or not Yaya.gecer(d, b): return false
	for s: Dictionary in d.yakin("duvarlar", b, 1.6):
		if Geometry2D.get_closest_point_to_segment(b, s.a, s.b).distance_to(b) < 0.5 or Geometry2D.segment_intersects_segment(a, b, s.a, s.b) != null: return false
	return d.yakin("direk", b, 1.6).all(func(e: Dictionary) -> bool: return e.p.distance_to(b) > e.r + 0.4)
static func _it(y: Array, e: Array) -> void: # ikili yığın
	y.append(e); var i := y.size() - 1
	while i > 0:
		var u := (i - 1) >> 1
		if y[u][0] <= y[i][0]: break
		var t: Array = y[u]; y[u] = y[i]; y[i] = t; i = u
static func _cek(y: Array) -> Array:
	var o: Array = y[0]; var son: Array = y.pop_back()
	if y.is_empty(): return o
	y[0] = son; var i := 0
	while true:
		var c := i * 2 + 1
		if c >= y.size(): break
		if c + 1 < y.size() and y[c + 1][0] < y[c][0]: c += 1
		if y[i][0] <= y[c][0]: break
		var t: Array = y[c]; y[c] = y[i]; y[i] = t; i = c
	return o
static func bul(d: Dunya, p: Vector2, h: Vector2, agac: SceneTree = null) -> Dictionary: # {yol, tam}: tam değilse hedefe en yakın basılabilir yere gider
	var G := {Vector2i.ZERO: 0.0}; var O := {}; var K := {}; var y := [[p.distance_to(h), Vector2i.ZERO]]; var eni := Vector2i.ZERO; var en := p.distance_to(h); var say := 0
	while y and say < 16000:
		var c: Vector2i = _cek(y)[1]
		if K.has(c): continue
		K[c] = true; say += 1; var q := p + Vector2(c) * H; var u := q.distance_to(h)
		if u < en: en = u; eni = c
		if u < H * 1.1: break
		if agac and say % 130 == 0: await agac.process_frame
		for n: Vector2i in YON:
			var k := c + n
			if K.has(k): continue
			var g: float = G[c] + H * Vector2(n).length()
			if g >= G.get(k, INF) or not _gecit(d, q, p + Vector2(k) * H): continue
			G[k] = g; O[k] = c; _it(y, [g + 1.7 * (p + Vector2(k) * H).distance_to(h), k]) # hedefe doğru ağırlık: geniş alanda binlerce kare gezmesin
	var o := PackedVector2Array(); var c := eni
	while true:
		o.append(p + Vector2(c) * H)
		if not O.has(c): break
		c = O[c]
	o.reverse(); var tam := en < H * 1.5
	if tam: o.append(h)
	var s := PackedVector2Array([o[0]]); var i := 0 # gereksiz köşeleri at
	while i < o.size() - 1:
		var j := mini(i + 14, o.size() - 1)
		while j > i + 1 and not _duz(d, o[i], o[j]): j -= 1
		s.append(o[j]); i = j
	return {"yol": s, "tam": tam, "say": say}
static func _duz(d: Dunya, a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / 1.2); var e := a
	for i in range(1, n + 1):
		var q := a.lerp(b, float(i) / n)
		if not _gecit(d, e, q): return false
		e = q
	return true
