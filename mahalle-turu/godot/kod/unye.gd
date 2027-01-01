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
