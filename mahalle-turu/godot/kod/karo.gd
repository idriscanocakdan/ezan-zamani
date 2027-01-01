class_name Karo
# 600 m'lik karo: harita öğelerini okur, yüzeyleri ve eşyaları üretir. Ayrı iş parçacığında çalışır.
const G := 15.0 # arazi ızgarası
const EN := {"motorway": 12.0, "trunk": 11.0, "primary": 10.5, "secondary": 9.5, "tertiary": 8.5, "unclassified": 7.0, "residential": 7.0, "living_street": 6.0, "service": 4.5, "motorway_link": 6.0, "trunk_link": 6.0, "primary_link": 6.0, "secondary_link": 6.0, "tertiary_link": 6.0, "road": 7.0, "busway": 7.0, "pedestrian": 5.0, "footway": 2.0, "path": 1.6, "cycleway": 2.0, "steps": 2.0, "track": 3.0}
const YAYA := ["pedestrian", "footway", "path", "cycleway", "steps", "track"]
const ANA := ["primary", "secondary", "tertiary"]
const DUKKAN := {"supermarket": "Market", "convenience": "Bakkal", "bakery": "Fırın", "butcher": "Kasap", "greengrocer": "Manav", "clothes": "Giyim", "shoes": "Ayakkabı", "hairdresser": "Kuaför", "jewelry": "Kuyumcu", "optician": "Gözlükçü", "florist": "Çiçekçi", "books": "Kitapçı", "hardware": "Hırdavat", "furniture": "Mobilya", "electronics": "Elektronik", "car_repair": "Oto Tamir", "confectionery": "Tatlıcı", "toys": "Oyuncakçı", "mall": "Çarşı", "pharmacy": "Eczane", "bank": "Banka", "cafe": "Kahve", "restaurant": "Lokanta", "fast_food": "Büfe"}
const KURUM := {"hospital": "Hastane", "clinic": "Sağlık Merkezi", "police": "Polis", "fire_station": "İtfaiye", "school": "Okul", "kindergarten": "Anaokulu", "university": "Üniversite", "college": "Yüksekokul", "townhall": "Belediye", "library": "Kütüphane", "post_office": "Postane"}
const SIVA := ["#eae2cf", "#e0cfae", "#ece8de", "#d9c19c", "#dcb391", "#d3cec2", "#c6ccca", "#e2d8c8", "#cf9f83", "#ecdfbb", "#bfc8ba", "#dcc8bb", "#e7e4dd", "#b9c6cc", "#d6d2ca"]
const KIREMIT := ["#e0967a", "#cf866a", "#eba88a", "#b87560", "#d89a84", "#a87464"]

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
var bordur := Izgara.new() # kaldırım parçaları, fizik için
var lamba := [] # gece en yakın ikisi gerçek ışık verir
var istasyon := []
var sanayi := []
var park := [] # park etmiş arabalar: [nokta, açı, model, renk]
var otopark := [] # [merkez, alan çokgeni ya da boş]
var mekan := [] # [nokta, tür]: günlük hayat işlerinin gidilecek yerleri
var agir := [] # [düğüm üretici verileri]
var parca := [] # [mesh, menzil, gölge]
var coklu := [] # [mesh, [Transform3D], [Color] , menzil, gölge]
var no := 0
var R := RandomNumberGenerator.new()

# İş parçacığı olmayan tarayıcıda kurulum karelere bölünür; iş parçacığında bitis hiç dolmaz ve beklenmez.
var bitis := 0x7fffffffffffffff
static var dilim := 6000 # kare başına en çok bu kadar mikrosaniye
func ara() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame
	bitis = Time.get_ticks_usec() + dilim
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
		if Time.get_ticks_usec() > bitis: await ara()
		for b in NN: y0[a * NN + b] = pix.call((k0 + a) * G, (l0 + b) * G)

func y(p: Vector2) -> float:
	var x := clampf(p.x / G - (i * 40 - 20 - P), 0.0, NN - 1.001)
	var z := clampf(p.y / G - (j * 40 - 20 - P), 0.0, NN - 1.001)
	var a := int(x)
	var b := int(z)
	x -= a; z -= b
	var yy := yz if _oyuk else y0
	var h00 := yy[a * NN + b]
	var h11 := yy[(a + 1) * NN + b + 1]
	if x > z:
		var h10 := yy[(a + 1) * NN + b]
		return h00 + (h10 - h00) * x + (h11 - h10) * z
	var h01 := yy[a * NN + b + 1]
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
var _saha := []
var _dere := []
var _plaj := []
var yz := PackedFloat32Array() # su yatakları oyulmuş zemin
var _oyuk := false
var isik := [] # {p, yon, en, ofs, grup}
var eds := [] # {p, yon, en, limit}
var okullar := []
var etiket := [] # [konum, yazı]
var deniz := false
var deniz_kenar := []
var _bayrak := []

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
		if Time.get_ticks_usec() > bitis: await ara()
		var t: Dictionary = e.get("tags", {})
		if e.type == "node":
			var p := c.xz(e.lat, e.lon)
			if t.get("highway") == "crossing": _gecit[str(e.id)] = p
			elif t.get("natural") == "tree": _agac.append([p, _sayi(t.get("height")), t.has("anit")])
			elif t.get("amenity") == "fuel": istasyon.append(p)
			elif t.has("otopark"): otopark.append([p, PackedVector2Array()])
			elif KURUM.has(t.get("amenity", "")): _kurum.append([p, KURUM[t.amenity]]); mekan.append([p, KURUM[t.amenity]])
			elif DUKKAN.has(t.get("shop", "")) and not Unye.cikti(c, p, DUKKAN[t.shop]): _poi.append([p, DUKKAN[t.shop]]); mekan.append([p, DUKKAN[t.shop]])
			elif t.get("amenity") == "bench": _esya.append([p, "bank"])
		elif e.type == "relation":
			if t.has("building"):
				for m: Dictionary in e.members:
					if m.role == "outer": _bina_ekle(e, t, _halka(_nok(m.geometry)))
		else:
			var g := _nok(e.geometry)
			if g.size() < 2: continue
			if t.has("saha"): _saha.append([_halka(g), _halka(_nok(e.get("stadyum", [])))])
			elif t.has("building"): _bina_ekle(e, t, _halka(g))
			elif t.has("highway"):
				if t.get("tunnel") == "yes" or not EN.has(t.highway): continue
				var w := _sayi(t.get("width"))
				if w < 2.5 or w > 40.0: w = EN[t.highway]
				if t.get("oneway") == "yes" and w == 7.0: w = 6.0
				var tek: bool = t.get("oneway") in ["yes", "-1"]
				if t.get("oneway") == "-1": g.reverse()
				yollar.append({"p": g, "en": w, "tur": t.highway, "yaya": t.highway in YAYA, "ad": t.get("name", ""), "tek": tek, "no": int(e.id) % 1000000007, "dugum": e.get("nodes", [])})
			elif t.has("otopark"):
				var ho := _halka(g); var om := Vector2.ZERO
				for q in ho: om += q / ho.size()
				if ho.size() > 2: otopark.append([om, ho])
			elif t.get("place") == "square": _meydan.append(_halka(g))
			elif t.get("natural") == "water": _su.append([_halka(g), t.get("su", "gol")])
			elif t.has("waterway"): _dere.append([g, {"river": 9.0, "canal": 7.0}.get(t.waterway, 2.6)])
			elif t.get("natural") == "beach": _plaj.append(_halka(g))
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
	_bina.append({"no": int(e.id) % 1000000007, "r": r, "m": m, "alan": absf(alan), "h": _sayi(t.get("height")), "k": _sayi(t.get("building:levels")), "tur": t.building, "renk": t.get("building:colour", ""), "cati": t.get("roof:colour", ""), "bicim": t.get("roof:shape", ""), "kamu": t.get("kamu", "")})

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
func _ucgen_no(p: Vector2) -> Vector3i:
	var a := floori(p.x / G); var b := floori(p.y / G)
	return Vector3i(a, b, 1 if p.x / G - a > p.y / G - b else 0)
func _ort(Y: Yigin, r: PackedVector2Array, kal: float, col := Color.WHITE) -> void: # dışbükey parçayı arazi üçgenlerine keserek tam oturtur
	var t := _ucgen_no(r[0])
	var tek := true
	var k := Rect2(r[0], Vector2.ZERO)
	for p in r:
		k = k.expand(p)
		if tek and _ucgen_no(p) != t: tek = false
	if tek:
		var nr := nor(r[0])
		for x in range(1, r.size() - 1): Y.ucgen(ust(r[0], kal), ust(r[x], kal), ust(r[x + 1], kal), nr, col)
		return
	for a in range(floori(k.position.x / G), floori(k.end.x / G) + 1):
		for b in range(floori(k.position.y / G), floori(k.end.y / G) + 1):
			var o := Vector2(a, b) * G
			for u: PackedVector2Array in [PackedVector2Array([o, o + Vector2(G, 0), o + Vector2(G, G)]), PackedVector2Array([o, o + Vector2(G, G), o + Vector2(0, G)])]:
				for s in Geometry2D.intersect_polygons(r, u):
					var nr := nor(s[0])
					for x in range(1, s.size() - 1): Y.ucgen(ust(s[0], kal), ust(s[x], kal), ust(s[x + 1], kal), nr, col)

func _serit(Y: Yigin, p: PackedVector2Array, en: float, kay := 0.0, kal := 0.02) -> void:
	var eski := []
	for k in p.size():
		var s := _yan(p, k)
		var sira := [p[k] + s * (kay - en / 2.0), p[k] + s * (kay + en / 2.0)]
		if k and p[k].distance_squared_to(p[k - 1]) > 0.0001: _ort(Y, PackedVector2Array([eski[0], eski[1], sira[1], sira[0]]), kal)
		eski = sira
static func _yan(p: PackedVector2Array, k: int) -> Vector2: # köşede iki parçanın ortak dikmesi
	var d0 := (p[k] - p[maxi(0, k - 1)]).normalized()
	var d1 := (p[mini(p.size() - 1, k + 1)] - p[k]).normalized()
	var d := (d0 + d1).normalized()
	if d == Vector2.ZERO: d = d1 if d1 != Vector2.ZERO else (d0 if d0 != Vector2.ZERO else Vector2.RIGHT)
	return Vector2(-d.y, d.x) / maxf(0.55, absf(d.dot(d1 if d1 != Vector2.ZERO else d0)))

static func _uzun(r: PackedVector2Array) -> Vector2: # çokgenin en uzun kenarının yönü
	var b := Vector2.RIGHT; var en := 0.0
	for k in r.size():
		var v := r[(k + 1) % r.size()] - r[k]
		if v.length() > en: en = v.length(); b = v.normalized()
	return b
func _park_yerleri(r: PackedVector2Array) -> Array: # [merkez, yön]: iki sıra araba, arada yol
	var o := []; var x := _uzun(r); var n := Vector2(-x.y, x.x); var a := Vector2(INF, INF); var b := -a
	for p in r: var q := Vector2(p.dot(x), p.dot(n)); a = a.min(q); b = b.max(q)
	var v := a.y + 2.8; var sira := 0
	while v < b.y - 2.4:
		var u := a.x + 1.5
		while u < b.x - 1.2:
			var m := x * u + n * v; var tam := true
			for c2: Vector2 in [x * 1.2 + n * 2.3, x * 1.2 - n * 2.3, -x * 1.2 + n * 2.3, -x * 1.2 - n * 2.3]: tam = tam and Geometry2D.is_point_in_polygon(m + c2, r)
			if tam and not _icinde(m) and _yola_uzak(m, 16.0).d > 2.2: o.append([m, n if sira % 2 else -n])
			u += 2.6
		v += 11.0 if sira % 2 == 0 else 5.0
		sira += 1
	return o
func _park_cizgi(ci: Yigin, r: PackedVector2Array) -> void:
	for z: Array in _park_yerleri(r):
		var x := Vector2(-z[1].y, z[1].x)
		for s: float in [-1.3, 1.3]: _serit(ci, PackedVector2Array([z[0] + x * s - z[1] * 2.3, z[0] + x * s + z[1] * 2.3]), 0.11)

const KAL_EN := 2.2
const KAL_Y := 0.11
func _kaldirim(Y: Yigin, yo: Dictionary) -> void: # bordürlü, yükseltilmiş kaldırım; başka yolun asfaltına taşmaz
	var p: PackedVector2Array = yo.p
	var en: float = yo.en / 2.0
	for k in p.size() - 1:
		var l := p[k].distance_to(p[k + 1])
		if l < 0.05: continue
		var ad := []
		for w: Dictionary in yollar_i.yakin((p[k] + p[k + 1]) / 2.0, l / 2.0 + en + KAL_EN + 6.0):
			if not w.yol.yaya and w.yol != yo: ad.append([w.a, w.b, w.yol.en / 2.0])
		var n := 1 if ad.is_empty() else ceili(l / 2.0)
		var s0 := _yan(p, k); var s1 := _yan(p, k + 1)
		for yon: float in [-1.0, 1.0]:
			var e0 := p[k] + s0 * yon * en; var e1 := p[k + 1] + s1 * yon * en
			var g0 := _acik(e0, s0 * yon, ad); var oi := e0; var os := s0 * yon
			for a in range(1, n + 1):
				var t := float(a) / n
				var ic := e0.lerp(e1, t); var si := (s0.lerp(s1, t)) * yon
				var g := _acik(ic, si, ad)
				if g > 0.3 or g0 > 0.3:
					var b0 := oi; var b1 := ic
					if g <= 0.3 or g0 <= 0.3: # kavşakta bittiği yeri bul
						var u := 0.0; var v := 1.0
						for _x in 4:
							var m := (u + v) / 2.0
							if (_acik(oi.lerp(ic, m), os.lerp(si, m), ad) > 0.3) == (g0 > 0.3): u = m
							else: v = m
						if g0 > 0.3: b1 = oi.lerp(ic, u)
						else: b0 = oi.lerp(ic, v)
					var d0 := b0 + os * maxf(g0, 0.3); var d1 := b1 + si * maxf(g, 0.3)
					var h0 := b0 + os * 0.16; var h1 := b1 + si * 0.16
					if b0.distance_squared_to(b1) > 0.0004:
						_ort(Y, PackedVector2Array([b0, h0, h1, b1]), KAL_Y, Color(1.55, 1.55, 1.5))
						_ort(Y, PackedVector2Array([h0, d0, d1, h1]), KAL_Y)
						bordur.ekle({"no": _sira(), "r": [b0, d0, d1, b1]}, b0.min(d1), b0.max(d1))
						for z: Array in [[b0, b1, -si], [d0, d1, si]]:
							var nn: Vector2 = z[2].normalized()
							var na := maxi(1, ceili(z[0].distance_to(z[1]) / 5.0))
							for c in na:
								var q0: Vector2 = z[0].lerp(z[1], float(c) / na); var q1: Vector2 = z[0].lerp(z[1], float(c + 1) / na)
								Y.dort(ust(q0, -0.06), ust(q1, -0.06), ust(q1, KAL_Y), ust(q0, KAL_Y), Vector3(nn.x, 0, nn.y), Color(1.3, 1.3, 1.25))
				g0 = g; oi = ic; os = si
func _acik(ic: Vector2, yan: Vector2, ad: Array) -> float: # iç kenardan dışa ne kadar boşluk var
	var g := KAL_EN
	for w: Array in ad:
		for x: float in [0.15, 0.8, 1.5, 2.2]:
			if x > g: break
			var q := ic + yan * x
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q, w[0], w[1])) < w[2]: g = minf(g, maxf(0.0, x - 0.35)); break
	return g

func _disk(Y: Yigin, p: Vector2, r: float) -> void:
	var o := PackedVector2Array()
	for k in 12: o.append(p + Vector2.from_angle(TAU * k / 12) * r)
	_ort(Y, o, 0.02)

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

func _suda(p: Vector2, pay := 0.0) -> bool:
	for s: Array in _su:
		if (s[2] as Rect2).grow(pay).has_point(p) and Geometry2D.is_point_in_polygon(p, s[0]): return true
	for s: Array in _dere:
		if not (s[2] as Rect2).grow(s[1] + pay).has_point(p): continue
		for k in s[0].size() - 1:
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, s[0][k], s[0][k + 1])) < s[1] / 2.0 + pay: return true
	return false

func _sular() -> void:
	yz = y0.duplicate()
	for s: Array in _su + _dere:
		if Time.get_ticks_usec() > bitis: await ara()
		var k := Rect2(s[0][0], Vector2.ZERO)
		for p: Vector2 in s[0]: k = k.expand(p)
		s.append(k)
	var Y := Yigin.new()
	var es := Yigin.new()
	for s: Array in _su:
		if Time.get_ticks_usec() > bitis: await ara()
		var r: PackedVector2Array = s[0]
		var dz: bool = s[1] == "deniz"
		for a in NN: # yatağı oy
			if Time.get_ticks_usec() > bitis: await ara()
			for b in NN:
				if Time.get_ticks_usec() > bitis: await ara()
				var p := Vector2((i * 40 - 20 - P + a) * G, (j * 40 - 20 - P + b) * G)
				if s[2].has_point(p) and Geometry2D.is_point_in_polygon(p, r): yz[a * NN + b] = minf(y0[a * NN + b], 0.0) - 2.5 if dz else y0[a * NN + b] - 2.0
		var ak := Color(0.5, 0.5, 1.0 if dz else 0.0)
		if s[1] == "irmak": # uzun kenar boyunca, yokuş aşağı
			var q := _dik_kutu(r)
			var u: Vector2 = q.u
			if y(q.m + u * q.L * 0.4) > y(q.m - u * q.L * 0.4): u = -u
			ak = Color(0.5 + u.x * 0.5, 0.5 + u.y * 0.5, 0.0)
		var n0 := Y.v.size()
		_alan(Y, r)
		for a in range(n0, Y.v.size()): Y.v[a].y = 0.0 if dz else Y.v[a].y - 0.45; Y.c[a] = ak; Y.n[a] = Vector3.UP
		if dz:
			deniz = true
			var m := merkez()
			for e: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
				if Time.get_ticks_usec() > bitis: await ara()
				if Geometry2D.is_point_in_polygon(m + e * 299.0, r): deniz_kenar.append(Vector2i(e))
		var c := r.duplicate(); c.append(r[0]) # kıyı: yol geçmeyen yerde araba suya giremez
		for z: Array in _yuru(c, 4.0, 2.0):
			if Time.get_ticks_usec() > bitis: await ara()
			var o := (z[0] as Vector2) - merkez()
			if absf(o.x) > 300.0 or absf(o.y) > 300.0 or _yola_uzak(z[0], 20.0).d < 1.8: continue
			var e: Vector2 = z[1]
			duvarlar.ekle({"no": _sira(), "a": z[0] - e * 2.0, "b": z[0] + e * 2.0}, z[0] - e * 2.0, z[0] + e * 2.0)
			var kum := false
			for f: PackedVector2Array in _plaj: kum = kum or Geometry2D.is_point_in_polygon(z[0] + Vector2(e.y, -e.x) * 4.0, f)
			if kum: continue
			if s[1] != "gol": es.kutu(Vector3(z[0].x, (maxf(y(z[0]), 0.4) if dz else y(z[0])) - 1.1, z[0].y), Vector3(e.x, 0, e.y), Vector3(-e.y, 0, e.x), Vector3(4.05, 2.9, 0.55), Color("#a39d90"))
	for s: Array in _dere:
		if Time.get_ticks_usec() > bitis: await ara()
		var n0 := Y.v.size()
		_serit(Y, s[0], s[1])
		for a in range(n0, Y.v.size(), 6):
			if Time.get_ticks_usec() > bitis: await ara()
			var p := Vector2(Y.v[a].x, Y.v[a].z)
			var u := Vector2.ZERO
			var en := INF
			for k in s[0].size() - 1:
				if Time.get_ticks_usec() > bitis: await ara()
				var z := p.distance_to(Geometry2D.get_closest_point_to_segment(p, s[0][k], s[0][k + 1]))
				if z < en: en = z; u = (s[0][k + 1] - s[0][k]).normalized()
			for b in range(a, mini(a + 6, Y.v.size())): Y.c[b] = Color(0.5 + u.x * 0.5, 0.5 + u.y * 0.5, 0.0)
		for yan: float in [-1.0, 1.0]: # taşlı kıyı
			if Time.get_ticks_usec() > bitis: await ara()
			var kn := PackedVector2Array()
			for q: Array in _yuru(s[0], 2.2, 1.0):
				if Time.get_ticks_usec() > bitis: await ara()
				var q2: Vector2 = q[0] + Vector2(-q[1].y, q[1].x) * yan * (s[1] / 2.0 + 0.2)
				if _yola_uzak(q2, 12.0).d > 0.8: es.kutu(ust(q2, 0.05), Vector3(q[1].x, 0, q[1].y), Vector3(-q[1].y, 0, q[1].x), Vector3(1.5 + fmod(absf(q2.x), 0.9), 0.35 + fmod(absf(q2.y), 0.25), 0.7), Color("#8f8a7e"))
	# köprü: su üstünden geçen yolun iki yanına korkuluk
	for yo: Dictionary in yollar:
		if Time.get_ticks_usec() > bitis: await ara()
		for z: Array in _yuru(yo.p, 2.0, 1.0):
			if Time.get_ticks_usec() > bitis: await ara()
			if not _suda(z[0], 1.0): continue
			var e: Vector2 = z[1]
			for yan: float in [-1.0, 1.0]:
				if Time.get_ticks_usec() > bitis: await ara()
				var q: Vector2 = z[0] + Vector2(-e.y, e.x) * yan * (yo.en / 2.0 + (1.9 if not yo.yaya and yo.tur != "service" else 0.1))
				if _yola_uzak(q, 14.0).d < 0.3: continue
				var X := Vector3(e.x, 0, e.y); var Z := Vector3(-e.y, 0, e.x)
				es.kutu(ust(q, -0.45), X, Z, Vector3(2.05, 1.1, 0.4), Color("#b3aea2"))
				es.kutu(ust(q, 1.0), X, Z, Vector3(2.05, 0.07, 0.07), Color("#3f6a86")); es.kutu(ust(q, 0.6), X, Z, Vector3(2.05, 0.05, 0.05), Color("#3f6a86")); es.kutu(ust(q, 0.55), X, Z, Vector3(0.07, 0.95, 0.07), Color("#3f6a86"))
	await _koy(Y, Malzeme.m.su, false); await _koy(es, Malzeme.m.esya, true)

func _zemin() -> void:
	await _sular(); _oyuk = true
	var Y := Yigin.new()
	for a in 40:
		if Time.get_ticks_usec() > bitis: await ara()
		for b in 40:
			if Time.get_ticks_usec() > bitis: await ara()
			var o := Vector2((i * 40 - 20 + a) * G, (j * 40 - 20 + b) * G)
			var k := [o, o + Vector2(G, 0), o + Vector2(G, G), o + Vector2(0, G)]
			for u: Array in [[0, 1, 2], [0, 2, 3]]:
				if Time.get_ticks_usec() > bitis: await ara()
				Y.ucgen(ust(k[u[0]]), ust(k[u[1]]), ust(k[u[2]]), Vector3.UP)
	var sik := {} # binaların sıklaştığı yerde zemin beton, seyrekte çim
	for b: Dictionary in _bina:
		if Time.get_ticks_usec() > bitis: await ara()
		var q := Vector2i((b.m / 30.0).round())
		for x in [-1, 0, 1]:
			if Time.get_ticks_usec() > bitis: await ara()
			for z in [-1, 0, 1]: sik[q + Vector2i(x, z)] = sik.get(q + Vector2i(x, z), 0.0) + sqrt(b.alan) * (1.0 if x == 0 and z == 0 else 0.4)
	for a in Y.v.size():
		if Time.get_ticks_usec() > bitis: await ara()
		var q := Vector2(Y.v[a].x, Y.v[a].z); Y.n[a] = nor(q)
		Y.c[a] = Color(1, 1, 1, 1.0 - clampf((sik.get(Vector2i((q / 30.0).round()), 0.0) - 8.0) / 22.0, 0.0, 1.0))
	await _koy(Y, Malzeme.m.zemin, false)
	var ye := Yigin.new()
	for r: PackedVector2Array in _yesil: _alan(ye, r)
	await _koy(ye, Malzeme.m.cim, false)
	var ku := Yigin.new()
	for r: PackedVector2Array in _plaj: _alan(ku, r)
	await _koy(ku, Malzeme.m.kum, false); _oyuk = false
	var me := Yigin.new()
	for r: PackedVector2Array in _meydan: _alan(me, r)
	var ka := Yigin.new()
	var asf := Yigin.new()
	var ty := Yigin.new()
	var ci := Yigin.new(); var cd := Yigin.new(); var cb := Yigin.new()
	var say := {}
	for yo: Dictionary in yollar:
		if Time.get_ticks_usec() > bitis: await ara()
		for d: Variant in yo.dugum: say[str(d)] = say.get(str(d), 0) + 1
	for yo: Dictionary in yollar:
		if Time.get_ticks_usec() > bitis: await ara()
		var p: PackedVector2Array = yo.p
		if yo.yaya and yo.ad != Unye.CARSI:
			_serit(me if yo.tur == "pedestrian" else ka, p, yo.en)
			continue
		if c.xz(ESKI[0][0], ESKI[0][1]).distance_to(p[p.size() / 2]) < 75.0 and yo.tur in ["residential", "service", "living_street", "unclassified"]: _serit(ty, p, yo.en); continue # Kadılar Yokuşu'nun taş döşemesi
		var cs := Unye.carsi_mi(yo.ad)
		if cs == 2: _serit(ty, p, yo.en); continue
		if cs == 1: # gri taş döşeme, içinde açık renk kuşaklar
			_serit(cd, p, yo.en + 3.0)
			for s: float in [-1.5, 1.5]: _serit(cb, p, 0.35, s)
			for q: Array in _yuru(p, 7.0, 3.5): var w: Vector2 = Vector2(-q[1].y, q[1].x) * (yo.en / 2.0 + 1.3); _serit(cb, PackedVector2Array([q[0] - w, q[0] + w]), 0.3)
			continue
		if yo.tur != "service": _kaldirim(ka, yo)
		_serit(asf, p, yo.en)
		_disk(asf, p[0], yo.en / 2.0); _disk(asf, p[-1], yo.en / 2.0)
		for k in range(1, p.size() - 1):
			if Time.get_ticks_usec() > bitis: await ara()
			if (p[k] - p[k - 1]).normalized().dot((p[k + 1] - p[k]).normalized()) < 0.9: _disk(asf, p[k], yo.en / 2.0)
		if yo.en >= 7.0 and yo.tur in ["primary", "secondary", "tertiary", "trunk", "residential"]:
			var uz := 0.0
			for k in p.size() - 1: uz += p[k].distance_to(p[k + 1])
			for q: Array in _yuru(p, 9.0, 7.0):
				if Time.get_ticks_usec() > bitis: await ara()
				uz -= 9.0
				if uz < 3.0: break
				if yo.tur == "residential" and yo.en < 7.5: continue
				_serit(ci, PackedVector2Array([q[0], q[0] + q[1] * 3.0]), 0.13)
			if yo.tur in ["primary", "secondary", "trunk"]:
				for s: float in [-1.0, 1.0]: _serit(ci, p, 0.13, s * (yo.en / 2.0 - 0.35))
	for o: Array in otopark:
		if Time.get_ticks_usec() > bitis: await ara()
		if not o[1].is_empty(): _alan(asf, o[1]); _park_cizgi(ci, o[1])
	await _trafik(ci, say)
	# yaya geçitleri
	for yo: Dictionary in yollar:
		if Time.get_ticks_usec() > bitis: await ara()
		if yo.yaya: continue
		for k in mini(yo.dugum.size(), yo.p.size()):
			if Time.get_ticks_usec() > bitis: await ara()
			if _gecit.has(str(yo.dugum[k])):
				var d: Vector2 = (yo.p[mini(k + 1, yo.p.size() - 1)] - yo.p[maxi(k - 1, 0)]).normalized()
				var s := Vector2(-d.y, d.x)
				var x: float = -yo.en / 2.0 + 0.5
				while x < yo.en / 2.0 - 0.3: _serit(ci, PackedVector2Array([yo.p[k] + s * x - d * 1.5, yo.p[k] + s * x + d * 1.5]), 0.48); x += 0.96
	await _koy(me, Malzeme.m.meydan, false); await _koy(ka, Malzeme.m.kaldirim, false); await _koy(asf, Malzeme.m.asfalt, false); await _koy(ty, Malzeme.m.tasyol, false); await _koy(cd, Malzeme.m.carsi, false); await _koy(cb, Malzeme.m.kusak, false); await _koy(ci, Malzeme.m.cizgi, false, 240.0)

# ---------- saha ve stadyum
static func _dik_kutu(r: PackedVector2Array) -> Dictionary: # en küçük alanlı dikdörtgen
	var b := {"alan": INF}
	for k in r.size():
		var u := (r[(k + 1) % r.size()] - r[k]).normalized()
		var v := Vector2(-u.y, u.x)
		var a0 := INF; var a1 := -INF; var b0 := INF; var b1 := -INF
		for p in r: a0 = minf(a0, p.dot(u)); a1 = maxf(a1, p.dot(u)); b0 = minf(b0, p.dot(v)); b1 = maxf(b1, p.dot(v))
		if (a1 - a0) * (b1 - b0) < b.alan:
			b = {"alan": (a1 - a0) * (b1 - b0), "m": u * (a0 + a1) / 2 + v * (b0 + b1) / 2, "u": u, "v": v, "L": a1 - a0, "W": b1 - b0}
	if b.W > b.L: var t: Vector2 = b.u; b.u = b.v; b.v = -t; var l: float = b.L; b.L = b.W; b.W = l
	return b

func _sahalar() -> void:
	var ci := Yigin.new()
	var ye := Yigin.new()
	var es := Yigin.new()
	for s: Array in _saha:
		if Time.get_ticks_usec() > bitis: await ara()
		if s[0].size() < 3: continue
		var q := _dik_kutu(s[0])
		if q.L < 24.0 or q.L > 160.0 or q.L / q.W > 2.6: continue
		var m: Vector2 = q.m; var u: Vector2 = q.u; var v: Vector2 = q.v
		var a: float = q.L / 2 - 1.5; var w: float = q.W / 2 - 1.5
		var buyuk: bool = q.L > 80.0
		# biçilmiş çim şeritleri
		for k in 10:
			if Time.get_ticks_usec() > bitis: await ara()
			if k % 2: _serit(ye, PackedVector2Array([m + u * (a * (k / 5.0 - 1.0) + a / 10) - v * w, m + u * (a * (k / 5.0 - 1.0) + a / 10) + v * w]), a / 5)
		var ciz := func(p: PackedVector2Array) -> void: _serit(ci, p, 0.14)
		ciz.call(PackedVector2Array([m - u * a - v * w, m + u * a - v * w, m + u * a + v * w, m - u * a + v * w, m - u * a - v * w]))
		ciz.call(PackedVector2Array([m - v * w, m + v * w]))
		var da := PackedVector2Array()
		for k in 25: da.append(m + Vector2.from_angle(TAU * k / 24) * (9.15 if buyuk else w * 0.25))
		ciz.call(da)
		for y2: float in [-1.0, 1.0]:
			if Time.get_ticks_usec() > bitis: await ara()
			for o: Array in ([[16.5, 20.15], [5.5, 9.16]] if buyuk else [[a * 0.25, w * 0.5]]):
				if Time.get_ticks_usec() > bitis: await ara()
				ciz.call(PackedVector2Array([m + u * y2 * a - v * o[1], m + u * y2 * (a - o[0]) - v * o[1], m + u * y2 * (a - o[0]) + v * o[1], m + u * y2 * a + v * o[1]]))
			var g := 3.66 if buyuk else 1.6
			var gy := 2.44 if buyuk else 2.0
			for z: float in [-g, g]: Malzeme._silindir(es, ust(m + u * y2 * a + v * z), ust(m + u * y2 * a + v * z, gy), 0.06, 0.06, Color.WHITE, 6); _dik(m + u * y2 * a + v * z, 0.1)
			Malzeme._silindir(es, ust(m + u * y2 * a - v * g, gy), ust(m + u * y2 * a + v * g, gy), 0.06, 0.06, Color.WHITE, 6)
		if s[1].size() > 2 and not _bina.any(func(b: Dictionary) -> bool: return b.kamu == "stadyum" and b.m.distance_to(m) < 120.0): _tribun(es, m, u, v, a, w, s[1])
	await _koy(ye, Malzeme.m.cim_acik, false); await _koy(ci, Malzeme.m.cizgi, false, 260.0); await _koy(es, Malzeme.m.esya, true)

func _tribun(es: Yigin, m: Vector2, u: Vector2, v: Vector2, a: float, w: float, r: PackedVector2Array) -> void:
	var h0 := y(m)
	var koltuk := [Color("#b3262e"), Color("#e9e6df"), Color("#2b5fa8")]
	var X := Vector3(u.x, 0, u.y)
	for s: float in [-1.0, 1.0]:
		var n := v * s
		# saha kenarından stadyum sınırına kadar olan boşluk tribünün derinliğini verir
		var bos := 0.0
		while bos < 60.0 and Geometry2D.is_point_in_polygon(m + n * (w + bos + 1.0), r): bos += 1.0
		if bos < 7.0: continue
		var bas := 3.0 if bos < 16.0 else 9.0
		var sira := clampi(int((bos - bas) / 0.85), 4, 20 if s > 0.0 else 12)
		var boy := 0.0
		while boy < a * 0.92 and Geometry2D.is_point_in_polygon(m + n * (w + bas + 2.0) + u * boy, r) and Geometry2D.is_point_in_polygon(m + n * (w + bas + 2.0) - u * boy, r): boy += 2.0
		if boy < 10.0: continue
		var N := Vector3(n.x, 0, n.y)
		for k in sira:
			var p := m + n * (w + bas + k * 0.85)
			var ys := 1.1 + k * 0.45
			es.kutu(Vector3(p.x, h0 + ys / 2 - 0.4, p.y), X, N, Vector3(boy * 2, ys + 0.8, 0.85), Color("#a9aaa6"))
			var blok := int(boy * 2 / 12.0)
			for b in blok: es.kutu(Vector3(p.x, h0 + ys + 0.2, p.y) + X * ((b + 0.5) * (boy * 2 / blok) - boy) + N * 0.15, X, N, Vector3(boy * 2 / blok - 1.3, 0.4, 0.38), koltuk[(b + k / 7) % 3])
		var arka := m + n * (w + bas + sira * 0.85)
		var H := 1.1 + sira * 0.45
		var on := m + n * (w + bas - 0.5)
		for c: Array in [[on - u * boy, on + u * boy], [arka - u * boy, arka + u * boy], [on - u * boy, arka - u * boy], [on + u * boy, arka + u * boy]]: duvarlar.ekle({"no": _sira(), "a": c[0], "b": c[1]}, c[0], c[1])
		if s > 0.0: # kapalı tribün
			var d := sira * 0.85
			for b in range(0, int(boy * 2 / 8.0) + 1):
				var o := Vector3(arka.x, h0, arka.y) + X * (b * 8.0 - boy)
				es.kutu(o + Vector3(0, (H + 4.5) / 2, 0), X, N, Vector3(0.35, H + 4.5, 0.5), Color("#e4e4e0"))
			var c := Vector3(arka.x, h0 + H + 4.7, arka.y) - N * d * 0.42
			es.kutu(c, X, (N - Vector3(0, 0.12, 0)).normalized(), Vector3(boy * 2 + 2, 0.25, d + 2.0), Color("#dfe3e6"), true)
	for p: float in [-1.0, 1.0]: # ışık direkleri
		for s: float in [-1.0, 1.0]:
			var q := m + u * p * (a + 5.0) + v * s * (w + 6.0)
			if not Geometry2D.is_point_in_polygon(q, r) or _yola_uzak(q, 20.0).d < 1.0: continue
			var o := Vector3(q.x, h0, q.y)
			Malzeme._silindir(es, o, o + Vector3(0, 24, 0), 0.4, 0.2, Color("#9aa0a4"), 8); _dik(q, 0.5)
			var b := Vector3(m.x - q.x, 0, m.y - q.y).normalized()
			es.kutu(o + Vector3(0, 25, 0), b.cross(Vector3.UP), b, Vector3(4.2, 2.6, 0.4), Color("#f4f6f2"), true)
	var cev := r.duplicate(); cev.append(r[0]) # bahçe duvarı, yolun geçtiği yer açık
	for z: Array in _yuru(cev, 3.0, 1.5):
		if _yola_uzak(z[0], 14.0).d < 1.5: continue
		var e: Vector2 = z[1]
		es.kutu(ust(z[0], 1.0), Vector3(e.x, 0, e.y), Vector3(-e.y, 0, e.x), Vector3(3.05, 2.4, 0.2), Color("#d9d4c8"))
		duvarlar.ekle({"no": _sira(), "a": z[0] - e * 1.5, "b": z[0] + e * 1.5}, z[0] - e * 1.5, z[0] + e * 1.5)

# ---------- binalar
func _yola_uzak(p: Vector2, r: float) -> Dictionary: # en yakın araç yolu
	var b := {"d": INF}
	for s: Dictionary in yollar_i.yakin(p, r):
		if s.yol.yaya: continue
		var q := Geometry2D.get_closest_point_to_segment(p, s.a, s.b)
		var d = p.distance_to(q) - s.yol.en / 2.0
		if d < b.d: b = {"d": d, "q": q, "yol": s.yol, "s": s}
	return b

# Kadılar Yokuşu, Hamidiye'deki tescilli konutlar, Çifte Hamam ve Bakırcılar çevresi: geleneksel Ünye evleri
const ESKI := [[41.1302, 37.2849, 95.0], [41.1321, 37.2847, 45.0], [41.1296, 37.2858, 60.0]]
const HAMAM := [[41.12941, 37.28579], [41.1303, 37.2859]] # Çifte Hamam, Eski Hamam
# Süleyman Paşa Sarayı'nın ayakta kalan deniz tarafı surları: moloz taş, yaklaşık 7-8 m. Nokta: 41.1321, 37.2862'ye göre metre (doğu, güney)
const SUR := [[-37.0, 59.0], [-18.0, 50.0], [-11.0, 38.0], [-3.5, 4.0], [7.0, -31.0]]
func _sur(Y: Yigin) -> void:
	var o: Vector2 = c.xz(41.1321, 37.2862)
	var g := FastNoiseLite.new(); g.seed = 9; g.frequency = 0.09
	var yol := 0.0
	for a in SUR.size() - 1:
		if Time.get_ticks_usec() > bitis: await ara()
		var p := o + Vector2(SUR[a][0], SUR[a][1]); var q := o + Vector2(SUR[a + 1][0], SUR[a + 1][1])
		var m := (p + q) / 2.0; var l := p.distance_to(q)
		if absf(m.x - i * 600.0) > 300.0 or absf(m.y - j * 600.0) > 300.0: yol += l; continue
		var d := (q - p) / l; var s := Vector2(d.y, -d.x) * 0.65
		for z: Vector2 in [s, -s]: duvarlar.ekle({"no": _sira(), "a": p + z, "b": q + z}, p + z, q + z)
		var n := ceili(l / 1.6)
		for k in n:
			if Time.get_ticks_usec() > bitis: await ara()
			var t0 := l * k / n; var t1 := l * (k + 1) / n
			var a0 := p + d * t0; var a1 := p + d * t1
			var h0 := y(a0) + 7.3 + g.get_noise_1d(yol + t0) * 1.5; var h1 := y(a1) + 7.3 + g.get_noise_1d(yol + t1) * 1.5
			for z: Vector2 in [s, -s]:
				if Time.get_ticks_usec() > bitis: await ara()
				var nr := Vector3(z.x, 0, z.y).normalized()
				var b0 := y(a0) - 1.0; var b1 := y(a1) - 1.0
				Y.dort(Vector3(a0.x + z.x, b0, a0.y + z.y), Vector3(a1.x + z.x, b1, a1.y + z.y), Vector3(a1.x + z.x, h1, a1.y + z.y), Vector3(a0.x + z.x, h0, a0.y + z.y), nr, Color.WHITE, Vector2(yol + t0, -b0) / 2.6, Vector2(yol + t1, -b1) / 2.6, Vector2(yol + t1, -h1) / 2.6, Vector2(yol + t0, -h0) / 2.6)
			Y.dort(Vector3(a0.x + s.x, h0, a0.y + s.y), Vector3(a1.x + s.x, h1, a1.y + s.y), Vector3(a1.x - s.x, h1, a1.y - s.y), Vector3(a0.x - s.x, h0, a0.y - s.y), Vector3.UP, Color(0.85, 0.9, 0.8), Vector2(yol + t0, 0) / 2.6, Vector2(yol + t1, 0) / 2.6, Vector2(yol + t1, 1.3) / 2.6, Vector2(yol + t0, 1.3) / 2.6)
		yol += l
	for u: int in [0, SUR.size() - 1]: # kırık uçlar
		if Time.get_ticks_usec() > bitis: await ara()
		var p := o + Vector2(SUR[u][0], SUR[u][1]); var q := o + Vector2(SUR[1 if u == 0 else u - 1][0], SUR[1 if u == 0 else u - 1][1])
		if absf(p.x - i * 600.0) > 300.0 or absf(p.y - j * 600.0) > 300.0: continue
		var d := (p - q).normalized(); var s := Vector2(d.y, -d.x) * 0.65; var b := y(p)
		Y.dort(Vector3(p.x + s.x, b - 1, p.y + s.y), Vector3(p.x - s.x, b - 1, p.y - s.y), Vector3(p.x - s.x, b + 7.3, p.y - s.y), Vector3(p.x + s.x, b + 7.3, p.y + s.y), Vector3(d.x, 0, d.y), Color.WHITE, Vector2(0, 3), Vector2(0.5, 3), Vector2(0.5, 0), Vector2(0, 0))
func _kubbe(Y: Yigin, o: Vector3, cap: float, col: Color) -> void:
	for a in 6:
		for s in 20:
			var P := []
			for q: Array in [[a, s], [a, s + 1], [a + 1, s + 1], [a + 1, s]]:
				var f: float = PI / 2 * q[0] / 6.0; var t: float = TAU * q[1] / 20.0
				P.append(Vector3(cos(f) * cos(t), sin(f) * 0.8, cos(f) * sin(t)))
			Y.dort(o + P[0] * cap, o + P[1] * cap, o + P[2] * cap, o + P[3] * cap, (P[0] + P[1] + P[2] + P[3]).normalized(), col)
func _hamam(ts: Yigin, es: Yigin, b: Dictionary) -> void:
	var r: PackedVector2Array = b.r
	var tb := INF
	for p in r: tb = minf(tb, y(p))
	var h := y(b.m) + 5.0
	for a in r.size():
		var p := r[a]; var q := r[(a + 1) % r.size()]; var l := p.distance_to(q)
		if l < 0.05: continue
		ts.dort(Vector3(p.x, tb - 1, p.y), Vector3(q.x, tb - 1, q.y), Vector3(q.x, h, q.y), Vector3(p.x, h, p.y), Vector3(q.y - p.y, 0, p.x - q.x) / l, Color(1.1, 1.08, 1.0), Vector2(0, -tb + 1) / 2.6, Vector2(l, -tb + 1) / 2.6, Vector2(l, -h) / 2.6, Vector2(0, -h) / 2.6)
	binalar.ekle({"no": _sira(), "r": r}, _ek(r, false), _ek(r, true)); _duz(es, r, h, Color("#a59d8e"))
	var k := _dik_kutu(r)
	for s: float in [-0.25, 0.25]: _kubbe(es, Vector3(k.m.x + k.u.x * k.L * s, h, k.m.y + k.u.y * k.L * s), minf(k.L * 0.21, k.W * 0.4), Color("#8b8f8d"))
func _eski(p: Vector2) -> bool:
	for e: Array in ESKI:
		if c.xz(e[0], e[1]).distance_to(p) < e[2]: return true
	return false
func _binalar() -> void:
	var ce := Yigin.new(); ce.iki = true
	var ca := Yigin.new()
	var es := Yigin.new()
	var ta := Yigin.new()
	var ba := Yigin.new() # balkon ve tente: uzakta çizilmez
	var ts := Yigin.new() # taş yapılar
	var go := Yigin.new() # duvar dibi gölgesi
	await _sur(ts); Unye.arasta_lamba(self, es); Unye.iskele(self, es); Unye.anit(self, es)
	for z: Array in Unye.KURUM:
		if Time.get_ticks_usec() > bitis: await ara()
		var q := c.xz(z[1], z[2])
		if absf(q.x - i * 600.0) > 300.0 or absf(q.y - j * 600.0) > 300.0: continue
		_kurum = _kurum.filter(func(w: Array) -> bool: return w[1] != z[0] or w[0].distance_to(q) > 150.0)
		mekan = mekan.filter(func(w: Array) -> bool: return w[1] != z[0] or w[0].distance_to(q) > 150.0)
		_kurum.append([q, z[0], true]); mekan.append([q, z[0]])
		if z[0] == "Sanayi Sitesi": sanayi.append(q)
	var ham := []
	for z: Array in HAMAM:
		if Time.get_ticks_usec() > bitis: await ara()
		var hu := 22.0; var hb := -1
		for b: Dictionary in _bina:
			if Time.get_ticks_usec() > bitis: await ara()
			var u: float = c.xz(z[0], z[1]).distance_to(b.m)
			if b.tur != "mosque" and u < hu: hu = u; hb = b.no
		ham.append(hb)
	var de := Yigin.new() # klima, çanak, yağmur borusu: yalnızca yakında
	var tab := [] # tabela asılabilecek dükkân cepheleri
	for b: Dictionary in _bina:
		if Time.get_ticks_usec() > bitis: await ara()
		for a in b.r.size():
			if Time.get_ticks_usec() > bitis: await ara()
			var q: Vector2 = b.r[(a + 1) % b.r.size()]
			if b.r[a].distance_to(q) > 0.05: duvarlar.ekle({"no": _sira(), "a": b.r[a], "b": q, "bina": b.no}, b.r[a], q)
	var gur := FastNoiseLite.new(); gur.seed = 5; gur.frequency = 1.0 / 160.0 # komşu binalar benzer boyda
	for b: Dictionary in _bina:
		if Time.get_ticks_usec() > bitis: await ara()
		R.seed = b.no
		var r: PackedVector2Array = b.r
		var saray: bool = c.xz(Unye.TASCAMI[0], Unye.TASCAMI[1]).distance_to(b.m) < 12.0 and b.tur == "mosque"
		var kilise: bool = c.xz(Unye.KILISE[0], Unye.KILISE[1]).distance_to(b.m) < 12.0 and b.tur == "church"
		var cami: bool = b.tur == "mosque" or kilise
		var k: float = b.k if b.k > 0.0 else (b.h / 3.1 if b.h > 3.0 else 0.0)
		var km: String = b.kamu
		if km == "sanayi": sanayi.append(b.m)
		if km == "stadyum" and _saha_yakin(b.m) != null: _basamak(es, b, _saha_yakin(b.m)); continue
		if k <= 0.0 and km: k = {"okul": 3.0 if b.alan < 900.0 else 4.0, "hastane": 3.0 if b.alan < 500.0 else 6.0, "itfaiye": 2.0, "sanayi": 2.0, "stadyum": 3.0}.get(km, 3.0)
		if k <= 0.0: k = 1.0 if b.alan < 45.0 else (2.0 + R.randi() % 2 if b.alan < 110.0 else 4.3 + gur.get_noise_2d(b.m.x + i * 0.0, b.m.y) * 3.2 + R.randf_range(-1.1, 1.1))
		var carsi := 0 # Orta Çarşı ya da arasta cephesi
		if not cami and km == "" and k != 1.0:
			for a in r.size():
				if Time.get_ticks_usec() > bitis: await ara()
				var p := r[a]; var q := r[(a + 1) % r.size()]
				if p.distance_to(q) < 3.5: continue
				var yy := _yola_uzak((p + q) / 2.0 + Vector2(q.y - p.y, p.x - q.x).normalized() * 1.5, 11.0)
				if yy.d < 9.0 and Unye.carsi_mi(yy.yol.ad): carsi = Unye.carsi_mi(yy.yol.ad); break
		if carsi and b.k <= 0.0: k = clampf(k, 3.0, 5.0) if carsi == 1 else 3.0
		var eski: bool = _eski(b.m) and b.alan < 260.0 and not cami and km == "" and not carsi
		if eski: k = 3.0 if b.alan > 55.0 and R.randf() < 0.7 else 2.0
		if ham.has(b.no): _hamam(ts, es, b); continue
		k = clampf(roundf(k), 1.0, 30.0)
		var boy := 3.5 + (k - 1.0) * 3.0 + 0.45
		if cami: boy = 5.2 if saray else (8.2 if kilise else maxf(7.0, sqrt(b.alan) * 0.42))
		var tab0 := INF
		var tab1 := -INF
		for p in r: tab0 = minf(tab0, y(p)); tab1 = maxf(tab1, y(p))
		var taban := lerpf(tab0, tab1, 0.35)
		var renk := Color(b.renk) if b.renk != "" else Color(SIVA[R.randi() % SIVA.size()])
		if cami: renk = Color("#d9d2c2")
		if saray or kilise: b.bicim = "hipped"
		if km and b.renk == "": renk = Color(TIP[km][0])
		if carsi: renk = Color(["#f3e7c4", "#f6efdc", "#efe0b4", "#f4ead0"][b.no % 4]) if carsi == 1 else Color(["#eadbb8", "#e6d5ae", "#efe2c6"][b.no % 3])
		if eski: renk = Color(["#f6f3ea", "#f4efe3", "#f1eadb", "#f7f4ee"][R.randi() % 4])
		var r2 := r.duplicate() # üst katlar: yola bakan cephe öne çıkar
		var cik := {}
		if km == "" and not cami and k > 1.0 and b.alan > 60.0 and not carsi and R.randf() < (0.9 if eski else 0.72):
			for a in r.size():
				if Time.get_ticks_usec() > bitis: await ara()
				var p := r[a]; var q := r[(a + 1) % r.size()]; var l := p.distance_to(q)
				if l < 4.5: continue
				var n2 := Vector2(q.y - p.y, p.x - q.x) / l
				var y0_ := _yola_uzak((p + q) / 2.0 + n2 * 1.5, 12.0)
				if y0_.d < 0.6 or y0_.d > 10.0 or (y0_.q - (p + q) / 2.0).dot(n2) <= 0.0: continue
				var c := minf(0.55 if eski else 1.05, y0_.d + 0.9)
				r2[a] += n2 * c; r2[(a + 1) % r.size()] += n2 * c; cik[a] = c
		var gir := [] # kamu binasının girişi: yola bakan en uzun duvar
		if km == "okul": okullar.append(b.m)
		var yakin_dukkan := false
		for p: Array in _poi:
			if Time.get_ticks_usec() > bitis: await ara()
			if (p[0] as Vector2).distance_to(b.m) < sqrt(b.alan) * 0.75 + 4.0: yakin_dukkan = true
		for a in r.size():
			if Time.get_ticks_usec() > bitis: await ara()
			var p := r[a]
			var q := r[(a + 1) % r.size()]
			var l := p.distance_to(q)
			if l < 0.05: continue
			var d := (q - p) / l
			var n2 := Vector2(d.y, -d.x) # dışa bakan (saat yönü tersi halka)
			var orta := (p + q) / 2.0 + n2 * 1.5
			var yola := _yola_uzak(orta, 16.0) if l > 3.5 else {"d": INF}
			var gp := maxi(1, ceili(l / 7.0))
			for g in gp:
				if Time.get_ticks_usec() > bitis: await ara()
				var g0 := p + d * l * g / gp; var g1 := p + d * l * (g + 1) / gp; var n0 := go.v.size()
				for bk: Array in [[0.0, 0.35, 0.60, 0.28], [0.35, 1.8, 0.28, 0.0]]:
					var gs := go.v.size(); go.dort(ust(g0 + n2 * bk[0], 0.15), ust(g1 + n2 * bk[0], 0.15), ust(g1 + n2 * bk[1], 0.15), ust(g0 + n2 * bk[1], 0.15), Vector3.UP)
					for gk in range(gs, go.v.size()): go.c[gk] = Color(0, 0, 0, bk[2] if absf((Vector2(go.v[gk].x, go.v[gk].z) - g0).dot(n2) - bk[0]) < 0.02 else bk[3])
				for z: int in [n0 + 2, n0 + 4, n0 + 5, n0 + 1]:
					if absf((Vector2(go.v[z].x, go.v[z].z) - p).dot(n2)) > 0.7: go.c[z] = Color(0, 0, 0, 0)
			var bakar: bool = yola.d < 11.0 and (yola.q - orta).dot(n2) > 0.0
			if km and l > 4.0 and (gir.is_empty() or l * (2.0 if bakar else 1.0) > gir[4]): gir = [p, d, n2, l, l * (2.0 if bakar else 1.0)]
			if km and l > 1.0: _serit_kat(es, p, d, n2, l, taban, boy, k, Color(TIP[km][1]), km)
			var duk: bool = not cami and km == "" and bakar and l > 4.0 and k > 1.0 and (yakin_dukkan or yola.yol.tur in ANA and R.randf() < 0.75)
			var cn := Unye.carsi_mi(yola.yol.ad) if carsi and yola.d < 11.0 and bakar else 0
			if cn and l > 2.6: duk = true
			var nr := Vector3(n2.x, 0, n2.y)
			var sagir := false # bitişik binaya bakan duvar penceresizdir
			if not bakar and km == "" and not cami and l > 3.0:
				for w: Dictionary in duvarlar.yakin((p + q) / 2.0 + n2 * 1.3, 1.6):
					if w.get("bina", b.no) != b.no and Geometry2D.get_closest_point_to_segment((p + q) / 2.0 + n2 * 1.3, w.a, w.b).distance_to((p + q) / 2.0 + n2 * 1.3) < 1.5: sagir = true; break
			var cc := Color(renk, 0.0 if duk else (1.0 / 3.0 if sagir else (2.0 / 3.0 if eski else 1.0)))
			var A := Vector3(p.x, taban, p.y)
			var B := Vector3(q.x, taban, q.y)
			var H := Vector3(0, boy, 0)
			var D := Vector3(0, minf(-0.6, tab0 - taban - 0.6), 0)
			if cik.is_empty(): ce.dort(A + D, B + D, B + H, A + H, nr, cc, Vector2(0, D.y), Vector2(l, D.y), Vector2(l, boy), Vector2(0, boy), Vector2(l, boy) if not cami else Vector2(1.0, boy))
			else:
				var K := Vector3(0, 3.5, 0)
				var A2 := Vector3(r2[a].x, taban, r2[a].y); var B2 := Vector3(r2[(a + 1) % r.size()].x, taban, r2[(a + 1) % r.size()].y)
				var l2 := A2.distance_to(B2)
				var nr2 := Vector3(B2.z - A2.z, 0, A2.x - B2.x).normalized()
				ce.dort(A + D, B + D, B + K, A + K, nr, cc, Vector2(0, D.y), Vector2(l, D.y), Vector2(l, 3.5), Vector2(0, 3.5), Vector2(l, boy))
				ce.dort(A2 + K, B2 + K, B2 + H, A2 + H, nr2, cc, Vector2(0, 3.5), Vector2(l2, 3.5), Vector2(l2, boy), Vector2(0, boy), Vector2(l2, boy))
				if A.distance_to(A2) + B.distance_to(B2) > 0.1: es.dort(A + K, B + K, B2 + K, A2 + K, Vector3.DOWN, renk.darkened(0.25))
				if cik.has(a): A = A2; B = B2; l = l2
			if km == "" and not cami and not sagir and l > 3.0:
				var ds := Vector3(d.x, 0, d.y)
				if R.randf() < 0.55: de.kutu(A + ds * 0.18 + nr * 0.07 + Vector3(0, boy / 2.0 + 1.6, 0), ds, nr, Vector3(0.1, boy - 3.4, 0.1), Color("#8f8b84")) # yağmur borusu
				if not eski:
					var gz := maxi(1, floori(l / 2.9))
					for f in range(1, int(k)):
						for g in gz:
							if R.randf() > 0.13: continue
							var o := A + ds * (l / gz * (g + 0.96)) + nr * 0.2 + Vector3(0, 3.5 + (f - 1) * 3.0 + 0.55, 0)
							_es("klima", o - nr * 0.06 - Vector3(0, 0.28, 0), atan2(nr.x, nr.z))
			var D3 := Vector3(d.x, 0, d.y)
			var n := maxi(1, floori(l / 2.9))
			var gen := l / n
			if duk:
				tab.append([orta, A, D3, nr, l, b.no])
				var kol := Color(["#9c2b2b", "#2c5f3f", "#2a4a80", "#b98a2e", "#6b6b6b"][R.randi() % 5])
				if cn: Unye.carsi_cephe(self, es, ba, de, cn, A, D3, nr, l, boy, int(k), b.no)
				for g in n:
					if R.randf() < 0.35 or cn: continue
					var o := A + D3 * (gen * (g + 0.5)) + Vector3(0, 2.72, 0)
					var x := D3 * (gen * 0.47)
					var uc := nr * 1.15 + Vector3(0, -0.42, 0)
					ba.dort(o - x, o + x, o + x + uc, o - x + uc, (nr * 0.35 + Vector3.UP).normalized(), kol)
					ba.dort(o - x, o + x, o + x + uc, o - x + uc, -(nr * 0.35 + Vector3.UP).normalized(), kol.darkened(0.35))
					ba.dort(o - x + uc, o + x + uc, o + x + uc - Vector3(0, 0.2, 0), o - x + uc - Vector3(0, 0.2, 0), nr, kol.lightened(0.15))
			if k > 2.0 and l > 5.5 and bakar and not cami and km == "" and not eski and cn != 2 and R.randf() < (0.85 if not cn else 0.35): # balkonlar
				var ofs := R.randi() % 2
				var tipi := R.randi() % 3 # dolu korkuluk, demir korkuluk, camla kapatılmış
				var kor := Color(["#4b4f52", "#e6e3dc", "#7a5c43"][R.randi() % 3])
				for f in range(1, int(k)):
					for g in n:
						if g % 2 != ofs and n > 1: continue
						var o := A + D3 * (gen * (g + 0.5)) + Vector3(0, 3.5 + (f - 1) * 3.0, 0)
						var w := minf(gen * 0.95, 2.9)
						ba.kutu(o + nr * 0.55 + Vector3(0, 0.0, 0), D3, nr, Vector3(w, 0.16, 1.1), renk.darkened(0.12), true)
						var kapali := tipi == 2 and R.randf() < 0.75 or R.randf() < 0.1
						if tipi == 0 or kapali:
							ba.kutu(o + nr * 1.05 + Vector3(0, 0.5, 0), D3, nr, Vector3(w, 0.9, 0.1), renk.lightened(0.12) if b.no % 2 else renk.darkened(0.2))
							for s: float in [-0.5, 0.5]: ba.kutu(o + nr * 0.55 + D3 * ((w - 0.1) * s) + Vector3(0, 0.5, 0), D3, nr, Vector3(0.1, 0.9, 0.95), renk.lightened(0.05))
						else:
							ba.kutu(o + nr * 1.07 + Vector3(0, 0.98, 0), D3, nr, Vector3(w, 0.05, 0.05), kor)
							for s: float in [-0.5, 0.5]: ba.kutu(o + nr * 0.55 + D3 * (w * s) + Vector3(0, 0.55, 0), D3, nr, Vector3(0.04, 0.9, 1.05), kor)
							var cb := maxi(3, int(w / 0.28))
							for c in cb: de.kutu(o + nr * 1.07 + D3 * (w * ((c + 0.5) / cb - 0.5)) + Vector3(0, 0.5, 0), D3, nr, Vector3(0.03, 0.9, 0.03), kor)
						if kapali:
							ba.kutu(o + nr * 1.05 + Vector3(0, 1.85, 0), D3, nr, Vector3(w, 1.75, 0.05), Color("#5d7078"))
							for c in 4: de.kutu(o + nr * 1.09 + D3 * ((w - 0.05) * (c / 3.0 - 0.5)) + Vector3(0, 1.85, 0), D3, nr, Vector3(0.06, 1.75, 0.05), Color("#e9e9e6"))
							ba.kutu(o + nr * 0.55 + Vector3(0, 2.78, 0), D3, nr, Vector3(w, 0.1, 1.1), renk.darkened(0.1), true)
						elif R.randf() < 0.16: # çamaşır
							for c in 4: de.kutu(o + nr * 1.2 + D3 * (w * (c / 4.0 - 0.36)) + Vector3(0, 0.62, 0), D3, nr, Vector3(0.42, 0.55 + 0.2 * (c % 2), 0.02), Color(["#f2f2ee", "#8fa9c9", "#c96f5f", "#e6d7a4"][(c + b.no) % 4]))
						if R.randf() < 0.12: de.kutu(o + nr * 1.25 + D3 * (w * 0.35) + Vector3(0, 1.25, 0), D3, (nr + Vector3.UP * 0.4).normalized(), Vector3(0.62, 0.62, 0.05), Color("#d9d9d4")) # çanak
		binalar.ekle({"no": _sira(), "r": r}, _ek(r, false), _ek(r, true))
		_cati(ca, es, r2, taban + boy, b, cami and not saray and not kilise)
		if saray: _minare(es, r[0], taban + boy)
		if gir: _giris(es, ta, b, km, gir, taban, boy)
	# dükkân tabelaları: her işletme en yakın boş cepheye
	var dolu := {}
	for p: Array in _poi:
		if Time.get_ticks_usec() > bitis: await ara()
		var en := 15.0
		var se := -1
		for t in tab.size():
			if Time.get_ticks_usec() > bitis: await ara()
			if dolu.has(t): continue
			var u: float = (tab[t][0] as Vector2).distance_to(p[0])
			if u < en: en = u; se = t
		if se >= 0: dolu[se] = true; _tabela(ta, tab[se], p[1], 3.06, minf(tab[se][4] - 0.5, 4.2))
	for p: Array in _kurum:
		if Time.get_ticks_usec() > bitis: await ara()
		if p.size() < 3 and _bayrak.any(func(q: Vector2) -> bool: return q.distance_to(p[0]) < 90.0): continue
		var en := 60.0
		var se := []
		for s: Dictionary in duvarlar.yakin(p[0], 60.0):
			if Time.get_ticks_usec() > bitis: await ara()
			var l: float = s.a.distance_to(s.b)
			var m: Vector2 = (s.a + s.b) / 2.0
			var u: float = m.distance_to(p[0])
			if l > 6.0 and u < en:
				var d: Vector2 = (s.b - s.a) / l
				var yk := _yola_uzak(m, 40.0)
				var ek: float = 0.0 if yk.d < 40.0 and (yk.q - m).dot(Vector2(d.y, -d.x)) > 0.0 else 30.0
				if u + ek < en: en = u + ek; se = [m, Vector3(s.a.x, y(m), s.a.y), Vector3(d.x, 0, d.y), Vector3(d.y, 0, -d.x), l]
		if not se.is_empty(): _tabela(ta, se, p[1], 3.6, 5.4)
	for o: Array in otopark: # direk üstünde "Otopark" levhası, yola bakar
		var g := o[0] as Vector2; var yk := _yola_uzak(g, 60.0)
		if yk.d == INF: continue
		var bk := (yk.q - g) as Vector2; bk = bk.normalized() if bk.length() > 0.5 else Vector2.RIGHT
		var dp: Vector2 = g
		for _a in 40: # yolun hemen kıyısına kadar yaklaş
			if Time.get_ticks_usec() > bitis: await ara()
			if _yola_uzak(dp, 60.0).d < 2.0 or _icinde(dp + bk * 1.5): break
			dp += bk
		if _icinde(dp): continue
		var t := Vector3(-bk.y, 0, bk.x); var nn := Vector3(bk.x, 0, bk.y); var to := Vector3(dp.x, y(dp), dp.y)
		for s: float in [-1.1, 1.1]: es.kutu(to + t * s + Vector3(0, 1.5, 0), t, nn, Vector3(0.09, 3.0, 0.09), Color("#6d7378"))
		es.kutu(to + Vector3(0, 2.75, 0), t, nn, Vector3(2.6, 0.62, 0.08), Color("#1a56b0"), true)
		_tabela(ta, [dp, to - t * 1.3, t, nn, 2.6], "Otopark", 2.75, 2.5); _dik(dp, 0.2)
	await _koy(bakir, Malzeme.m.bakir, false, 60.0)
	await _koy(ce, Malzeme.m.cephe, true, 0.0, true); await _koy(ca, Malzeme.m.kiremit, true, 0.0, true); await _koy(es, Malzeme.m.esya, true); await _koy(ba, Malzeme.m.esya, true, 190.0); await _koy(de, Malzeme.m.esya, false, 85.0); await _koy(ts, Malzeme.m.tas, true, 0.0, true); await _koy(go, Malzeme.m.golge, false, 150.0); await _koy(ta, Malzeme.m.tabela, false, 260.0)

const TIP := {"okul": ["#edc27a", "#b5482e"], "hastane": ["#eef4f5", "#1f8fa8"], "polis": ["#e6ebf2", "#1d4f9e"], "itfaiye": ["#e9dfd2", "#b3261e"], "resmi": ["#ddd0b6", "#8b6f47"], "sanayi": ["#b4bfc4", "#56707e"], "stadyum": ["#cfd3d3", "#2f6f55"]}
const LEVHA := {"okul": "Okul", "hastane": "Hastane", "polis": "Polis", "itfaiye": "İtfaiye"}

func _serit_kat(es: Yigin, p: Vector2, d: Vector2, n: Vector2, l: float, tb: float, boy: float, k: float, renk: Color, km: String) -> void:
	var m := p + d * l / 2.0 + n * 0.06
	var X := Vector3(d.x, 0, d.y); var N := Vector3(n.x, 0, n.y)
	es.kutu(Vector3(m.x, tb + 0.4, m.y), X, N, Vector3(l + 0.12, 0.8, 0.14), renk.darkened(0.25))
	for f in (range(1, int(k)) if km != "sanayi" else [int(k) - 1]): es.kutu(Vector3(m.x, tb + 3.5 + (f - 1) * 3.0, m.y), X, N, Vector3(l + 0.12, 0.34 if km != "hastane" else 0.55, 0.16), renk)
	es.kutu(Vector3(m.x, tb + boy - 0.1, m.y), X, N, Vector3(l + 0.2, 0.5, 0.3), renk)

func _giris(es: Yigin, ta: Yigin, b: Dictionary, km: String, g: Array, tb: float, boy: float) -> void:
	var p: Vector2 = g[0]; var d: Vector2 = g[1]; var n: Vector2 = g[2]; var l: float = g[3]
	var m := p + d * l / 2.0
	var X := Vector3(d.x, 0, d.y); var N := Vector3(n.x, 0, n.y)
	var o := Vector3(m.x, tb, m.y)
	var renk := Color(TIP[km][1])
	if km == "itfaiye": # kırmızı garaj kapıları
		for a in int(l / 4.4): es.kutu(o + X * ((a + 0.5) * 4.4 - l / 2.0) + Vector3(0, 1.75, 0) + N * 0.1, X, N, Vector3(3.6, 3.3, 0.12), renk)
	elif km != "sanayi":
		var w := minf(l * 0.5, 7.0)
		es.kutu(o + N * 1.5 + Vector3(0, 3.1, 0), X, N, Vector3(w, 0.3, 3.0), renk, true)
		for s: float in [-0.45, 0.45]: es.kutu(o + N * 2.7 + X * (w * s) + Vector3(0, 1.45, 0), X, N, Vector3(0.3, 3.2, 0.3), Color("#efece4"))
		for a in 3: es.kutu(o + N * (1.0 + a * 0.35) + Vector3(0, 0.45 - a * 0.16, 0), X, N, Vector3(w * 0.8, 0.16, 0.9), Color("#c9c3b6"))
	for q: Vector2 in _bayrak:
		if q.distance_to(m) < 70.0: return
	if km == "sanayi" or km == "stadyum": return
	_bayrak.append(m)
	if LEVHA.has(km): _tabela(ta, [m, Vector3(p.x, tb, p.y), X, N, l], LEVHA[km], 4.3, minf(l - 0.4, 9.0))
	if km == "hastane": # çatıda ve yanda mavi H
		for z: Array in [[o + Vector3(0, boy + 2.2, 0) - N * 1.0, 1.0]]:
			es.kutu(z[0], X, N, Vector3(4.0, 4.0, 0.3), Color("#1a56b0"), true)
			for s: float in [-0.9, 0.9]: es.kutu(z[0] + X * s + N * 0.18, X, N, Vector3(0.55, 2.7, 0.08), Color.WHITE)
			es.kutu(z[0] + N * 0.18, X, N, Vector3(1.8, 0.55, 0.08), Color.WHITE)
	# bayrak direği
	var q := m + n * 4.5 + d * minf(l * 0.35, 5.0)
	if _yola_uzak(q, 20.0).d < 0.6: q = m + n * 1.2 + d * minf(l * 0.45, 5.0)
	var f := ust(q)
	Malzeme._silindir(es, f, f + Vector3(0, 9.0, 0), 0.07, 0.04, Color("#e8e8e6"), 7); _dik(q, 0.15)
	var K := f + Vector3(0, 8.9, 0) # hoist sol üst; boy 3, en 2
	for s: float in [-1.0, 1.0]:
		var nn := N * s
		es.dort(K, K + X * 3.0, K + X * 3.0 - Vector3(0, 2, 0), K - Vector3(0, 2, 0), nn, Color("#e30a17"))
		var T := func(u: Vector2) -> Vector3: return K + X * u.x * 2.0 - Vector3(0, u.y * 2.0, 0) + nn * 0.02
		for a in 24: # hilal: dış çember (0.5, r .25), iç çember (0.5625, r .2)
			var P3 := []
			for t: float in [a / 24.0, (a + 1) / 24.0]:
				var w := lerpf(0.645, TAU - 0.645, t) # kesişim açısı
				var dis := Vector2(0.5, 0.5) + Vector2.from_angle(w) * 0.25
				var w2 := lerpf(0.852, TAU - 0.852, t)
				P3.append_array([dis, Vector2(0.5625, 0.5) + Vector2.from_angle(w2) * 0.2])
			es.dort(T.call(P3[0]), T.call(P3[1]), T.call(P3[3]), T.call(P3[2]), nn, Color.WHITE)
		var yc := Vector2(0.8208, 0.5)
		for a in 5:
			var w := PI + TAU * a / 5.0
			es.dort(T.call(yc), T.call(yc + Vector2.from_angle(w - TAU / 10) * 0.0477), T.call(yc + Vector2.from_angle(w) * 0.125), T.call(yc + Vector2.from_angle(w + TAU / 10) * 0.0477), nn, Color.WHITE)

func _saha_yakin(m: Vector2) -> Variant:
	for s: Array in _saha:
		var q := _dik_kutu(s[0])
		if q.m.distance_to(m) < 120.0 and q.L > 40.0: return q
	return null

func _basamak(es: Yigin, b: Dictionary, q: Dictionary) -> void: # gerçek tribün izi, sahadan uzaklaştıkça yükselir
	var r: PackedVector2Array = b.r
	var h0 := y(q.m)
	var koltuk := [Color("#b3262e"), Color("#e4e1da"), Color("#2b5fa8")]
	for a in r.size(): duvarlar.ekle({"no": _sira(), "a": r[a], "b": r[(a + 1) % r.size()]}, r[a], r[(a + 1) % r.size()])
	var L: float = q.L / 2; var W: float = q.W / 2
	var kare := func(g: float) -> PackedVector2Array: return PackedVector2Array([q.m - q.u * (L + g) - q.v * (W + g), q.m + q.u * (L + g) - q.v * (W + g), q.m + q.u * (L + g) + q.v * (W + g), q.m - q.u * (L + g) + q.v * (W + g)])
	var kose: PackedVector2Array = kare.call(300.0)
	for yan in 4:
		var dilim := PackedVector2Array([q.m, kose[yan], kose[(yan + 1) % 4]])
		for par in Geometry2D.intersect_polygons(r, dilim):
			var ilk := -1
			for k in 40:
				var g0 := -2.0 + k * 1.5
				for z in Geometry2D.intersect_polygons(par, kare.call(g0 + 1.5)):
					for t in (Geometry2D.clip_polygons(z, kare.call(g0)) if g0 > -2.0 else [z]):
						if t.size() < 3: continue
						if ilk < 0: ilk = k
						var H := h0 + 1.2 + minf(k - ilk, 16) * 0.72
						_duz(es, t, H, koltuk[((k - ilk) / 4) % 3] if k > ilk else Color("#b9bab6"))
						for a in t.size():
							var A: Vector2 = t[a]; var B: Vector2 = t[(a + 1) % t.size()]
							var e := (B - A).normalized()
							var nn := Vector3(e.y, 0, -e.x) if not Geometry2D.is_polygon_clockwise(t) else Vector3(-e.y, 0, e.x)
							if A.distance_to(B) > 0.05: es.dort(Vector3(A.x, h0 - 1.5, A.y), Vector3(B.x, h0 - 1.5, B.y), Vector3(B.x, H, B.y), Vector3(A.x, H, A.y), nn, Color("#c6c6c0"))
						if yan == 2 and k - ilk > 3: # kapalı tribün
							_duz(es, t, h0 + 1.2 + 16 * 0.72 + 3.6, Color("#e3e7ea")); var kn := es.v.size()
							for a in range(2, t.size()): es.ucgen(Vector3(t[0].x, h0 + 16.2, t[0].y), Vector3(t[a - 1].x, h0 + 16.2, t[a - 1].y), Vector3(t[a].x, h0 + 16.2, t[a].y), Vector3.DOWN, Color("#9aa3a8"))

# ---------- trafik ışığı ve hız kamerası
const TRAFIK := ["trunk", "primary", "secondary", "tertiary"]
static func limit(tur: String) -> int: return {"motorway": 120, "trunk": 90, "primary": 70, "living_street": 20, "service": 30}.get(tur, 50)

func _trafik(ci: Yigin, say: Dictionary) -> void:
	var dug := {}
	for yo: Dictionary in yollar:
		if Time.get_ticks_usec() > bitis: await ara()
		if yo.yaya or yo.tur == "service": continue
		for k in mini(yo.dugum.size(), yo.p.size()):
			if Time.get_ticks_usec() > bitis: await ara()
			var a := str(yo.dugum[k])
			if say.get(a, 0) < 2: continue
			if not dug.has(a): dug[a] = [yo.p[k], []]
			for s: int in [-1, 1]:
				if Time.get_ticks_usec() > bitis: await ara()
				if k + s >= 0 and k + s < yo.p.size(): dug[a][1].append([(yo.p[k + s] - yo.p[k]).normalized(), yo, s])
	var kav := []
	for a: String in dug:
		if Time.get_ticks_usec() > bitis: await ara()
		var m: Vector2 = dug[a][0]
		if absf(m.x - i * 600.0) > 280.0 or absf(m.y - j * 600.0) > 280.0: continue
		var kol: Array = dug[a][1]
		var ana := kol.filter(func(z: Array) -> bool: return z[1].tur in TRAFIK).size()
		if kol.size() >= 3 and ana >= 3: kav.append([ana * 10 + kol.size(), m, kol])
	kav.sort_custom(func(x: Array, z: Array) -> bool: return x[0] > z[0] if x[0] != z[0] else x[1].x < z[1].x)
	var koyulan := []
	for z: Array in kav:
		if Time.get_ticks_usec() > bitis: await ara()
		var m: Vector2 = z[1]
		if koyulan.any(func(q: Vector2) -> bool: return q.distance_to(m) < 120.0): continue
		koyulan.append(m)
		var ofs := fposmod(m.x * 0.013 + m.y * 0.007, 1.0)
		var gen := 0.0
		for q: Array in z[2]: gen = maxf(gen, q[1].en)
		var eks := (z[2][0][0] as Vector2).angle()
		for q: Array in z[2]:
			if Time.get_ticks_usec() > bitis: await ara()
			if q[1].tek and q[2] > 0: continue # yalnızca kavşaktan çıkan kol
			var t: Vector2 = -q[0]
			var sag := Vector2(-t.y, t.x)
			var en: float = q[1].en
			var dur: Vector2 = m + q[0] * (gen / 2.0 + 3.0)
			isik.append({"p": dur, "yon": t, "en": en, "ofs": ofs, "grup": 1 if absf(sin((q[0] as Vector2).angle() - eks)) > 0.7 else 0, "direk": dur + sag * (en / 2.0 + 0.7)})
			var b0 := 0.1 if not q[1].tek else -en / 2.0 + 0.2
			_serit(ci, PackedVector2Array([dur + sag * b0, dur + sag * (en / 2.0 - 0.15)]), 0.4)
	for yo: Dictionary in yollar:
		if Time.get_ticks_usec() > bitis: await ara()
		if not yo.tur in TRAFIK: continue
		for k in yo.p.size() - 1:
			if Time.get_ticks_usec() > bitis: await ara()
			var p := (yo.p[k] + yo.p[k + 1]) / 2.0 as Vector2
			if yo.p[k].distance_to(yo.p[k + 1]) < 32.0 or absf(p.x - i * 600.0) > 290.0 or absf(p.y - j * 600.0) > 290.0: continue
			if koyulan.any(func(q: Vector2) -> bool: return q.distance_to(p) < 70.0) or eds.any(func(q: Dictionary) -> bool: return q.p.distance_to(p) < 330.0 and q.p.distance_to(p) > 0.1): continue
			var u := (yo.p[k + 1] - yo.p[k]).normalized() as Vector2
			for s: float in ([1.0] if yo.tek else [1.0, -1.0]): eds.append({"p": p, "yon": u * s, "en": yo.en, "limit": limit(yo.tur)})

func _ek(r: PackedVector2Array, b: bool) -> Vector2:
	var o := r[0]
	for p in r: o = o.max(p) if b else o.min(p)
	return o

func _tabela(Y: Yigin, t: Array, ad: String, yuk: float, en: float) -> void:
	var n: int = Malzeme.m.tabela_ad.find(ad)
	if n < 0: return
	var u0 := Vector2((n % 2) * 0.5, (n / 2) * 102.0 / 2754.0)
	var u1 := u0 + Vector2(0.5, 102.0 / 2754.0)
	var o: Vector3 = t[1] + t[2] * (t[4] * 0.5) + t[3] * 0.14 + Vector3(0, yuk, 0)
	var x: Vector3 = t[2] * (en * 0.5)
	var h := Vector3(0, en * 0.1, 0)
	# dışarıdan bakınca yazı soldan sağa: duvar yönü dışa göre sağa akar
	Y.dort(o - x - h, o + x - h, o + x + h, o - x + h, t[3], Color.WHITE, Vector2(u1.x, u1.y), Vector2(u0.x, u1.y), Vector2(u0.x, u0.y), Vector2(u1.x, u0.y))

func _cati(Y: Yigin, es: Yigin, r: PackedVector2Array, h: float, b: Dictionary, cami: bool) -> void:
	var col := Color(KIREMIT[R.randi() % KIREMIT.size()])
	if b.cati != "": col = Color(b.cati).lightened(0.35)
	var gri := Color("#b7b2a8") if b.cati == "" else Color(b.cati)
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
				es.dort(o + P2[0] * cap, o + P2[1] * cap, o + P2[2] * cap, o + P2[3] * cap, nr, Color("#7d8a8f").darkened(0.16 if s % 2 else 0.0))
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
	var ok: bool = n <= 12 and (R.randf() < 0.9 and b.alan < 900.0 if b.bicim == "" else b.bicim != "flat")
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
		es.dort(A, B, pt, ps, Vector3.DOWN, Color("#4a3222") if _eski(b.m) else Color("#d8d2c4"))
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
func _agzi(p: Vector2, yo: Dictionary = {}, yar := 3.5) -> bool: # kesişen sokağın ağzını kapatır mı
	for w: Dictionary in yollar_i.yakin(p, 8.0):
		if w.yol.yaya or w.yol.no == yo.get("no", -1) or (yo.has("ad") and yo.ad != "" and w.yol.ad == yo.ad): continue
		if Geometry2D.get_closest_point_to_segment(p, w.a, w.b).distance_to(p) < minf(w.yol.en / 2.0, yar) + 0.3: return true
	return false
func _dik(p: Vector2, r: float) -> void: direk.ekle({"no": _sira(), "p": p, "r": r}, p, p)

var bakir := Yigin.new()
var _esm := {} # küçük gerçek eşyalar: ad -> [dönüşümler, renkler]
func _es(ad: String, p: Vector3, a: float, s := 1.0, col := Color.WHITE) -> void:
	if not _esm.has(ad): _esm[ad] = [[], []]
	_esm[ad][0].append(Transform3D(Basis(Vector3.UP, a).scaled_local(Vector3.ONE * s), p)); _esm[ad][1].append(col)
func _esyalar() -> void:
	var K := {"agac": [[], []], "agac2": [[], []], "cinar": [[], []], "ulu": [[], []], "fistik": [[], []], "lamba": [[], []], "isik": [[], []], "trafik": [[], []], "trafik_i": [[], []], "eds": [[], []], "bank": [[], []], "oto": [[], []]}
	var koy := func(ad: String, p: Vector2, a: float, s: float, col := Color.WHITE, egik := false) -> void:
		var bz := Basis(Vector3.UP, a)
		if egik:
			var n := nor(p)
			var f := Vector3(sin(a), 0, cos(a)); f = (f - n * f.dot(n)).normalized()
			bz = Basis(n.cross(f), n, f)
		K[ad][0].append(Transform3D(bz.scaled_local(Vector3.ONE * s), ust(p))); K[ad][1].append(col)
	_agac.sort_custom(func(a: Array, b: Array) -> bool: return [int(a[2]), a[1]] > [int(b[2]), b[1]])
	R.seed = 77 + i * 1000 + j
	for z: Dictionary in isik:
		if Time.get_ticks_usec() > bitis: await ara()
		for ad: String in ["trafik", "trafik_i"]: koy.call(ad, z.direk, atan2(-z.yon.x, -z.yon.y), 1.0, Color(z.ofs, z.grup, 0.0))
		if not _agzi(z.direk): _dik(z.direk, 0.15)
	for z: Dictionary in eds:
		if Time.get_ticks_usec() > bitis: await ara()
		var q: Vector2 = z.p + Vector2(-z.yon.y, z.yon.x) * (z.en / 2.0 + 0.8)
		if _icinde(q) or _agzi(q): continue
		koy.call("eds", q, atan2(-z.yon.x, -z.yon.y), 1.0); _dik(q, 0.15); etiket.append([ust(q, 2.75) - Vector3(z.yon.x, 0, z.yon.y) * 0.08, str(z.limit), atan2(-z.yon.x, -z.yon.y)])
	var ce := c.xz(Unye.CINAR[0], Unye.CINAR[1]); var tasi := Yigin.new(); var kablo := Yigin.new(); var rk2 := Yigin.new(); var rogar := []
	if absf(ce.x - i * 600.0) < 300.0 and absf(ce.y - j * 600.0) < 300.0: koy.call("ulu", ce, 0.7, 1.0); Unye.cinar_dibi(self, ce, tasi); await _koy(tasi, Malzeme.m.esya, true)
	for a: Array in _agac:
		if Time.get_ticks_usec() > bitis: await ara()
		var p: Vector2 = a[0]
		if p.distance_to(ce) < 15.0: continue
		if Unye.bolge(c, Unye.CAMLIK, p):
			if not _suda(p) and _bos(p, 1.2, 0.5): koy.call("fistik", p, R.randf() * TAU, clampf(a[1] / 13.0, 0.75, 1.3)); _dik(p, 0.35)
			continue
		if _suda(p): continue
		var buyuk: bool = a[2] or a[1] >= 17.0
		if not _bos(p, 2.2 if buyuk else 1.2, 0.5): continue
		if buyuk: koy.call("cinar", p, R.randf() * TAU, clampf((a[1] if a[1] > 0.0 else 18.0) / 17.0, 0.9, 1.6)); _dik(p, 0.95)
		else: koy.call("agac" if R.randf() < 0.6 else "agac2", p, R.randf() * TAU, clampf((a[1] if a[1] > 0.0 else 6.5) / 7.0, 0.6, 2.2), Color.WHITE * R.randf_range(0.85, 1.1)); _dik(p, 0.22)
	for m: PackedVector2Array in _meydan:
		if Time.get_ticks_usec() > bitis: await ara()
		var o := Vector2.ZERO
		for p in m: o += p / m.size()
		var t := m.duplicate(); t.append(m[0])
		for q: Array in _yuru(t, 23.0, 3.0): # meydanın çevresinde sokak lambaları, içe bakar
			var n := Vector2(-q[1].y, q[1].x)
			if not Geometry2D.is_point_in_polygon(q[0] + n * 2.0, m): n = -n
			var p: Vector2 = q[0] + n * 1.3
			if Geometry2D.is_point_in_polygon(p, m) and _bos(p, 0.6): koy.call("lamba", p, atan2(n.x, n.y), 1.0); koy.call("isik", p + n * 1.9, 0.0, 1.25, Color.WHITE, true); _dik(p, 0.12); lamba.append(ust(p + n * 1.75, 6.5))
		for q: Array in _yuru(t, 12.0, 6.0):
			if Time.get_ticks_usec() > bitis: await ara()
			var s := Vector2(-q[1].y, q[1].x)
			if not Geometry2D.is_point_in_polygon(q[0] + s * 2.2, m): s = -s
			if Geometry2D.is_point_in_polygon(q[0] + s * 2.2, m) and _bos(q[0] + s * 2.2, 1.0): koy.call("bank", q[0] + s * 2.2, atan2(s.x, s.y), 1.0); _dik(q[0] + s * 2.2, 0.6)
	for yo: Dictionary in yollar: # çarşının gölgelik ağaçları
		if Time.get_ticks_usec() > bitis: await ara()
		if yo.ad != Unye.CARSI: continue
		R.seed = yo.no; var s := 1.0
		for q: Array in _yuru(yo.p, 15.0, 7.0):
			if Time.get_ticks_usec() > bitis: await ara()
			s = -s; var p: Vector2 = q[0] + Vector2(-q[1].y, q[1].x) * s * (yo.en / 2.0 + 0.2)
			if _bos(p, 1.0, -9.0) and not _agzi(p, yo): koy.call("cinar", p, R.randf() * TAU, R.randf_range(0.42, 0.58)); _dik(p, 0.35)
	for o: Array in otopark:
		if Time.get_ticks_usec() > bitis: await ara()
		if o[1].is_empty(): continue
		R.seed = int(absf(o[0].x * 7.0 + o[0].y * 13.0))
		for z: Array in _park_yerleri(o[1]):
			if Time.get_ticks_usec() > bitis: await ara()
			if R.randf() > 0.45 or absf(z[0].x - i * 600.0) > 300.0 or absf(z[0].y - j * 600.0) > 300.0: continue
			var rk := ["#f2f2ef", "#c9ccce", "#8b9094", "#23262a", "#7d1a1e", "#24406e"]
			koy.call("oto", z[0], atan2(z[1].x, z[1].y), R.randf_range(0.96, 1.03), Color(rk[R.randi() % rk.size()]), true)
			for s: float in [-1.25, 0.0, 1.25]: _dik(z[0] + z[1] * s, 0.85)
	for e: Array in _esya:
		if Time.get_ticks_usec() > bitis: await ara()
		if _bos(e[0], 0.8): koy.call("bank", e[0], R.randf() * TAU, 1.0); _dik(e[0], 0.6)
	for yo: Dictionary in yollar:
		if Time.get_ticks_usec() > bitis: await ara()
		if yo.yaya or yo.tur in ["service", "motorway"]: continue
		R.seed = yo.no
		var s := 1.0; var tel := []; var lam := 0; var sokak: bool = yo.tur in ["residential", "living_street", "unclassified"]
		for q: Array in _yuru(yo.p, 27.0, 9.0):
			if Time.get_ticks_usec() > bitis: await ara()
			s = -s
			var n: Vector2 = Vector2(-q[1].y, q[1].x) * s
			var p: Vector2 = q[0] + n * (yo.en / 2.0 + 0.55)
			lam += 1
			if yo.en > 4.5 and lam % 2 == 0: # rögar kapağı
				var rg: Vector2 = q[0] - n * 0.9 + q[1] * 5.0
				if Geometry2D.get_closest_point_to_segment(rg, q[0], q[0] + q[1] * 6.0).distance_to(rg) < 1.2: rogar.append(rg)
			if lam % 3 == 1 and yo.tur != "trunk": # çöp kovası
				var ck: Vector2 = p + q[1] * 1.6
				if _bos(ck, 0.6, 0.3): _es("cop", ust(ck, 0.14), R.randf() * TAU, 1.0, Color.WHITE * R.randf_range(0.7, 1.0)); _dik(ck, 0.33)
			if sokak and _bos(p, 0.5, 0.3): # sokağın üstünden sarkan kablolar
				var tp := ust(p, 6.35)
				if tel and tel[-1].distance_to(tp) < 40.0:
					for tk_ in 2:
						var ta_: Vector3 = tel[-1] + Vector3(0, -0.25 * tk_, 0); var tb_ := tp + Vector3(0, -0.25 * tk_, 0); var on := ta_
						for w in range(1, 9):
							var t_ := w / 8.0; var yn := ta_.lerp(tb_, t_) - Vector3(0, 4.0 * t_ * (1.0 - t_) * (0.55 + 0.2 * tk_), 0)
							kablo.dort(on, yn, yn + Vector3(0, 0.025, 0), on + Vector3(0, 0.025, 0), Vector3(q[1].y, 0, -q[1].x), Color("#1b1c1e")); kablo.dort(on, yn, yn + Vector3(0, 0.025, 0), on + Vector3(0, 0.025, 0), Vector3(-q[1].y, 0, q[1].x), Color("#1b1c1e")); on = yn
				tel.append(tp)
			if _bos(p, 0.5, 0.3): koy.call("lamba", p, atan2(-n.x, -n.y), 1.0); koy.call("isik", p - n * 1.9, 0.0, 1.0, Color.WHITE, true); _dik(p, 0.12); lamba.append(ust(p - n * 1.75, 6.5))
		if not yo.tur in ["residential", "living_street", "unclassified", "tertiary"] or yo.en < 6.0: continue
		var renk := ["#f2f2ef", "#c9ccce", "#8b9094", "#23262a", "#7d1a1e", "#24406e", "#e9e6da", "#4f5a4d", "#b9a67f"]
		for q: Array in _yuru(yo.p, 5.6, 9.0):
			if Time.get_ticks_usec() > bitis: await ara()
			if R.randf() > 0.34: continue
			var n: Vector2 = Vector2(-q[1].y, q[1].x)
			var p: Vector2 = q[0] + n * (yo.en / 2.0 - 0.75)
			var uygun := absf(p.x - i * 600.0) < 300.0 and absf(p.y - j * 600.0) < 300.0
			for w: Dictionary in yollar_i.yakin(p, 14.0): # kavşağa park etme
				if Time.get_ticks_usec() > bitis: await ara()
				if w.yol != yo and not w.yol.yaya and p.distance_to(Geometry2D.get_closest_point_to_segment(p, w.a, w.b)) < w.yol.en / 2.0 + 5.0: uygun = false
			for d: Dictionary in direk.yakin(p, 3.0):
				if Time.get_ticks_usec() > bitis: await ara()
				if d.p.distance_to(p) < 2.0 + d.r: uygun = false
			if not uygun: continue
			koy.call("oto", p, atan2(q[1].x, q[1].y), R.randf_range(0.96, 1.03), Color(renk[R.randi() % renk.size()]), true)
			for o: float in [-1.25, 0.0, 1.25]: _dik(p + q[1] * o, 0.85)
	for f: Array in [["agac", 0.0, true], ["agac2", 0.0, true], ["cinar", 0.0, true], ["ulu", 0.0, true], ["fistik", 0.0, true], ["lamba", 260.0, true], ["bank", 120.0, false], ["isik", 230.0, false], ["trafik", 230.0, true], ["trafik_i", 260.0, false], ["eds", 200.0, true]]: await _bol(Malzeme.m[f[0]], K[f[0]], f[1], f[2])
	for rg: Vector2 in rogar:
		if Time.get_ticks_usec() > bitis: await ara()
		var o := ust(rg, 0.045); var nn := nor(rg)
		for a in 12: rk2.ucgen(o, o + Vector3(cos(TAU * a / 12), 0, sin(TAU * a / 12)) * 0.34, o + Vector3(cos(TAU * (a + 1) / 12), 0, sin(TAU * (a + 1) / 12)) * 0.34, nn, Color.WHITE, Vector2(0.5, 0.5), Vector2(0.5 + cos(TAU * a / 12) * 0.48, 0.5 + sin(TAU * a / 12) * 0.48), Vector2(0.5 + cos(TAU * (a + 1) / 12) * 0.48, 0.5 + sin(TAU * (a + 1) / 12) * 0.48))
	await _koy(rk2, Malzeme.m.rogar, false, 60.0); await _koy(kablo, Malzeme.m.esya, false, 120.0)
	for m: PackedVector2Array in _meydan: # meydan kenarında çiçeklikler
		if Time.get_ticks_usec() > bitis: await ara()
		var mo := Vector2.ZERO
		for p in m: mo += p / m.size()
		for p in m:
			if Time.get_ticks_usec() > bitis: await ara()
			var z := p.move_toward(mo, 3.0)
			if _bos(z, 1.2): _es("saksi2", ust(z, 0.1), (mo - z).angle(), 1.3); _dik(z, 0.7)
	for ad: String in _esm: await _bol(Malzeme.m.es[ad], _esm[ad], {"klima": 60.0, "ortulu": 160.0, "fener": 160.0}.get(ad, 70.0), ad in ["ortulu", "fener", "masa", "cop"])
	var gr := [[[], []], [[], []], [[], []], [[], []]]; var tk := [] # park etmiş arabalar karışık modelde
	for a in K.oto[0].size():
		if Time.get_ticks_usec() > bitis: await ara()
		var t: Transform3D = K.oto[0][a]
		var kv := Vector2(t.origin.x, t.origin.z); var ke := Vector2(t.basis.z.x, t.basis.z.z).normalized()
		if yollar_i.yakin(kv, 11.0).any(func(s: Dictionary) -> bool: return not s.yol.yaya and absf((s.b - s.a).normalized().dot(ke)) < 0.85 and Geometry2D.get_closest_point_to_segment(kv, s.a, s.b).distance_to(kv) < 9.0): continue # kavşak ağzına park edilmez
		if int(absf(t.origin.x * 7.0 + t.origin.z * 11.0)) % 23 == 0: await _bol(Malzeme.m.es.ortulu, [[t], [Color.WHITE]], 160.0, true); continue # örtülü araba
		var u: int = [0, 1, 0, 1, 2, 0, 1, 3][int(absf(t.origin.x * 3.0 + t.origin.z * 5.0)) % 8]; var o: float = ArabaModel.ARAC[u].get("teker", 1.0)
		gr[u][0].append(t); gr[u][1].append(K.oto[1][a]); park.append([Vector2(t.origin.x, t.origin.z), atan2(t.basis.z.x, t.basis.z.z), u, K.oto[1][a]])
		for w: Vector3 in Araba.TEKER: tk.append(t * Transform3D(Basis().scaled(Vector3.ONE * o), Vector3(w.x, 0.31 * o, w.z)))
	for u in 4: await _bol(Malzeme.m.park[u][0], gr[u], 220.0, true); await _bol(Malzeme.m.park[u][1], [gr[u][0], []], 220.0, false)
	await _bol(Malzeme.m.park_teker, [tk, []], 110.0, false)

func _koy(Y: Yigin, mat: Material, golge: bool, menzil := 0.0, teget := false) -> void: # 200 m'lik hücreler
	var h := {}
	for a in range(0, Y.v.size(), 3):
		if Time.get_ticks_usec() > bitis: await ara()
		var q := Vector2i(floori(Y.v[a].x / 200.0), floori(Y.v[a].z / 200.0))
		var z: Yigin = h.get(q)
		if z == null: z = Yigin.new(); z.iki = Y.iki; h[q] = z
		for b in 3:
			if Time.get_ticks_usec() > bitis: await ara()
			z.v.append(Y.v[a + b]); z.n.append(Y.n[a + b]); z.c.append(Y.c[a + b]); z.u.append(Y.u[a + b])
			if Y.iki: z.u2.append(Y.u2[a + b])
	for z: Yigin in h.values():
		if Time.get_ticks_usec() > bitis: await ara()
		var me := ArrayMesh.new()
		if teget: z.tangentli(me, mat)
		else: z.ekle(me, mat)
		parca.append([me, menzil, golge])

func _bol(me: Mesh, k: Array, menzil: float, golge: bool) -> void: # 150 m'lik öbekler: görünmeyen çizilmez
	var h := {}
	for a in k[0].size():
		if Time.get_ticks_usec() > bitis: await ara()
		var o: Vector3 = k[0][a].origin
		var q := Vector2i(floori(o.x / 150.0), floori(o.z / 150.0))
		if not h.has(q): h[q] = []
		h[q].append(a)
	for q: Vector2i in h:
		if Time.get_ticks_usec() > bitis: await ara()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = not k[1].is_empty(); mm.mesh = me; mm.instance_count = h[q].size()
		for a in h[q].size():
			if Time.get_ticks_usec() > bitis: await ara()
			mm.set_instance_transform(a, k[0][h[q][a]])
			if mm.use_colors: mm.set_instance_color(a, k[1][h[q][a]])
		coklu.append([mm, menzil, golge])

func kur(el: Array) -> void:
	await oku(el)
	for yo: Dictionary in yollar:
		if Time.get_ticks_usec() > bitis: await ara()
		for k in yo.p.size() - 1: yollar_i.ekle({"no": _sira(), "a": yo.p[k], "b": yo.p[k + 1], "yol": yo}, yo.p[k], yo.p[k + 1])
	await _zemin(); await _sahalar(); await _binalar(); await _esyalar()
