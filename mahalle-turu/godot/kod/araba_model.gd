class_name ArabaModel
# Markasız, köşeli 90'lar sedanı. Kesitler boyunca örülür, ön taraf +z.
# z, alt yarı en, omuz yarı en, üst yarı en, alt y, omuz y, üst y
const KESIT := [
	[-2.16, 0.74, 0.76, 0.66, 0.42, 0.66, 0.86], [-2.08, 0.80, 0.82, 0.74, 0.34, 0.68, 0.94], [-1.60, 0.82, 0.845, 0.77, 0.27, 0.70, 0.965],
	[-0.95, 0.82, 0.85, 0.78, 0.25, 0.70, 0.96], [0.0, 0.82, 0.85, 0.785, 0.25, 0.70, 0.945], [0.85, 0.82, 0.85, 0.78, 0.25, 0.69, 0.93],
	[1.45, 0.82, 0.845, 0.76, 0.27, 0.68, 0.875], [1.98, 0.80, 0.815, 0.72, 0.32, 0.64, 0.80], [2.12, 0.74, 0.755, 0.66, 0.40, 0.60, 0.72]]

const ARAC := [
	{"ad": "Sedan"},
	{"ad": "Hatchback", "ab": -0.55, "at": -0.72, "yuk": 1.06, "kes": 0.40},
	{"ad": "Arazi aracı", "ab": -0.66, "at": -0.95, "yuk": 1.12, "kalk": 0.17, "teker": 1.2},
	{"ad": "Minibüs", "ab": -0.70, "at": -1.05, "ob": 0.85, "ot": 1.05, "yuk": 1.95, "kalk": 0.08, "teker": 1.05},
	{"ad": "Spor", "ab": -0.52, "at": 0.10, "ob": -0.05, "ot": -0.12, "yuk": 0.78, "kalk": -0.05, "gen": 1.06, "teker": 1.06}]

# Ortak gövdeyi modele göre şekillendirir: kabinin arkası ve önü kayar, tavan yükselir, gövde kalkar.
static func _sekil(y: Yigin, t: Dictionary, pay := 0.0) -> void:
	for i in y.v.size():
		var q := y.v[i]
		if q.y > 0.90 and absf(q.x) < 0.80 and q.z < 1.0 and q.z > -1.5:
			var k := clampf((q.y - 0.93) / 0.43, 0.0, 1.0)
			q.z += lerpf(t.get("ab", 0.0), t.get("at", 0.0), k) * clampf((-0.25 - q.z) / 0.72, 0.0, 1.0)
			q.z += lerpf(t.get("ob", 0.0), t.get("ot", 0.0), k) * clampf((q.z + 0.30) / 0.52, 0.0, 1.0)
			q.y = 0.93 + maxf(0.0, q.y - 0.93) * t.get("yuk", 1.0) + minf(0.0, q.y - 0.93)
		if t.has("kes") and q.z < -1.35: q.z = -1.35 + (q.z + 1.35) * (1.0 - t.kes)
		if t.has("kes") and q.z < -1.6: q.z -= pay
		q.x *= t.get("gen", 1.0); q.y += t.get("kalk", 0.0); y.v[i] = q
	for i in range(0, y.v.size(), 3):
		var n := (y.v[i + 1] - y.v[i]).cross(y.v[i + 2] - y.v[i])
		if n.length() < 1e-7: continue
		n = n.normalized(); var e := (y.n[i] + y.n[i + 1] + y.n[i + 2]); if n.dot(e) < 0.0: n = -n
		for j in 3: y.n[i + j] = n

static func _halka(k: Array) -> PackedVector3Array:
	var o := PackedVector3Array()
	var z: float = k[0]
	var sag := [Vector2(0, k[4]), Vector2(k[1] - 0.06, k[4]), Vector2(k[1], k[4] + 0.07), Vector2(k[2], k[5] - 0.05), Vector2(k[2], k[5] + 0.03), Vector2(k[3] + 0.03, k[6] - 0.05), Vector2(k[3] - 0.03, k[6]), Vector2(k[3] * 0.5, k[6] + 0.02), Vector2(0, k[6] + 0.027)]
	for p: Vector2 in sag: o.append(Vector3(p.x, p.y, z))
	for i in range(sag.size() - 2, 0, -1): o.append(Vector3(-sag[i].x, sag[i].y, z))
	return o

static func _or(y: Yigin, L: Array, col: Color, kapak := true) -> void:
	var m: int = L[0].size()
	for i in L.size() - 1:
		for j in m:
			var a: Vector3 = L[i][j]
			var b: Vector3 = L[i][(j + 1) % m]
			var c: Vector3 = L[i + 1][(j + 1) % m]
			var d: Vector3 = L[i + 1][j]
			var o := (L[i][0] + L[i][m / 2] + L[i + 1][0] + L[i + 1][m / 2]) as Vector3 / 4.0
			var nr := (c - a).cross(d - b).normalized()
			if nr.dot((a + b + c + d) / 4.0 - o) < 0.0: nr = -nr
			y.dort(a, b, c, d, nr, col)
	if kapak:
		for e: Array in [[L[0], Vector3.FORWARD], [L[-1], Vector3.BACK]]:
			for j in range(1, m - 1): y.ucgen(e[0][0], e[0][j], e[0][j + 1], e[1], col)

# Yakın yönlü komşu yüzeylerin normallerini yumuşatır, keskin kenar kalır.
static func yumusat(y: Yigin, esik := 0.72) -> void:
	var g := {}
	for i in y.v.size():
		var k := Vector3i((y.v[i] * 500.0).round())
		if not g.has(k): g[k] = []
		g[k].append(i)
	var yeni := y.n.duplicate()
	for k in g:
		for i: int in g[k]:
			var t := Vector3.ZERO
			for j: int in g[k]:
				if y.n[i].dot(y.n[j]) > esik: t += y.n[j]
			yeni[i] = t.normalized()
	y.n = yeni

static func yap(tur := 0) -> Array:
	var b := Yigin.new()
	var p := Yigin.new()
	var ak := Color.WHITE
	var cm := Yigin.new()
	var siyah := Color("#15171a")
	var cam := Color("#10181f")
	_or(b, KESIT.map(_halka), ak)
	# kabin: cam gövde, üstünde boyalı tavan ve direkler
	var kab := [[-1.42, 0.74, 0.93, 0.70, 0.95], [-0.98, 0.76, 0.93, 0.60, 1.36], [-0.3, 0.77, 0.93, 0.605, 1.395], [0.22, 0.77, 0.93, 0.595, 1.36], [0.95, 0.76, 0.91, 0.70, 0.93]]
	var L := kab.map(func(k: Array) -> PackedVector3Array: return PackedVector3Array([Vector3(k[1], k[2], k[0]), Vector3(k[3], k[4], k[0]), Vector3(0, k[4] + 0.02, k[0]), Vector3(-k[3], k[4], k[0]), Vector3(-k[1], k[2], k[0])]))
	_or(cm, L, cam)
	var tv := [[-1.04, 0.585, 1.355], [-0.98, 0.612, 1.385], [-0.3, 0.622, 1.42], [0.20, 0.612, 1.388], [0.27, 0.585, 1.355]]
	_or(b, tv.map(func(k: Array) -> PackedVector3Array: return PackedVector3Array([Vector3(k[1], k[2] - 0.035, k[0]), Vector3(k[1], k[2], k[0]), Vector3(k[1] - 0.07, k[2] + 0.02, k[0]), Vector3(0, k[2] + 0.032, k[0]), Vector3(-k[1] + 0.07, k[2] + 0.02, k[0]), Vector3(-k[1], k[2], k[0]), Vector3(-k[1], k[2] - 0.035, k[0])])), ak)
	for s: float in [-1.0, 1.0]:
		for d: Array in [[Vector3(0.775 * s, 0.92, 0.93), Vector3(0.61 * s, 1.37, 0.24), 0.07], [Vector3(0.785 * s, 0.93, -0.32), Vector3(0.622 * s, 1.40, -0.32), 0.085], [Vector3(0.765 * s, 0.94, -1.38), Vector3(0.61 * s, 1.37, -1.0), 0.17]]:
			var z: Vector3 = Vector3(0, 0, d[2] * 0.5)
			var nr := Vector3(s, 0.34, 0).normalized()
			b.dort(d[0] - z, d[1] - z, d[1] + z, d[0] + z, nr, ak)
			var ic := Vector3(-s * 0.05, 0, 0)
			b.dort(d[0] + z, d[1] + z, d[1] + z + ic, d[0] + z + ic, Vector3(0, 0.3, 1), ak)
			b.dort(d[0] - z, d[1] - z, d[1] - z + ic, d[0] - z + ic, Vector3(0, 0.3, -1), ak)
		b.kutu(Vector3(s * 0.90, 1.0, 0.72), Vector3.RIGHT, Vector3.BACK, Vector3(0.17, 0.12, 0.09), ak, true)
		p.kutu(Vector3(s * 0.90, 1.0, 0.672), Vector3.RIGHT, Vector3.BACK, Vector3(0.14, 0.095, 0.01), Color("#8fa3b0"))
		p.kutu(Vector3(s * 0.852, 0.56, 0.0), Vector3.RIGHT, Vector3.BACK, Vector3(0.022, 0.07, 1.95), siyah, true)
		for z: float in [0.28, -0.42]: p.kutu(Vector3(s * 0.842, 0.80, z - 0.18), Vector3.RIGHT, Vector3.BACK, Vector3(0.03, 0.03, 0.15), siyah, true)
		for z: float in [0.93, -0.31, -1.17]: p.kutu(Vector3(s * 0.846, 0.6, z), Vector3.RIGHT, Vector3.BACK, Vector3(0.012, 0.58, 0.012), Color("#3a3d40"))
		# farlar, stoplar, sinyaller
		p.kutu(Vector3(s * 0.53, 0.615, 2.115), Vector3.RIGHT, Vector3.BACK, Vector3(0.33, 0.15, 0.06), Color("#f3f6f4"))
		p.kutu(Vector3(s * 0.73, 0.615, 2.08), Vector3.RIGHT, Vector3.BACK, Vector3(0.09, 0.15, 0.07), Color("#ff9a2b"))
		p.kutu(Vector3(s * 0.50, 0.755, -2.155), Vector3.RIGHT, Vector3.BACK, Vector3(0.27, 0.15, 0.05), Color("#a80f14"))
		p.kutu(Vector3(s * 0.685, 0.755, -2.145), Vector3.RIGHT, Vector3.BACK, Vector3(0.10, 0.15, 0.05), Color("#f08a20"))
		p.kutu(Vector3(s * 0.34, 0.755, -2.155), Vector3.RIGHT, Vector3.BACK, Vector3(0.06, 0.15, 0.05), Color("#e9e9e6"))
		# çamurluk boşluğu
		for z: float in [1.3, -1.28]:
			for i in 14:
				var t0 := PI * i / 14.0
				var t1 := PI * (i + 1) / 14.0
				var q := Vector3(s * 0.853, 0.30, z)
				p.ucgen(q, q + Vector3(0, sin(t0), cos(t0)) * 0.375, q + Vector3(0, sin(t1), cos(t1)) * 0.375, Vector3(s, 0, 0), Color("#08090a"))
	for z: float in [2.1, -2.14]:
		p.kutu(Vector3(0, 0.45, z), Vector3.RIGHT, Vector3.BACK, Vector3(1.66, 0.17, 0.16), Color("#1e2124"), true)
		p.kutu(Vector3(0, 0.50, z + signf(z) * 0.085), Vector3.RIGHT, Vector3.BACK, Vector3(1.6, 0.02, 0.012), Color("#b9bec2"))
	p.kutu(Vector3(0, 0.615, 2.11), Vector3.RIGHT, Vector3.BACK, Vector3(0.68, 0.14, 0.05), Color("#0d0f10"))
	for y0: float in [0.57, 0.60, 0.63, 0.66]: p.kutu(Vector3(0, y0, 2.14), Vector3.RIGHT, Vector3.BACK, Vector3(0.66, 0.008, 0.01), Color("#9a9fa3"))
	for z: float in [2.19, -2.225]:
		p.kutu(Vector3(0, 0.43 if z > 0.0 else 0.47, z), Vector3.RIGHT, Vector3.BACK, Vector3(0.5, 0.11, 0.012), Color("#f4f4ef"))
		p.kutu(Vector3(-0.227 * signf(-z), 0.43 if z > 0.0 else 0.47, z), Vector3.RIGHT, Vector3.BACK, Vector3(0.045, 0.108, 0.014), Color("#1b4bb5"))
	Malzeme._silindir(p, Vector3(-0.5, 0.29, -2.2), Vector3(-0.5, 0.29, -1.9), 0.03, 0.03, Color("#8b8f92"), 8)
	if tur: _sekil(b, ARAC[tur]); _sekil(p, ARAC[tur], 0.035); _sekil(cm, ARAC[tur])
	yumusat(b, 0.6); yumusat(cm, 0.8)
	var g1 := ArrayMesh.new(); b.ekle(g1, Malzeme.m.boya)
	var g2 := ArrayMesh.new(); p.ekle(g2, Malzeme.m.aksam); cm.ekle(g2, Malzeme.m.cam)
	var gl := Yigin.new() # araba altındaki temas gölgesi
	var ic := [Vector3(-0.72, 0.05, -1.95), Vector3(0.72, 0.05, -1.95), Vector3(0.72, 0.05, 1.95), Vector3(-0.72, 0.05, 1.95)]
	var ds := [Vector3(-1.22, 0.05, -2.5), Vector3(1.22, 0.05, -2.5), Vector3(1.22, 0.05, 2.5), Vector3(-1.22, 0.05, 2.5)]
	gl.dort(ic[0], ic[1], ic[2], ic[3], Vector3.UP, Color(0, 0, 0, 0.8))
	for a in 4:
		var n0 := gl.v.size(); gl.dort(ic[a], ic[(a + 1) % 4], ds[(a + 1) % 4], ds[a], Vector3.UP)
		for q in range(n0, gl.v.size()): gl.c[q] = Color(0, 0, 0, 0.8 if absf(gl.v[q].x) < 1.0 else 0.0)
	gl.ekle(g2, Malzeme.m.golge)
	return [g1, g2]

static func teker() -> ArrayMesh:
	var y := Yigin.new()
	var las := Color("#131415")
	Malzeme._silindir(y, Vector3(-0.095, 0, 0), Vector3(0.095, 0, 0), 0.31, 0.31, las, 20)
	for s: float in [-1.0, 1.0]:
		for i in 20:
			var t0 := TAU * i / 20.0
			var t1 := TAU * (i + 1) / 20.0
			var e0 := Vector3(0, sin(t0), cos(t0))
			var e1 := Vector3(0, sin(t1), cos(t1))
			var x := Vector3(s * 0.095, 0, 0)
			y.dort(x + e0 * 0.31, x + e1 * 0.31, x + e1 * 0.205, x + e0 * 0.205, Vector3(s, 0, 0), las)
			var ic := Vector3(s * 0.075, 0, 0)
			y.dort(x + e0 * 0.205, x + e1 * 0.205, ic + e1 * 0.17, ic + e0 * 0.17, Vector3(s, 0, 0), Color("#b4b9bd"))
			y.ucgen(ic, ic + e0 * 0.17, ic + e1 * 0.17, Vector3(s, 0, 0), Color("#a9aeb2") if i % 4 < 2 else Color("#3a3d40"))
	var g := ArrayMesh.new(); y.ekle(g, Malzeme.m.aksam)
	return g
