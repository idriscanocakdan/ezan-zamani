class_name Yerel
# Sunucu yokken: oyunun içindeki Ünye paketi, yakın sokaklarda arama, iş ve yol tarifi.
static func karo(kutu: String) -> Array:
	var y := "res://veri/paket/" + kutu.replace(",", "_") + ".gz"
	if not FileAccess.file_exists(y): return []
	return [FileAccess.get_file_as_bytes(y).decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)]

static func var_mi(la: float, lo: float) -> bool: # bu yerin haritası pakette var mı
	var c := Cografya.new(la, lo); var k := Dunya.hucre(c.xz(la, lo))
	return var_kutu(c.kutu(k.x, k.y))
static func var_kutu(kutu: String) -> bool: return FileAccess.file_exists("res://veri/paket/" + kutu.replace(",", "_") + ".gz")

static func _yollar(d: Dunya) -> Array:
	var o := []
	for k: Variant in d.karolar.values():
		if k != null: o.append_array(k.yollar.filter(func(y: Dictionary) -> bool: return not y.yaya))
	return o

static func sokak(d: Dunya, s: String, p: Vector2) -> Array:
	var o := {}
	var ara := Harita.sade(s)
	for y: Dictionary in _yollar(d):
		if y.ad == "" or not ara in Harita.sade(y.ad): continue
		var q: Vector2 = y.p[y.p.size() / 2]
		if not o.has(y.ad) or q.distance_to(p) < o[y.ad].distance_to(p): o[y.ad] = q
	var l := o.keys().map(func(a: String) -> Dictionary: var g := d.c.ll(o[a]); return {"name": a, "lat": g.x, "lon": g.y, "m": o[a].distance_to(p)})
	l.sort_custom(func(x: Dictionary, z: Dictionary) -> bool: return x.m < z.m)
	return l.slice(0, 5)

static func isler(d: Dunya, p: Vector2) -> Array:
	var l := _yollar(d).filter(func(y: Dictionary) -> bool: return y.ad != "" and y.p[y.p.size() / 2].distance_to(p) > 220.0)
	l.shuffle()
	var o := []
	var yuk := ["Sıcak ekmek", "Küçük paket", "Market siparişi", "Koli", "Çiçek buketi", "Yedek parça"]; yuk.shuffle()
	for y: Dictionary in l:
		if o.size() == 3: break
		if o.any(func(z: Dictionary) -> bool: return z.ad == y.ad): continue
		var q: Vector2 = y.p[y.p.size() / 2]
		var g := d.c.ll(q)
		o.append({"yuk": yuk[o.size()], "ad": y.ad, "la": g.x, "lo": g.y, "m": roundi(q.distance_to(p)), "odul": roundi(40.0 + q.distance_to(p) / 1000.0 * 45.0)})
	o.sort_custom(func(x: Dictionary, z: Dictionary) -> bool: return x.m < z.m)
	return o

static var _d := {}
static func _dar() -> Dictionary:
	if _d.is_empty(): _d = JSON.parse_string(FileAccess.get_file_as_string("res://veri/dar.json"))
	return _d
static func rota(d: Dunya, a: Vector2, b: Vector2) -> Dictionary:
	var A := AStar2D.new()
	var no := {}
	var ad := {}
	var tek: Array[Vector2i] = []
	var kap := {} # bina kestiği için geçilmeyen parçalar
	for q: Array in _dar().kapali:
		var k1 := Vector2i((d.c.xz(q[0], q[1]) * 2.0).round()); var k2 := Vector2i((d.c.xz(q[2], q[3]) * 2.0).round()); kap[[k1, k2]] = true; kap[[k2, k1]] = true
	for y: Dictionary in _yollar(d):
		var son := -1; var sk := Vector2i.ZERO
		for q: Vector2 in y.p:
			var k := Vector2i((q * 2.0).round())
			if not no.has(k): no[k] = no.size(); A.add_point(no[k], q, 1.0)
			if son >= 0 and son != no[k] and not kap.has([sk, k]):
				A.connect_points(son, no[k], not y.tek)
				if y.tek: tek.append(Vector2i(son, no[k]))
				ad[Vector2i(son, no[k])] = y.ad; ad[Vector2i(no[k], son)] = y.ad
			son = no[k]; sk = k
	if no.is_empty(): return {}
	for q: Array in _dar().dar: # binaların yola taştığı dar geçitler son çare (tools/dar_yol.py)
		var k := Vector2i((d.c.xz(q[0], q[1]) * 2.0).round())
		if no.has(k): A.set_point_weight_scale(no[k], 30.0)
	var kume := {}; var buyuk := [] # ana yol ağından kopuk parçalar elenir: hedef en yakın ulaşılır yola bağlanır
	var kom := {}
	for z: Vector2i in ad: kom.get_or_add(z.x, []).append(z.y)
	for n: int in no.values():
		if kume.has(n): continue
		kume[n] = true; var l := [n]; var s := 0
		while s < l.size():
			for w: int in kom.get(l[s], []):
				if not kume.has(w): kume[w] = true; l.append(w)
			s += 1
		if l.size() > buyuk.size(): buyuk = l
	var ana := {}
	for n: int in buyuk: ana[n] = true
	for n: int in no.values():
		if not ana.has(n): A.remove_point(n)
	tek = tek.filter(func(t: Vector2i) -> bool: return ana.has(t.x))
	if A.get_closest_point(a) == A.get_closest_point(b): # hedef zaten yanı başında
		var g1 := d.c.ll(a); var g2 := d.c.ll(A.get_point_position(A.get_closest_point(b))); var u := a.distance_to(A.get_point_position(A.get_closest_point(b)))
		return {"metre": roundi(u), "yol": [[g1.x, g1.y], [g2.x, g2.y]], "donus": []}
	var i := A.get_id_path(A.get_closest_point(a), A.get_closest_point(b))
	if i.size() < 2: # paket sınırında tek yönlü sokak çıkmaza düşebilir, o zaman yönü yok say
		for t: Vector2i in tek: A.connect_points(t.x, t.y, true)
		i = A.get_id_path(A.get_closest_point(a), A.get_closest_point(b))
	if i.size() < 2: return {}
	var yol := []
	var donus := []
	var dug := {}; var ara := {}
	var an := func(t: String) -> Vector2i: var z := t.split(","); return Vector2i((d.c.xz(z[0].to_float(), z[1].to_float()) * 2.0).round())
	for t: String in _dar().get("dugum", {}): dug[an.call(t)] = _dar().dugum[t]
	for t: String in _dar().get("ara", {}): var z := t.split(";"); ara[[an.call(z[0]), an.call(z[1])]] = _dar().ara[t]
	var m := 0.0
	for n in i.size():
		var q := A.get_point_position(i[n])
		if n: m += q.distance_to(A.get_point_position(i[n - 1]))
		var g := d.c.ll(q); var ga := Vector2i((q * 2.0).round())
		if n: # dar yerde çizgi binaya değmesin, boş tarafa kaysın
			var ge := Vector2i((A.get_point_position(i[n - 1]) * 2.0).round())
			if ara.has([ge, ga]): yol.append_array(ara[[ge, ga]])
			elif ara.has([ga, ge]): var tr: Array = ara[[ga, ge]].duplicate(); tr.reverse(); yol.append_array(tr)
		yol.append(dug.get(ga, [g.x, g.y]))
		if n == 0 or n == i.size() - 1: continue
		var z := (q - A.get_point_position(i[n - 1])).angle_to(A.get_point_position(i[n + 1]) - q)
		var yeni: String = ad[Vector2i(i[n], i[n + 1])]
		if absf(z) > 0.6 and (yeni != ad[Vector2i(i[n - 1], i[n])] or absf(z) > 0.9) and (donus.is_empty() or m - donus[-1].m > 12.0): donus.append({"m": roundi(m), "yon": "sag" if z > 0.0 else "sol", "ad": yeni})
	return {"metre": roundi(m), "yol": yol, "donus": donus}
