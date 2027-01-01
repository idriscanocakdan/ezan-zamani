class_name Unye
# Ünye'ye özgü yerler. Yerler Overture/OpenStreetMap kaydından, görünüş belediye fotoğraflarına bakılarak elle modellendi.
const TASCAMI := [41.1314, 37.2856] # Saray Camii: alçak, kare, kesme taş, kiremit çatılı
const KILISE := [41.13525, 37.2878] # Yalı Kilisesi: kesme taş, kiremit çatılı
const CINAR := [41.1314225, 37.2859453] # 30 m boyunda, gövde çevresi 9 m
const ANIT := [41.1312079, 37.2864683]
const ISKELE := [[41.131379, 37.287673, 41.131805, 37.289373, 7.0], [41.130230, 37.288432, 41.130331, 37.288650, 5.5]] # kara ucu, deniz ucu, en
const CAMLIK := [[41.1310, 37.2871, 55.0], [41.1395, 37.2925, 260.0]] # meydan ve Çamlık'ın fıstık çamları
const SANAYI := [41.11749, 37.26539]
const KURUM := [["Hükümet Konağı", 41.13107, 37.28556], ["Belediye", 41.13045, 37.28697], ["Adliye", 41.12302, 37.28819], ["Vergi Dairesi", 41.12556, 37.29064],
	["Noter", 41.12982, 37.28693], ["Postane", 41.12819, 37.28782], ["Emniyet", 41.12936, 37.28739], ["Kütüphane", 41.12837, 37.28782], ["Jandarma", 41.11864, 37.30403],
	["İtfaiye", 41.11622, 37.30999], ["Otogar", 41.11595, 37.31017], ["Halk Eğitim", 41.12971, 37.28645], ["SGK", 41.12489, 37.28121], ["Müze", 41.13068, 37.28339],
	["Kültür Merkezi", 41.13525, 37.2878], ["Sanayi Sitesi", 41.11749, 37.26539], ["Hamam", 41.1303, 37.2859]]

const CIKAR := [] # sahibi istemediği için tabelası kaldırılan dükkânlar: [enlem, boylam, "Eczane"]
static func cikti(c: Cografya, p: Vector2, tur: String) -> bool:
	for z: Array in CIKAR:
		if z[2] == tur and c.xz(z[0], z[1]).distance_to(p) < 20.0: return true
	return false
const CARSI := "Orta Çarşı Caddesi" # krem cephe, beyaz silme, bordo tente, kahverengi tabela bandı
const ARASTA := "Kazancılar Caddesi" # bakırcıların koyu ahşap çatkılı sokağı
static func carsi_mi(ad: String) -> int: return 1 if ad == CARSI else (2 if ad == ARASTA else 0)
const KAP := [[[0.0, 0.0], [0.11, 0.0], [0.135, 0.05], [0.135, 0.13], [0.15, 0.15], [0.125, 0.14]], # kazan, güğüm, sini, ibrik
	[[0.0, 0.0], [0.07, 0.0], [0.10, 0.07], [0.085, 0.16], [0.045, 0.22], [0.05, 0.27], [0.06, 0.28]],
	[[0.0, 0.05], [0.13, 0.05], [0.155, 0.07], [0.16, 0.065]], [[0.0, 0.0], [0.05, 0.0], [0.075, 0.05], [0.06, 0.12], [0.03, 0.17], [0.04, 0.20], [0.0, 0.23]],
	[[0.0, 0.0], [0.11, 0.0], [0.115, 0.02], [0.05, 0.05], [0.045, 0.09], [0.10, 0.13], [0.135, 0.20], [0.14, 0.34], [0.12, 0.39], [0.06, 0.42], [0.055, 0.50], [0.075, 0.51], [0.075, 0.525], [0.05, 0.53], [0.085, 0.58], [0.08, 0.64], [0.03, 0.68], [0.0, 0.70]]] # sonuncusu: demliğiyle semaver
static func semaver(Y: Yigin, o: Vector3, X: Vector3, N: Vector3) -> void:
	kap(Y, o, 4, 1.0)
	Malzeme._silindir(Y, o + N * 0.13 + Vector3(0, 0.17, 0), o + N * 0.21 + Vector3(0, 0.155, 0), 0.014, 0.011, Color.WHITE, 6); Malzeme._silindir(Y, o + N * 0.18 + Vector3(0, 0.15, 0), o + N * 0.18 + Vector3(0, 0.205, 0), 0.007, 0.007, Color.WHITE, 5)
	for s: float in [-1.0, 1.0]:
		var q := [o + X * 0.135 * s + Vector3(0, 0.34, 0), o + X * 0.20 * s + Vector3(0, 0.33, 0), o + X * 0.20 * s + Vector3(0, 0.24, 0), o + X * 0.138 * s + Vector3(0, 0.23, 0)]
		for i in 3: Malzeme._silindir(Y, q[i], q[i + 1], 0.011, 0.011, Color.WHITE, 5)
static func kap(Y: Yigin, o: Vector3, t: int, s: float) -> void: # çevrilerek yapılan bakır kap
	var q: Array = KAP[t]
	for i in q.size() - 1:
		var sn := 18 if t == 4 else 12
		for a in sn:
			var e := Vector3(cos(TAU * a / sn), 0, sin(TAU * a / sn)); var f := Vector3(cos(TAU * (a + 1) / sn), 0, sin(TAU * (a + 1) / sn))
			var n: Vector3 = (e + f).normalized() * (q[i + 1][1] - q[i][1]) - Vector3.UP * (q[i + 1][0] - q[i][0])
			if n.length() < 0.0001: continue
			if t == 2 and i < 2: n = Vector3.UP
			var b := Y.v.size(); var dy: float = q[i + 1][1] - q[i][1]; var dr: float = q[i + 1][0] - q[i][0]
			Y.dort(o + (e * q[i][0] + Vector3.UP * q[i][1]) * s, o + (e * q[i + 1][0] + Vector3.UP * q[i + 1][1]) * s, o + (f * q[i + 1][0] + Vector3.UP * q[i + 1][1]) * s, o + (f * q[i][0] + Vector3.UP * q[i][1]) * s, n.normalized())
			if t != 2: for z in range(b, Y.v.size()): # yuvarlak dursun
				var w := Y.v[z] - o; var y := Vector3(w.x, 0, w.z); if y.length() > 0.001: Y.n[z] = (y.normalized() * dy - Vector3.UP * dr).normalized()
static func carsi_cephe(k: Karo, es: Yigin, ba: Yigin, de: Yigin, ne: int, A: Vector3, X: Vector3, N: Vector3, l: float, boy: float, kat: int, no: int) -> void:
	var n := maxi(1, floori(l / 2.9)); var gen := l / n; var M := A + X * (l / 2.0)
	var beyaz := Color("#f4f1e8"); var ahsap := Color("#4a2a1c"); var bant := Color("#8a4a22") if ne == 1 else Color("#5b3020")
	# dükkân katı: tabela bandı, sütunlar, eşik
	es.kutu(M + N * 0.10 + Vector3(0, 3.12, 0), X, N, Vector3(l, 0.62, 0.2), bant, true)
	es.kutu(M + N * 0.08 + Vector3(0, 0.12, 0), X, N, Vector3(l, 0.26, 0.16), Color("#3c3a38"))
	for g in n + 1: es.kutu(A + X * clampf(gen * g, 0.13, l - 0.13) + N * 0.09 + Vector3(0, 1.45, 0), X, N, Vector3(0.24, 2.75, 0.18), bant if ne == 1 else ahsap)
	if ne == 1:
		for f in range(1, kat + 1): # kat silmeleri ve saçak kornişi
			var h := minf(3.5 + (f - 1) * 3.0, boy - 0.2)
			es.kutu(M + N * 0.09 + Vector3(0, h, 0), X, N, Vector3(l, 0.14, 0.18), beyaz, true); es.kutu(M + N * 0.05 + Vector3(0, h - 0.16, 0), X, N, Vector3(l, 0.10, 0.10), beyaz, true)
		es.kutu(M + N * 0.2 + Vector3(0, boy - 0.12, 0), X, N, Vector3(l, 0.2, 0.42), beyaz, true)
		for s: float in [0.16, l - 0.16]: es.kutu(A + X * s + N * 0.05 + Vector3(0, (boy + 3.5) / 2.0, 0), X, N, Vector3(0.3, boy - 3.6, 0.1), beyaz)
		# boydan boya bordo tente
		var t0 := M + N * 0.2 + Vector3(0, 2.82, 0); var x := X * (l / 2.0 - 0.1); var u := N * 1.45 + Vector3(0, -0.5, 0); var kol := Color(["#8e1626", "#9c1c2c", "#861322"][no % 3])
		ba.dort(t0 - x, t0 + x, t0 + x + u, t0 - x + u, (N * 0.35 + Vector3.UP).normalized(), kol); ba.dort(t0 - x, t0 + x, t0 + x + u, t0 - x + u, -(N * 0.35 + Vector3.UP).normalized(), kol.darkened(0.4))
		ba.dort(t0 - x + u, t0 + x + u, t0 + x + u - Vector3(0, 0.24, 0), t0 - x + u - Vector3(0, 0.24, 0), N, kol.lightened(0.08))
		for s: float in [-1.0, 1.0]: ba.ucgen(t0 + x * s, t0 + x * s + u, t0 + x * s + Vector3(0, -0.5, 0), X * s, kol.darkened(0.2))
	else:
		for f in range(1, kat + 1): es.kutu(M + N * 0.06 + Vector3(0, minf(3.5 + (f - 1) * 3.0, boy - 0.15), 0), X, N, Vector3(l, 0.2, 0.12), ahsap, true)
		for g in n + 1: es.kutu(A + X * clampf(gen * g, 0.09, l - 0.09) + N * 0.06 + Vector3(0, (boy + 3.5) / 2.0, 0), X, N, Vector3(0.17, boy - 3.5, 0.12), ahsap)
		es.kutu(M + N * 0.35 + Vector3(0, boy, 0), X, N, Vector3(l + 0.5, 0.14, 0.8), ahsap, true)
	# dükkân önü: askılık, kasa, bakır kap
	var R := RandomNumberGenerator.new(); R.seed = no * 31 + int(l * 10.0)
	for g in n:
		if R.randf() < 0.45: continue
		var o := A + X * (gen * (g + 0.5)) + N * 0.75; var q := Vector2(o.x, o.z); o.y = k.y(q)
		if k._agzi(q, {}, 1.7): continue # araba buradan geçer
		var ac := atan2(N.x, N.z); var tur := R.randf()
		if ne == 1 and tur < 0.34: # çay ocağı masası
			k._es("masa", o + N * 0.5, ac, 0.95)
			if R.randf() < 0.6: semaver(k.bakir, o + N * 0.5 + X * 0.05 + Vector3(0, Malzeme.m.es.masa.get_aabb().end.y * 0.95, 0), X, N)
			for z: float in [-0.72, 0.72]: k._es("tabure" if tur < 0.17 else "sandalye", o + N * 0.5 + X * z, ac + PI / 2.0 * signf(z) * (-1.0 if tur >= 0.17 else 1.0) + R.randf_range(-0.3, 0.3))
			k._dik(Vector2(o.x + N.x * 0.5, o.z + N.z * 0.5), 0.45)
		elif ne == 2 or tur < 0.5: # tezgâh
			de.kutu(o + Vector3(0, 0.3, 0), X, N, Vector3(1.3, 0.6, 0.6), Color("#6b4630"))
			if ne == 2: for a in 5: kap(k.bakir, o + X * (-0.5 + a * 0.25) + N * R.randf_range(-0.12, 0.12) + Vector3(0, 0.6, 0), R.randi() % 4, R.randf_range(0.85, 1.25))
			else: k._es("kasa", o + Vector3(0, 0.6, 0), ac + 0.1, 0.9)
			if ne == 2 and R.randf() < 0.6: kap(k.bakir, o + X * 0.95 + Vector3(0, 0.02, 0), 0, 2.4)
		elif tur < 0.6: k._es("kasa", o, ac + R.randf_range(-0.3, 0.3)); k._es("kasa", o + Vector3(0, 0.33, 0), ac + R.randf_range(-0.3, 0.3)); k._dik(Vector2(o.x, o.z), 0.4)
		elif tur < 0.72: k._es("saksi", o, ac); k._dik(Vector2(o.x, o.z), 0.4)
		else: # giysi askılığı
			Malzeme._silindir(de, o - X * 0.6 + Vector3(0, 1.5, 0), o + X * 0.6 + Vector3(0, 1.5, 0), 0.018, 0.018, Color("#b9bec2"), 5)
			for s: float in [-0.6, 0.6]: Malzeme._silindir(de, o + X * s, o + X * s + Vector3(0, 1.5, 0), 0.018, 0.018, Color("#b9bec2"), 5)
			for a in 9: de.kutu(o + X * (-0.5 + a * 0.125) + Vector3(0, 1.08 - 0.06 * (a % 3), 0), X, N, Vector3(0.05, 0.72, 0.42), Color(["#22324f", "#b6372f", "#e9e4d8", "#2f6b4a", "#1c1c1f", "#c98f3a", "#7a3b5d"][R.randi() % 7]), true)
static func arasta_lamba(k: Karo, es: Yigin) -> void: # sokağın üstündeki demir kemerler ve fenerler
	for yo: Dictionary in k.yollar:
		if yo.ad != ARASTA: continue
		for q: Array in k._yuru(yo.p, 16.0, 8.0):
			var n := Vector2(-q[1].y, q[1].x); var w: float = yo.en / 2.0 + 0.9; var son := Vector3.INF
			for a in 9:
				var u := -1.0 + a / 4.0; var z: Vector2 = q[0] + n * (w * u); var v := Vector3(z.x, k.y(q[0]) + 4.1 + 0.6 * (1.0 - u * u), z.y)
				if son != Vector3.INF: Malzeme._silindir(es, son, v, 0.025, 0.025, Color("#1c1a19"), 5)
				son = v
			var o := Vector3(q[0].x, k.y(q[0]) + 4.25, q[0].y); es.kutu(o, Vector3.RIGHT, Vector3.BACK, Vector3(0.24, 0.36, 0.24), Color("#e8d9a8"), true); es.kutu(o + Vector3(0, 0.23, 0), Vector3.RIGHT, Vector3.BACK, Vector3(0.34, 0.08, 0.34), Color("#1c1a19"), true)
static func bolge(c: Cografya, l: Array, p: Vector2) -> bool:
	return l.any(func(z: Array) -> bool: return c.xz(z[0], z[1]).distance_to(p) < z[2])

static func iskele(k: Karo, es: Yigin) -> void:
	var tahta := [Color("#8a6f52"), Color("#7d644a"), Color("#927859")]
	for z: Array in ISKELE:
		var a := k.c.xz(z[0], z[1]); var b := k.c.xz(z[2], z[3]); var m := (a + b) / 2.0
		if absf(m.x - k.i * 600.0) > 300.0 or absf(m.y - k.j * 600.0) > 300.0: continue
		var l := a.distance_to(b); var d := (b - a) / l; var n := Vector2(-d.y, d.x)
		var X := Vector3(d.x, 0, d.y); var N := Vector3(n.x, 0, n.y); var w: float = z[4]; var h := 1.9
		var at := func(t: float, s: float, yk: float) -> Vector3: var q := a + d * t + n * s; return Vector3(q.x, yk, q.y)
		es.kutu(at.call(l / 2, 0.0, h - 0.28), X, N, Vector3(l, 0.34, w - 0.3), Color("#6b6257"), true)
		for t in int(l / 0.9): es.kutu(at.call(t * 0.9 + 0.45, 0.0, h - 0.04), X, N, Vector3(0.86, 0.1, w), tahta[t % 3])
		for t in 4: # araç girmesin diye dubalar
			var db: Vector3 = at.call(1.2, (t - 1.5) * w * 0.25, h); Malzeme._silindir(es, db, db + Vector3(0, 0.95, 0), 0.11, 0.10, Color("#c8322b"), 10); es.kutu(db + Vector3(0, 0.72, 0), X, N, Vector3(0.23, 0.12, 0.23), Color.WHITE); k._dik(Vector2(db.x, db.z), 0.16)
		for t in int(l / 6.0) + 1: # kazıklar
			for s: float in [-0.42, 0.42]: Malzeme._silindir(es, at.call(t * 6.0, w * s, -3.5), at.call(t * 6.0, w * s, h - 0.3), 0.26, 0.26, Color("#4d463d"), 8)
		for s: float in [-0.5, 0.5]: # korkuluk
			for yk: float in [0.45, 0.75, 1.05]: es.kutu(at.call(l / 2, (w - 0.2) * s, h + yk), X, N, Vector3(l, 0.05, 0.06), Color("#2c3136"), true)
			for t in int(l / 2.0) + 1: es.kutu(at.call(t * 2.0, (w - 0.2) * s, h + 0.52), X, N, Vector3(0.07, 1.06, 0.07), Color("#2c3136"))
		for t in int(l / 17.0): # çift kollu fenerler
			var o: Vector3 = at.call(t * 17.0 + 9.0, (w - 0.5) * (0.5 if t % 2 else -0.5), h)
			Malzeme._silindir(es, o, o + Vector3(0, 3.6, 0), 0.08, 0.05, Color("#23272b"), 7)
			es.kutu(o + Vector3(0, 3.45, 0), X, N, Vector3(0.9, 0.05, 0.05), Color("#23272b"), true)
			for s: float in [-0.42, 0.42]: es.kutu(o + X * s + Vector3(0, 3.66, 0), X, N, Vector3(0.24, 0.36, 0.24), Color("#f3ead0"), true)

static func anit(k: Karo, es: Yigin) -> void: # anıtın heykelini taklit etmiyoruz: basamaklı taş kaide
	var p := k.c.xz(ANIT[0], ANIT[1])
	if absf(p.x - k.i * 600.0) > 300.0 or absf(p.y - k.j * 600.0) > 300.0: return
	var o := k.ust(p); var X := Vector3(0.94, 0, 0.34); var Z := Vector3(-0.34, 0, 0.94)
	for a in 3: es.kutu(o + Vector3(0, 0.1 + a * 0.18, 0), X, Z, Vector3(6.2 - a * 0.9, 0.2, 6.2 - a * 0.9), Color("#c9c2b2"))
	es.kutu(o + Vector3(0, 1.9, 0), X, Z, Vector3(2.3, 2.9, 2.3), Color("#d8d1c0")); es.kutu(o + Vector3(0, 3.45, 0), X, Z, Vector3(2.7, 0.22, 2.7), Color("#c0b8a6"), true)
	k._dik(p, 3.1)

static func cinar_dibi(k: Karo, p: Vector2, es: Yigin) -> void: # ağacı çeviren alçak taş oturma
	for a in 20:
		var t := TAU * a / 20.0; var q := p + Vector2(cos(t), sin(t)) * 4.2
		es.kutu(k.ust(q, 0.22), Vector3(-sin(t), 0, cos(t)), Vector3(cos(t), 0, sin(t)), Vector3(1.36, 0.5, 0.5), Color("#b9b1a0"))
	k._dik(p, 4.5)
