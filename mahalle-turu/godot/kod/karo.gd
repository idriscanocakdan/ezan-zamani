class_name Karo
# 600 m'lik karo: harita öğelerini okur, yüzeyleri ve eşyaları üretir. Ayrı iş parçacığında çalışır.
const G := 15.0 # arazi ızgarası
const EN := {"motorway": 12.0, "trunk": 11.0, "primary": 10.5, "secondary": 9.5, "tertiary": 8.5, "unclassified": 7.0, "residential": 7.0, "living_street": 6.0, "service": 4.5, "motorway_link": 6.0, "trunk_link": 6.0, "primary_link": 6.0, "secondary_link": 6.0, "tertiary_link": 6.0, "road": 7.0, "busway": 7.0, "pedestrian": 5.0, "footway": 2.0, "path": 1.6, "cycleway": 2.0, "steps": 2.0, "track": 3.0}
const YAYA := ["pedestrian", "footway", "path", "cycleway", "steps", "track"]
const ANA := ["primary", "secondary", "tertiary"]
const DUKKAN := {"supermarket": "Market", "convenience": "Bakkal", "bakery": "Fırın", "butcher": "Kasap", "greengrocer": "Manav", "clothes": "Giyim", "shoes": "Ayakkabı", "hairdresser": "Kuaför", "jewelry": "Kuyumcu", "optician": "Gözlükçü", "florist": "Çiçekçi", "books": "Kitapçı", "hardware": "Hırdavat", "furniture": "Mobilya", "electronics": "Elektronik", "car_repair": "Oto Tamir", "confectionery": "Tatlıcı", "toys": "Oyuncakçı", "mall": "Çarşı", "pharmacy": "Eczane", "bank": "Banka", "cafe": "Kahve", "restaurant": "Lokanta", "fast_food": "Büfe"}
const KURUM := {"hospital": "Hastane", "clinic": "Sağlık Merkezi", "police": "Polis", "fire_station": "İtfaiye", "school": "Okul", "kindergarten": "Anaokulu", "university": "Üniversite", "college": "Yüksekokul", "townhall": "Belediye", "library": "Kütüphane", "post_office": "Postane"}
const SIVA := ["#efe3c8", "#e9d3ad", "#f1ece0", "#dfc49c", "#e6b98f", "#d9d3c6", "#cfd6d4", "#e8dcc9", "#d8a788", "#f3e6bf", "#c9cfc2", "#e4cfc2"]
const KIREMIT := ["#ffb295", "#f2a083", "#ffbf9f", "#e0947a"]

var i: int
var j: int
var c: Cografya
var y0 := PackedFloat32Array() # 2 hücre payla arazi düğümleri
const P := 2
const NN := 45
var yollar := []
var yollar_i := Izgara.new()
var duvarlar := Izgara.new()
var binalar := Izgara.new()
var direk := Izgara.new()
var istasyon := []
var agir := [] # [düğüm üretici verileri]
var parca := [] # [mesh, menzil, gölge]
var coklu := [] # [mesh, [Transform3D], [Color] , menzil, gölge]
var no := 0
var R := RandomNumberGenerator.new()

func _init(pi: int, pj: int, pc: Cografya) -> void:
	i = pi; j = pj; c = pc; no = (pi + 5000) * 10000 * 100000 + (pj + 5000) * 100000

func merkez() -> Vector2: return Vector2(i, j) * Cografya.KARO
func _sira() -> int: no += 1; return no

# ---------- arazi
func arazi_kur(pix: Callable) -> void:
	y0.resize(NN * NN)
	var k0 := i * 40 - 20 - P
	var l0 := j * 40 - 20 - P
	for a in NN:
		for b in NN: y0[a * NN + b] = pix.call((k0 + a) * G, (l0 + b) * G)

func y(p: Vector2) -> float:
	var x := clampf(p.x / G - (i * 40 - 20 - P), 0.0, NN - 1.001)
	var z := clampf(p.y / G - (j * 40 - 20 - P), 0.0, NN - 1.001)
	var a := int(x)
	var b := int(z)
	x -= a; z -= b
	var h00 := y0[a * NN + b]
	var h11 := y0[(a + 1) * NN + b + 1]
	if x > z:
		var h10 := y0[(a + 1) * NN + b]
		return h00 + (h10 - h00) * x + (h11 - h10) * z
	var h01 := y0[a * NN + b + 1]
	return h00 + (h11 - h01) * x + (h01 - h00) * z

func egim(p: Vector2) -> Vector2:
	return Vector2(y(p + Vector2(4, 0)) - y(p - Vector2(4, 0)), y(p + Vector2(0, 4)) - y(p - Vector2(0, 4))) / 8.0
func nor(p: Vector2) -> Vector3:
	var e := egim(p)
	return Vector3(-e.x, 1.0, -e.y).normalized()
func ust(p: Vector2, k := 0.0) -> Vector3: return Vector3(p.x, y(p) + k, p.y)

# ---------- okuma
var _bina := []
var _yesil := []
var _su := []
var _meydan := []
var _agac := []
var _poi := []
var _kurum := []
var _esya := []
var _gecit := {}

func _nok(g: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for n: Variant in g:
		if n == null: continue
		var p := c.xz(n.lat, n.lon)
		if o.is_empty() or o[-1].distance_to(p) > 0.05: o.append(p)
	return o

static func _halka(p: PackedVector2Array) -> PackedVector2Array:
	if p.size() > 3 and p[0].distance_to(p[-1]) < 0.06: p.remove_at(p.size() - 1)
	if Geometry2D.is_polygon_clockwise(p): p.reverse()
	return p

func _sayi(v: Variant) -> float: return str(v).to_float() if v != null else 0.0

func oku(el: Array) -> void:
	for e: Dictionary in el:
		var t: Dictionary = e.get("tags", {})
		if e.type == "node":
			var p := c.xz(e.lat, e.lon)
			if t.get("highway") == "crossing": _gecit[str(e.id)] = p
			elif t.get("natural") == "tree": _agac.append([p, _sayi(t.get("height")), t.has("anit")])
			elif t.get("amenity") == "fuel": istasyon.append(p)
			elif KURUM.has(t.get("amenity", "")): _kurum.append([p, KURUM[t.amenity]])
			elif DUKKAN.has(t.get("shop", "")): _poi.append([p, DUKKAN[t.shop]])
			elif t.get("amenity") == "bench": _esya.append([p, "bank"])
		elif e.type == "relation":
			if t.has("building"):
				for m: Dictionary in e.members:
					if m.role == "outer": _bina_ekle(e, t, _halka(_nok(m.geometry)))
		else:
			var g := _nok(e.geometry)
			if g.size() < 2: continue
			if t.has("building"): _bina_ekle(e, t, _halka(g))
			elif t.has("highway"):
				if t.get("tunnel") == "yes" or not EN.has(t.highway): continue
				var w := _sayi(t.get("width"))
				if w < 2.5 or w > 40.0: w = EN[t.highway]
				if t.get("oneway") == "yes" and w == 7.0: w = 6.0
				var tek: bool = t.get("oneway") in ["yes", "-1"]
				if t.get("oneway") == "-1": g.reverse()
				yollar.append({"p": g, "en": w, "tur": t.highway, "yaya": t.highway in YAYA, "ad": t.get("name", ""), "tek": tek, "no": int(e.id) % 1000000007, "dugum": e.get("nodes", [])})
			elif t.get("place") == "square": _meydan.append(_halka(g))
			elif t.get("natural") == "water": _su.append(_halka(g))
			elif t.get("natural") == "tree_row":
				for q: Array in _yuru(g, 8.0, 1.0): _agac.append([q[0], 0.0, false])
			elif t.get("leisure") or t.get("landuse") in ["grass", "meadow", "forest", "cemetery", "orchard", "farmland", "recreation_ground"] or t.get("natural") in ["wood", "scrub"]:
				if g.size() > 3: _yesil.append(_halka(g))

func _bina_ekle(e: Dictionary, t: Dictionary, r: PackedVector2Array) -> void:
	if r.size() < 3 or t.get("location") == "underground": return
	var alan := 0.0
	var m := Vector2.ZERO
	for k in r.size():
		alan += r[k].cross(r[(k + 1) % r.size()]) * 0.5; m += r[k] / r.size()
	if absf(alan) < 9.0: return
	# sınırdaki bina yalnızca merkezinin düştüğü karoda çizilir
	if absf(m.x - i * Cografya.KARO) > 300.0 or absf(m.y - j * Cografya.KARO) > 300.0: return
	_bina.append({"no": int(e.id) % 1000000007, "r": r, "m": m, "alan": absf(alan), "h": _sayi(t.get("height")), "k": _sayi(t.get("building:levels")), "tur": t.building, "renk": t.get("building:colour", "")})

static func _yuru(p: PackedVector2Array, adim: float, bas := 0.0) -> Array: # [nokta, yön]
	var o := []
	var s := bas
	for k in p.size() - 1:
		var d := p[k + 1] - p[k]
		var l := d.length()
		if l < 0.001: continue
		while s <= l: o.append([p[k] + d * (s / l), d / l]); s += adim
		s -= l
	return o

# ---------- yüzeyler
func _serit(Y: Yigin, p: PackedVector2Array, en: float, kay := 0.0, kal := 0.02) -> void:
	var q := PackedVector2Array([p[0]])
	for k in p.size() - 1:
		var l := p[k].distance_to(p[k + 1])
		var n := maxi(1, ceili(l / 6.0))
		for a in range(1, n + 1): q.append(p[k].lerp(p[k + 1], float(a) / n))
	var m := 1 if en < 1.0 else maxi(2, ceili(en / 4.0))
	var eski := []
	for k in q.size():
		var d0 := (q[k] - q[maxi(0, k - 1)]).normalized()
		var d1 := (q[mini(q.size() - 1, k + 1)] - q[k]).normalized()
		var d := (d0 + d1).normalized()
		if d == Vector2.ZERO: d = d1 if d1 != Vector2.ZERO else d0
		var s := Vector2(-d.y, d.x) / maxf(0.55, absf(d.dot(d1 if d1 != Vector2.ZERO else d0)))
		var sira := []
		for a in m + 1: sira.append(q[k] + s * (kay + en * (float(a) / m - 0.5)))
		if k:
			var nr := nor(q[k])
			for a in m: Y.dort(ust(eski[a], kal), ust(eski[a + 1], kal), ust(sira[a + 1], kal), ust(sira[a], kal), nr)
		eski = sira

func _disk(Y: Yigin, p: Vector2, r: float) -> void:
	var nr := nor(p)
	for k in 12: Y.ucgen(ust(p, 0.02), ust(p + Vector2.from_angle(TAU * k / 12) * r, 0.02), ust(p + Vector2.from_angle(TAU * (k + 1) / 12) * r, 0.02), nr)

func _alan(Y: Yigin, r: PackedVector2Array) -> void: # çokgeni arazi üçgenlerine keserek döşer
	var k := Rect2(r[0], Vector2.ZERO)
	for p in r: k = k.expand(p)
	k = k.intersection(Rect2(merkez() - Vector2(300, 300), Vector2(600, 600)))
	if not k.has_area(): return
	for a in range(floori(k.position.x / G), ceili(k.end.x / G)):
		for b in range(floori(k.position.y / G), ceili(k.end.y / G)):
			var o := Vector2(a, b) * G
			for u: PackedVector2Array in [PackedVector2Array([o, o + Vector2(G, 0), o + Vector2(G, G)]), PackedVector2Array([o, o + Vector2(G, G), o + Vector2(0, G)])]:
				for s in Geometry2D.intersect_polygons(r, u):
					var nr := nor((u[0] + u[1] + u[2]) / 3.0)
					for x in range(1, s.size() - 1): Y.ucgen(ust(s[0], 0.01), ust(s[x], 0.01), ust(s[x + 1], 0.01), nr)

func _zemin() -> void:
	var Y := Yigin.new()
	for a in 40:
		for b in 40:
			var o := Vector2((i * 40 - 20 + a) * G, (j * 40 - 20 + b) * G)
			var k := [o, o + Vector2(G, 0), o + Vector2(G, G), o + Vector2(0, G)]
			for u: Array in [[0, 1, 2], [0, 2, 3]]:
				Y.ucgen(ust(k[u[0]]), ust(k[u[1]]), ust(k[u[2]]), Vector3.UP)
	for a in Y.v.size(): Y.n[a] = nor(Vector2(Y.v[a].x, Y.v[a].z))
	_koy(Y, Malzeme.m.zemin, false)
	var ye := Yigin.new()
	for r: PackedVector2Array in _yesil: _alan(ye, r)
	_koy(ye, Malzeme.m.cim, false)
	var su := Yigin.new()
	for r: PackedVector2Array in _su: _alan(su, r)
	for a in su.v.size(): su.v[a].y += 0.06
	_koy(su, Malzeme.m.su, false)
	var me := Yigin.new()
	for r: PackedVector2Array in _meydan: _alan(me, r)
	var ka := Yigin.new()
	var asf := Yigin.new()
	var ci := Yigin.new()
	var say := {}
	for yo: Dictionary in yollar:
		for d: Variant in yo.dugum: say[str(d)] = say.get(str(d), 0) + 1
	for yo: Dictionary in yollar:
		var p: PackedVector2Array = yo.p
		if yo.yaya:
			_serit(me if yo.tur == "pedestrian" else ka, p, yo.en)
			continue
		if yo.tur != "service": _serit(ka, p, yo.en + 4.4)
		_serit(asf, p, yo.en)
		_disk(asf, p[0], yo.en / 2.0); _disk(asf, p[-1], yo.en / 2.0)
		for k in range(1, p.size() - 1):
			if (p[k] - p[k - 1]).normalized().dot((p[k + 1] - p[k]).normalized()) < 0.9: _disk(asf, p[k], yo.en / 2.0)
		if yo.en >= 7.0 and yo.tur in ["primary", "secondary", "tertiary", "trunk", "residential"]:
			var uz := 0.0
			for k in p.size() - 1: uz += p[k].distance_to(p[k + 1])
			for q: Array in _yuru(p, 9.0, 7.0):
				uz -= 9.0
				if uz < 3.0: break
				if yo.tur == "residential" and yo.en < 7.5: continue
				_serit(ci, PackedVector2Array([q[0], q[0] + q[1] * 3.0]), 0.13)
			if yo.tur in ["primary", "secondary", "trunk"]:
				for s: float in [-1.0, 1.0]: _serit(ci, p, 0.13, s * (yo.en / 2.0 - 0.35))
	# yaya geçitleri
	for yo: Dictionary in yollar:
		if yo.yaya: continue
		for k in mini(yo.dugum.size(), yo.p.size()):
			if _gecit.has(str(yo.dugum[k])):
				var d: Vector2 = (yo.p[mini(k + 1, yo.p.size() - 1)] - yo.p[maxi(k - 1, 0)]).normalized()
				var s := Vector2(-d.y, d.x)
				var x: float = -yo.en / 2.0 + 0.5
				while x < yo.en / 2.0 - 0.3: _serit(ci, PackedVector2Array([yo.p[k] + s * x - d * 1.5, yo.p[k] + s * x + d * 1.5]), 0.48); x += 0.96
	_koy(me, Malzeme.m.meydan, false); _koy(ka, Malzeme.m.kaldirim, false); _koy(asf, Malzeme.m.asfalt, false); _koy(ci, Malzeme.m.cizgi, false, 240.0)

# ---------- binalar
func _yola_uzak(p: Vector2, r: float) -> Dictionary: # en yakın araç yolu
	var b := {"d": INF}
	for s: Dictionary in yollar_i.yakin(p, r):
		if s.yol.yaya: continue
		var q := Geometry2D.get_closest_point_to_segment(p, s.a, s.b)
		var d = p.distance_to(q) - s.yol.en / 2.0
		if d < b.d: b = {"d": d, "q": q, "yol": s.yol, "s": s}
	return b

func _binalar() -> void:
	var ce := Yigin.new(); ce.iki = true
	var ca := Yigin.new()
	var es := Yigin.new()
	var ta := Yigin.new()
	var ba := Yigin.new() # balkon ve tente: uzakta çizilmez
	var tab := [] # tabela asılabilecek dükkân cepheleri
	for b: Dictionary in _bina:
		R.seed = b.no
		var r: PackedVector2Array = b.r
		var cami: bool = b.tur == "mosque"
		var k: float = b.k if b.k > 0.0 else (b.h / 3.1 if b.h > 3.0 else 0.0)
		if k <= 0.0: k = 1.0 if b.alan < 45.0 else (2.0 + R.randi() % 2 if b.alan < 110.0 else 3.0 + R.randi() % 4)
		k = clampf(roundf(k), 1.0, 30.0)
		var boy := 3.5 + (k - 1.0) * 3.0 + 0.45
		if cami: boy = maxf(7.0, sqrt(b.alan) * 0.42)
		var tab0 := INF
		var tab1 := -INF
		for p in r: tab0 = minf(tab0, y(p)); tab1 = maxf(tab1, y(p))
		var taban := lerpf(tab0, tab1, 0.35)
		var renk := Color(b.renk) if b.renk != "" else Color(SIVA[R.randi() % SIVA.size()])
		if cami: renk = Color("#d9d2c2")
		var yakin_dukkan := false
		for p: Array in _poi:
			if (p[0] as Vector2).distance_to(b.m) < sqrt(b.alan) * 0.75 + 4.0: yakin_dukkan = true
		for a in r.size():
			var p := r[a]
			var q := r[(a + 1) % r.size()]
			var l := p.distance_to(q)
			if l < 0.05: continue
			var d := (q - p) / l
			var n2 := Vector2(d.y, -d.x) # dışa bakan (saat yönü tersi halka)
			duvarlar.ekle({"no": _sira(), "a": p, "b": q}, p, q)
			var orta := (p + q) / 2.0 + n2 * 1.5
			var yola := _yola_uzak(orta, 16.0) if l > 3.5 else {"d": INF}
			var bakar: bool = yola.d < 11.0 and (yola.q - orta).dot(n2) > 0.0
			var duk: bool = not cami and bakar and l > 4.0 and k > 1.0 and (yakin_dukkan or yola.yol.tur in ANA and R.randf() < 0.75)
			var nr := Vector3(n2.x, 0, n2.y)
			var cc := Color(renk, 0.0 if duk else 1.0)
			var A := Vector3(p.x, taban, p.y)
			var B := Vector3(q.x, taban, q.y)
			var H := Vector3(0, boy, 0)
			var D := Vector3(0, minf(-0.6, tab0 - taban - 0.6), 0)
			ce.dort(A + D, B + D, B + H, A + H, nr, cc, Vector2(0, D.y), Vector2(l, D.y), Vector2(l, boy), Vector2(0, boy), Vector2(l, boy) if not cami else Vector2(1.0, boy))
			var D3 := Vector3(d.x, 0, d.y)
			var n := maxi(1, floori(l / 2.9))
			var gen := l / n
			if duk:
				tab.append([orta, A, D3, nr, l, b.no])
				var kol := Color(["#9c2b2b", "#2c5f3f", "#2a4a80", "#b98a2e", "#6b6b6b"][R.randi() % 5])
				for g in n:
					if R.randf() < 0.35: continue
					var o := A + D3 * (gen * (g + 0.5)) + Vector3(0, 2.72, 0)
					var x := D3 * (gen * 0.47)
					var uc := nr * 1.15 + Vector3(0, -0.42, 0)
					ba.dort(o - x, o + x, o + x + uc, o - x + uc, (nr * 0.35 + Vector3.UP).normalized(), kol)
					ba.dort(o - x, o + x, o + x + uc, o - x + uc, -(nr * 0.35 + Vector3.UP).normalized(), kol.darkened(0.35))
					ba.dort(o - x + uc, o + x + uc, o + x + uc - Vector3(0, 0.2, 0), o - x + uc - Vector3(0, 0.2, 0), nr, kol.lightened(0.15))
			if k > 2.0 and l > 5.5 and bakar and not cami and R.randf() < 0.8: # balkonlar
				var ofs := R.randi() % 2
				var kor := Color(["#4b4f52", "#e6e3dc", "#7a5c43"][R.randi() % 3])
				for f in range(1, int(k)):
					for g in n:
						if g % 2 != ofs and n > 1: continue
						var o := A + D3 * (gen * (g + 0.5)) + Vector3(0, 3.5 + (f - 1) * 3.0, 0)
						var w := minf(gen * 0.95, 2.9)
						ba.kutu(o + nr * 0.55 + Vector3(0, 0.0, 0), D3, nr, Vector3(w, 0.16, 1.1), renk.darkened(0.12), true)
						ba.kutu(o + nr * 1.07 + Vector3(0, 0.98, 0), D3, nr, Vector3(w, 0.05, 0.05), kor)
						ba.kutu(o + nr * 1.08 + Vector3(0, 0.5, 0), D3, nr, Vector3(w, 0.62, 0.03), kor.lightened(0.12))
						for s: float in [-0.5, 0.5]: ba.kutu(o + nr * 0.55 + D3 * (w * s) + Vector3(0, 0.55, 0), D3, nr, Vector3(0.04, 0.9, 1.05), kor)
		binalar.ekle({"no": _sira(), "r": r}, _ek(r, false), _ek(r, true))
		_cati(ca, es, r, taban + boy, b, cami)
	# dükkân tabelaları: her işletme en yakın boş cepheye
	var dolu := {}
	for p: Array in _poi:
		var en := 15.0
		var se := -1
		for t in tab.size():
			if dolu.has(t): continue
			var u: float = (tab[t][0] as Vector2).distance_to(p[0])
			if u < en: en = u; se = t
		if se >= 0: dolu[se] = true; _tabela(ta, tab[se], p[1], 3.06, minf(tab[se][4] - 0.5, 4.2))
	for p: Array in _kurum:
		var en := 60.0
		var se := []
		for s: Dictionary in duvarlar.yakin(p[0], 60.0):
			var l: float = s.a.distance_to(s.b)
			var m: Vector2 = (s.a + s.b) / 2.0
			var u: float = m.distance_to(p[0])
			if l > 6.0 and u < en:
				var d: Vector2 = (s.b - s.a) / l
				var yk := _yola_uzak(m, 40.0)
				var ek: float = 0.0 if yk.d < 40.0 and (yk.q - m).dot(Vector2(d.y, -d.x)) > 0.0 else 30.0
				if u + ek < en: en = u + ek; se = [m, Vector3(s.a.x, y(m), s.a.y), Vector3(d.x, 0, d.y), Vector3(d.y, 0, -d.x), l]
		if not se.is_empty(): _tabela(ta, se, p[1], 3.6, 5.4)
	_koy(ce, Malzeme.m.cephe, true, 0.0, true); _koy(ca, Malzeme.m.kiremit, true, 0.0, true); _koy(es, Malzeme.m.esya, true); _koy(ba, Malzeme.m.esya, true, 190.0); _koy(ta, Malzeme.m.tabela, false, 260.0)

func _ek(r: PackedVector2Array, b: bool) -> Vector2:
	var o := r[0]
	for p in r: o = o.max(p) if b else o.min(p)
	return o

func _tabela(Y: Yigin, t: Array, ad: String, yuk: float, en: float) -> void:
	var n: int = Malzeme.m.tabela_ad.find(ad)
	if n < 0: return
	var u0 := Vector2((n % 2) * 0.5, (n / 2) * 102.0 / 2048.0)
	var u1 := u0 + Vector2(0.5, 102.0 / 2048.0)
	var o: Vector3 = t[1] + t[2] * (t[4] * 0.5) + t[3] * 0.14 + Vector3(0, yuk, 0)
	var x: Vector3 = t[2] * (en * 0.5)
	var h := Vector3(0, en * 0.1, 0)
	# dışarıdan bakınca yazı soldan sağa: duvar yönü dışa göre sağa akar
	Y.dort(o - x - h, o + x - h, o + x + h, o - x + h, t[3], Color.WHITE, Vector2(u1.x, u1.y), Vector2(u0.x, u1.y), Vector2(u0.x, u0.y), Vector2(u1.x, u0.y))

func _cati(Y: Yigin, es: Yigin, r: PackedVector2Array, h: float, b: Dictionary, cami: bool) -> void:
	var col := Color(KIREMIT[R.randi() % 4])
	var gri := Color("#b7b2a8")
	if cami:
		for k in Geometry2D.triangulate_polygon(r).size() / 3: pass
		_duz(es, r, h, gri)
		var cap := sqrt(b.alan) * 0.36
		for a in 6:
			for s in 20:
				var P2 := []
				for q: Array in [[a, s], [a, s + 1], [a + 1, s + 1], [a + 1, s]]:
					var f: float = PI / 2 * q[0] / 6.0
					var t: float = TAU * q[1] / 20.0
					P2.append(Vector3(cos(f) * cos(t), sin(f) * 0.85, cos(f) * sin(t)))
				var o := Vector3(b.m.x, h, b.m.y)
				var nr: Vector3 = (P2[0] + P2[1] + P2[2] + P2[3]).normalized()
				es.dort(o + P2[0] * cap, o + P2[1] * cap, o + P2[2] * cap, o + P2[3] * cap, nr, Color("#7d8a8f"))
		if b.alan > 90.0: _minare(es, r[0], h)
		return
	var n := r.size()
	# her köşeyi açıortayı boyunca içeri çek
	var d := minf(3.2, sqrt(b.alan) * 0.3)
	var ic := PackedVector2Array()
	var dis := PackedVector2Array()
	for a in n:
		var p := r[(a + n - 1) % n]
		var q := r[a]
		var s := r[(a + 1) % n]
		var e0 := (q - p).normalized()
		var e1 := (s - q).normalized()
		var m := (Vector2(e0.y, -e0.x) + Vector2(e1.y, -e1.x))
		m = m / maxf(0.5, m.length_squared() * 0.5)
		ic.append(q - m * d); dis.append(q + m * 0.45)
	var ok = n <= 12 and R.randf() < 0.82 and b.alan < 900.0
	if ok:
		for a in n:
			if (ic[(a + 1) % n] - ic[a]).dot(r[(a + 1) % n] - r[a]) <= 0.0: ok = false
	if not ok:
		_duz(es, r, h, gri)
		for a in n: # parapet
			var p := r[a]; var q := r[(a + 1) % n]
			var l := p.distance_to(q)
			if l > 0.3: es.kutu(Vector3((p.x + q.x) / 2, h + 0.3, (p.y + q.y) / 2), Vector3(q.x - p.x, 0, q.y - p.y) / l, Vector3(q.y - p.y, 0, p.x - q.x) / l, Vector3(l + 0.2, 0.7, 0.2), gri.lightened(0.15))
		if b.alan > 60.0: _depo(es, b.m, h)
		return
	var yk := d * 0.48
	for a in n:
		var s := (a + 1) % n
		var e := (r[s] - r[a]).normalized()
		var n3 := Vector3(e.y * 0.43, 0.9, -e.x * 0.43)
		var A := Vector3(dis[a].x, h - 0.16, dis[a].y)
		var B := Vector3(dis[s].x, h - 0.16, dis[s].y)
		var C := Vector3(ic[s].x, h + yk, ic[s].y)
		var D := Vector3(ic[a].x, h + yk, ic[a].y)
		var f := func(v: Vector3) -> Vector2: var w := Vector2(v.x, v.z) - dis[a]; return Vector2(w.dot(e), -w.dot(Vector2(-e.y, e.x)) * 1.1)
		Y.dort(A, B, C, D, n3, col, f.call(A), f.call(B), f.call(C), f.call(D))
		var ps := Vector3(r[a].x, h - 0.02, r[a].y)
		var pt := Vector3(r[s].x, h - 0.02, r[s].y)
		es.dort(A, B, pt, ps, Vector3.DOWN, Color("#d8d2c4"))
	# tepe: köşe sayısı dörtse mahyaya kapanır
	if n == 4:
		var l0 := ic[0].distance_to(ic[1]); var l1 := ic[1].distance_to(ic[2])
		var k0 := 0 if l0 < l1 else 1
		var w := minf(l0, l1) / 2.0
		var m0 := (ic[k0] + ic[k0 + 1]) / 2.0
		var m1 := (ic[(k0 + 2) % 4] + ic[(k0 + 3) % 4]) / 2.0
		var dd := (m1 - m0).normalized() * w
		if m0.distance_to(m1) < w * 2.0: dd = (m1 - m0) * 0.5
		var M0 := Vector3(m0.x + dd.x, h + yk + w * 0.48, m0.y + dd.y)
		var M1 := Vector3(m1.x - dd.x, h + yk + w * 0.48, m1.y - dd.y)
		var I := []
		for p in ic: I.append(Vector3(p.x, h + yk, p.y))
		for q: Array in [[I[k0], I[k0 + 1], M0, M0], [I[k0 + 1], I[(k0 + 2) % 4], M1, M0], [I[(k0 + 2) % 4], I[(k0 + 3) % 4], M1, M1], [I[(k0 + 3) % 4], I[k0], M0, M1]]:
			var ed: Vector3 = (q[1] - q[0]).normalized()
			var nn := Vector3(ed.z * 0.43, 0.9, -ed.x * 0.43)
			var g := func(v: Vector3) -> Vector2: return Vector2((v - q[0]).dot(ed), (v - q[0]).dot(Vector3(ed.z, 0, -ed.x)) * 1.1)
			Y.ucgen(q[0], q[1], q[2], nn, col, g.call(q[0]), g.call(q[1]), g.call(q[2]))
			if q[2] != q[3]: Y.ucgen(q[0], q[2], q[3], nn, col, g.call(q[0]), g.call(q[2]), g.call(q[3]))
	else: _duz(es, ic, h + yk, Color("#b0695a"))
	if R.randf() < 0.55: es.kutu(Vector3(ic[0].x, h + yk + 0.5, ic[0].y), Vector3.RIGHT, Vector3.BACK, Vector3(0.6, 1.3, 0.6), Color("#a89f92"))

func _duz(Y: Yigin, r: PackedVector2Array, h: float, col: Color) -> void:
	var t := Geometry2D.triangulate_polygon(r)
	for k in range(0, t.size(), 3): Y.ucgen(Vector3(r[t[k]].x, h, r[t[k]].y), Vector3(r[t[k + 1]].x, h, r[t[k + 1]].y), Vector3(r[t[k + 2]].x, h, r[t[k + 2]].y), Vector3.UP, col)

func _depo(Y: Yigin, m: Vector2, h: float) -> void: # çatıda güneş enerjisi
	var o := Vector3(m.x, h, m.y)
	Y.kutu(o + Vector3(0, 1.3, -0.5), Vector3.RIGHT, Vector3.BACK, Vector3(1.5, 0.5, 0.5), Color("#e8eaea"), true)
	Y.dort(o + Vector3(-0.9, 0.2, 1.0), o + Vector3(0.9, 0.2, 1.0), o + Vector3(0.9, 1.1, -0.3), o + Vector3(-0.9, 1.1, -0.3), Vector3(0, 0.8, 0.6), Color("#17233a"))

func _minare(Y: Yigin, p: Vector2, h: float) -> void:
	var o := Vector3(p.x, y(p), p.y)
	var b := h - o.y + 14.0
	var t := Color("#dcd5c6")
	Malzeme._silindir(Y, o, o + Vector3(0, b, 0), 1.05, 0.85, t, 14)
	Malzeme._silindir(Y, o + Vector3(0, b * 0.78, 0), o + Vector3(0, b * 0.78 + 0.9, 0), 1.55, 1.55, t, 14)
	Malzeme._silindir(Y, o + Vector3(0, b, 0), o + Vector3(0, b + 5.0, 0), 1.0, 0.02, Color("#6f7d83"), 14)

# ---------- eşyalar
func _icinde(p: Vector2) -> bool:
	for b: Dictionary in binalar.yakin(p, 0.1):
		if Geometry2D.is_point_in_polygon(p, b.r): return true
	return false
func _bos(p: Vector2, r: float, yol := 0.4) -> bool:
	if absf(p.x - i * 600.0) > 300.0 or absf(p.y - j * 600.0) > 300.0: return false
	if _yola_uzak(p, r + 14.0).d < yol or _icinde(p): return false
	for d: Dictionary in direk.yakin(p, r + 1.0):
		if p.distance_to(d.p) < r + d.r: return false
	return true
func _dik(p: Vector2, r: float) -> void: direk.ekle({"no": _sira(), "p": p, "r": r}, p, p)

func _esyalar() -> void:
	var K := {"agac": [[], []], "agac2": [[], []], "cinar": [[], []], "lamba": [[], []], "isik": [[], []], "bank": [[], []], "oto": [[], []]}
	var koy := func(ad: String, p: Vector2, a: float, s: float, col := Color.WHITE, egik := false) -> void:
		var bz := Basis(Vector3.UP, a)
		if egik:
			var n := nor(p)
			var f := Vector3(sin(a), 0, cos(a)); f = (f - n * f.dot(n)).normalized()
			bz = Basis(n.cross(f), n, f)
		K[ad][0].append(Transform3D(bz.scaled_local(Vector3.ONE * s), ust(p))); K[ad][1].append(col)
	_agac.sort_custom(func(a: Array, b: Array) -> bool: return [int(a[2]), a[1]] > [int(b[2]), b[1]])
	R.seed = 77 + i * 1000 + j
	for a: Array in _agac:
		var p: Vector2 = a[0]
		var buyuk: bool = a[2] or a[1] >= 17.0
		if not _bos(p, 2.2 if buyuk else 1.2, 0.5): continue
		if buyuk: koy.call("cinar", p, R.randf() * TAU, clampf((a[1] if a[1] > 0.0 else 18.0) / 17.0, 0.9, 1.6)); _dik(p, 0.95)
		else: koy.call("agac" if R.randf() < 0.6 else "agac2", p, R.randf() * TAU, clampf((a[1] if a[1] > 0.0 else 6.5) / 7.0, 0.6, 2.2), Color.WHITE * R.randf_range(0.85, 1.1)); _dik(p, 0.22)
	for m: PackedVector2Array in _meydan:
		var o := Vector2.ZERO
		for p in m: o += p / m.size()
		var t := m.duplicate(); t.append(m[0])
		for q: Array in _yuru(t, 12.0, 6.0):
			var s := Vector2(-q[1].y, q[1].x)
			if not Geometry2D.is_point_in_polygon(q[0] + s * 2.2, m): s = -s
			if Geometry2D.is_point_in_polygon(q[0] + s * 2.2, m) and _bos(q[0] + s * 2.2, 1.0): koy.call("bank", q[0] + s * 2.2, atan2(s.x, s.y), 1.0); _dik(q[0] + s * 2.2, 0.6)
	for e: Array in _esya:
		if _bos(e[0], 0.8): koy.call("bank", e[0], R.randf() * TAU, 1.0); _dik(e[0], 0.6)
	for yo: Dictionary in yollar:
		if yo.yaya or yo.tur in ["service", "motorway"]: continue
		R.seed = yo.no
		var s := 1.0
		for q: Array in _yuru(yo.p, 27.0, 9.0):
			s = -s
			var n: Vector2 = Vector2(-q[1].y, q[1].x) * s
			var p: Vector2 = q[0] + n * (yo.en / 2.0 + 0.55)
			if _bos(p, 0.5, 0.3): koy.call("lamba", p, atan2(-n.x, -n.y), 1.0); koy.call("isik", p - n * 1.9, 0.0, 1.0, Color.WHITE, true); _dik(p, 0.12)
		if not yo.tur in ["residential", "living_street", "unclassified", "tertiary"] or yo.en < 6.0: continue
		var renk := ["#f2f2ef", "#c9ccce", "#8b9094", "#23262a", "#7d1a1e", "#24406e", "#e9e6da", "#4f5a4d", "#b9a67f"]
		for q: Array in _yuru(yo.p, 5.6, 9.0):
			if R.randf() > 0.34: continue
			var n: Vector2 = Vector2(-q[1].y, q[1].x)
			var p: Vector2 = q[0] + n * (yo.en / 2.0 - 0.75)
			var uygun := absf(p.x - i * 600.0) < 300.0 and absf(p.y - j * 600.0) < 300.0
			for w: Dictionary in yollar_i.yakin(p, 14.0): # kavşağa park etme
				if w.yol != yo and not w.yol.yaya and p.distance_to(Geometry2D.get_closest_point_to_segment(p, w.a, w.b)) < w.yol.en / 2.0 + 5.0: uygun = false
			for d: Dictionary in direk.yakin(p, 3.0):
				if d.p.distance_to(p) < 2.0 + d.r: uygun = false
			if not uygun: continue
			koy.call("oto", p, atan2(q[1].x, q[1].y), R.randf_range(0.96, 1.03), Color(renk[R.randi() % renk.size()]), true)
			for o: float in [-1.25, 0.0, 1.25]: _dik(p + q[1] * o, 0.85)
	for f: Array in [["agac", 0.0, true], ["agac2", 0.0, true], ["cinar", 0.0, true], ["lamba", 260.0, true], ["bank", 120.0, false], ["isik", 230.0, false]]: _bol(Malzeme.m[f[0]], K[f[0]], f[1], f[2])
	_bol(Malzeme.m.govde, K.oto, 220.0, true); _bol(Malzeme.m.parca, [K.oto[0], []], 220.0, false)
	var tk := []
	for t: Transform3D in K.oto[0]:
		for w: Vector3 in [Vector3(0.75, 0.31, 1.3), Vector3(-0.75, 0.31, 1.3), Vector3(0.75, 0.31, -1.28), Vector3(-0.75, 0.31, -1.28)]: tk.append(t * Transform3D(Basis(), w))
	_bol(Malzeme.m.teker, [tk, []], 110.0, false)

func _koy(Y: Yigin, mat: Material, golge: bool, menzil := 0.0, teget := false) -> void: # 200 m'lik hücreler
	var h := {}
	for a in range(0, Y.v.size(), 3):
		var q := Vector2i(floori(Y.v[a].x / 200.0), floori(Y.v[a].z / 200.0))
		var z: Yigin = h.get(q)
		if z == null: z = Yigin.new(); z.iki = Y.iki; h[q] = z
		for b in 3:
			z.v.append(Y.v[a + b]); z.n.append(Y.n[a + b]); z.c.append(Y.c[a + b]); z.u.append(Y.u[a + b])
			if Y.iki: z.u2.append(Y.u2[a + b])
	for z: Yigin in h.values():
		var me := ArrayMesh.new()
		if teget: z.tangentli(me, mat)
		else: z.ekle(me, mat)
		parca.append([me, menzil, golge])

func _bol(me: Mesh, k: Array, menzil: float, golge: bool) -> void: # 150 m'lik öbekler: görünmeyen çizilmez
	var h := {}
	for a in k[0].size():
		var o: Vector3 = k[0][a].origin
		var q := Vector2i(floori(o.x / 150.0), floori(o.z / 150.0))
		if not h.has(q): h[q] = []
		h[q].append(a)
	for q: Vector2i in h:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = not k[1].is_empty(); mm.mesh = me; mm.instance_count = h[q].size()
		for a in h[q].size():
			mm.set_instance_transform(a, k[0][h[q][a]])
			if mm.use_colors: mm.set_instance_color(a, k[1][h[q][a]])
		coklu.append([mm, menzil, golge])

func kur(el: Array) -> void:
	oku(el)
	for yo: Dictionary in yollar:
		for k in yo.p.size() - 1: yollar_i.ekle({"no": _sira(), "a": yo.p[k], "b": yo.p[k + 1], "yol": yo}, yo.p[k], yo.p[k + 1])
	_zemin(); _binalar(); _esyalar()
