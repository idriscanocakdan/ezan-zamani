class_name ArabaModel
# Markasız arabalar. Tek bir kabuk z boyunca örülür, ön taraf +z: kaput, camlar, tavan ve bagaj aynı yüzeydedir.
# onz/arz: burun ve kuyruk, kap: kaput yüksekliği (burun, cam dibi), cam: ön cam dibi ve tepesi (z), arka: arka cam tepesi ve dibi (z),
# tav: tavan, bag: bagaj (cam dibi, kuyruk), bel: cam altı çizgisi (ön, arka), en: yarı genişlik, kalk: yerden yükselme, teker: tekerlek ölçeği
const ARAC := [
	{"ad": "Sedan", "onz": 2.16, "arz": -2.24, "kap": [0.74, 0.95], "cam": [1.02, 0.18], "arka": [-0.92, -1.58], "tav": 1.43, "bag": [1.02, 0.99], "bel": [0.90, 0.95], "en": 0.88},
	{"ad": "Hatchback", "onz": 2.06, "arz": -1.92, "kap": [0.78, 0.98], "cam": [1.10, 0.30], "arka": [-1.42, -1.83], "tav": 1.47, "bag": [1.00, 0.97], "bel": [0.92, 0.99], "en": 0.87},
	{"ad": "Arazi aracı", "onz": 2.14, "arz": -2.16, "kap": [0.90, 1.04], "cam": [0.98, 0.34], "arka": [-1.76, -2.06], "tav": 1.60, "bag": [1.03, 1.00], "bel": [0.99, 1.03], "en": 0.91, "kalk": 0.13, "teker": 1.2},
	{"ad": "Minibüs", "onz": 2.20, "arz": -2.34, "kap": [0.92, 1.10], "cam": [1.72, 1.06], "arka": [-2.16, -2.30], "tav": 1.96, "bag": [1.08, 1.06], "bel": [1.04, 1.06], "en": 0.92, "kalk": 0.06, "teker": 1.05},
	{"ad": "Spor", "onz": 2.20, "arz": -2.12, "kap": [0.64, 0.86], "cam": [0.82, -0.02], "arka": [-0.62, -1.70], "tav": 1.24, "bag": [0.95, 0.96], "bel": [0.83, 0.90], "en": 0.92, "gen": 1.19, "model": "spor", "on": Vector3(0.60, 0.612, 1.985), "fren": Vector3(0.44, 0.897, -1.60)}]
const TZ := [1.3, -1.28]
const SIYAH := Color("#111315")
const YARI := 15 # yarım kesitteki nokta sayısı

static func _yum(a: float, b: float, t: float) -> float: var k = clampf(t, 0.0, 1.0); return lerpf(a, b, k * k * (3.0 - 2.0 * k))
static func _ust(t: Dictionary, z: float) -> float: # yan profilin üst çizgisi
	var c0: float = t.cam[0]; var c1: float = t.cam[1]; var a0: float = t.arka[0]; var a1: float = t.arka[1]
	if z >= c0: var k = (z - c0) / (t.onz - c0); return lerpf(t.kap[1], t.kap[0], k) + 0.045 * sin(PI * minf(k * 1.15, 1.0))
	if z > c1: var k = (c0 - z) / (c0 - c1); return lerpf(t.kap[1], t.tav - 0.035, k) + 0.05 * sin(PI * k)
	if z > a0: var k = (c1 - z) / (c1 - a0); return t.tav - 0.035 + 0.05 * sin(PI * k)
	if z > a1: var k = (a0 - z) / (a0 - a1); return lerpf(t.tav - 0.035, t.bag[0], k) + 0.045 * sin(PI * k)
	return lerpf(t.bag[0], t.bag[1], (a1 - z) / maxf(0.01, a1 - t.arz))
static func _bel(t: Dictionary, z: float) -> float: return lerpf(t.bel[1], t.bel[0], clampf((z - t.arz) / (t.onz - t.arz), 0.0, 1.0)) - 0.16 * pow(clampf((z - t.cam[0]) / (t.onz - t.cam[0]), 0.0, 1.0), 1.6)
static func _en(t: Dictionary, z: float) -> float: # üstten bakınca uçlara doğru daralan plan
	var k = clampf((z - 0.9) / (t.onz - 0.9), 0.0, 1.0); var a = clampf((-1.0 - z) / (-1.0 - t.arz), 0.0, 1.0)
	return t.en * (1.0 - 0.085 * k * k - 0.065 * a * a)
static func _alt(t: Dictionary, z: float) -> float:
	return 0.215 + 0.09 * pow(clampf((z - 1.6) / (t.onz - 1.6), 0.0, 1.0), 2.0) + 0.12 * pow(clampf((-1.6 - z) / (-1.6 - t.arz), 0.0, 1.0), 2.0)
static func _yay(t: Dictionary, z: float, x: float) -> float: # burun ve kuyruk yüzü yuvarlaktır: kenarlar geriye kaçar
	var u = x * x / (t.en * t.en)
	return z - 0.24 * u * pow(clampf((z - 1.55) / (t.onz - 1.55), 0.0, 1.0), 2.0) + 0.17 * u * pow(clampf((-1.55 - z) / (-1.55 - t.arz), 0.0, 1.0), 2.0)
static func _kesit(t: Dictionary, z: float, ic := 0.0) -> PackedVector3Array: # yarım kesit, alttan tepeye
	var Y = _ust(t, z) - ic; var B = minf(_bel(t, z), Y - 0.035); var W = _en(t, z) - ic; var a = _alt(t, z) + ic; var H = maxf(0.0, Y - B)
	var g = B - a; var kab = clampf((H - 0.06) / 0.2, 0.0, 1.0); var xb = W * 0.925; var xt = xb - 0.30 * maxf(0.0, H - 0.05)
	var l: Array[Vector2] = [Vector2(0, a), Vector2(W * 0.84, a), Vector2(W * 0.935, a + 0.035), Vector2(W * 0.965, a + 0.10), Vector2(W * 0.975, a + g * 0.36), Vector2(W, a + g * 0.60), Vector2(W * 0.996, a + g * 0.74), Vector2(W * 0.975, B - 0.045), Vector2(W * 0.945, B - 0.008),
		Vector2(xb, B + lerpf(0.004, 0.012, kab)), Vector2(lerpf(xb, xt, 0.86), B + H * lerpf(0.35, 0.86, kab)), Vector2(xt - 0.012, B + H * lerpf(0.55, 0.95, kab)), Vector2(xt - 0.065, Y - lerpf(0.018, 0.012, kab)), Vector2(xt * 0.5, Y - 0.002), Vector2(0, Y + 0.008)]
	var o = PackedVector3Array()
	for q in l: o.append(Vector3(q.x, q.y, _yay(t, z, q.x)))
	return o

static func _yama(y: Yigin, t: Dictionary, on: bool, x0: float, x1: float, y0: float, y1: float, pay: float, col: Color, yat := 0.0, n := 5) -> void: # burna ya da kuyruğa oturan parça
	var s = 1.0 if on else -1.0; var z: float = t.onz if on else t.arz
	for i in n:
		var a = lerpf(x0, x1, float(i) / n); var b = lerpf(x0, x1, float(i + 1) / n)
		var q = [Vector3(a, y0 + yat * absf(a - x0), _yay(t, z, a) + s * pay), Vector3(b, y0 + yat * absf(b - x0), _yay(t, z, b) + s * pay), Vector3(b, y1 + yat * absf(b - x0), _yay(t, z, b) + s * pay), Vector3(a, y1 + yat * absf(a - x0), _yay(t, z, a) + s * pay)]
		var nr = (q[1] - q[0]).cross(q[3] - q[0]).normalized() as Vector3; if nr.z * s < 0.0: nr = -nr
		y.dort(q[0], q[1], q[2], q[3], nr, col)
		var g = Vector3(0, 0, -s * (pay + 0.03)) # kenar kalınlığı
		y.dort(q[3], q[2], q[2] + g, q[3] + g, Vector3.UP, col); y.dort(q[0], q[1], q[1] + g, q[0] + g, Vector3.DOWN, col)
		if i == 0: y.dort(q[0], q[3], q[3] + g, q[0] + g, Vector3(signf(x0 - x1), 0, 0), col)
		if i == n - 1: y.dort(q[1], q[2], q[2] + g, q[1] + g, Vector3(signf(x1 - x0), 0, 0), col)

static func teker_tak(m: MeshInstance3D, i: int, w: Vector3) -> void: # aracın kendi jantı, yerine ve boyuna göre
	var t: Dictionary = ARAC[i]; var hz: bool = t.has("model"); var o: float = 1.0 if hz else t.get("teker", 1.0)
	m.mesh = Malzeme.m.ozel_teker[i] if hz else Malzeme.m.teker; m.scale = Vector3(-o if hz and w.x < 0.0 else o, o, o); m.position = Vector3(w.x * t.get("gen", 1.0), 0.356 if hz else 0.31 * o, w.z)
static func yer(i: int) -> Dictionary: # farların ve stopların yandığı noktalar
	var t: Dictionary = ARAC[i]; var k: float = t.get("kalk", 0.0)
	if t.has("on"): return {"on": t.on, "fren": t.fren, "cati": t.tav}
	return {"on": Vector3(0.60 * t.en / 0.88, t.kap[0] - 0.075 + k, _yay(t, t.onz, 0.60) + 0.03), "fren": Vector3(0.62 * t.en / 0.88, t.bag[1] - 0.17 + k, _yay(t, t.arz, 0.62) - 0.035), "cati": t.tav + k}

# Yakın yönlü komşu yüzeylerin normallerini yumuşatır, keskin kenar kalır.
static func yumusat(y: Yigin, esik := 0.72) -> void:
	var g = {}
	for i in y.v.size():
		var k = Vector3i((y.v[i] * 500.0).round())
		if not g.has(k): g[k] = []
		g[k].append(i)
	var yeni = y.n.duplicate()
	for k in g:
		for i: int in g[k]:
			var t = Vector3.ZERO
			for j: int in g[k]:
				if y.n[i].dot(y.n[j]) > esik: t += y.n[j]
			yeni[i] = t.normalized()
	y.n = yeni

static func lodlu(g: ArrayMesh) -> ArrayMesh: # uzaktaki arabalar kendiliğinden az üçgenle çizilir
	var im = ImporterMesh.new()
	for i in g.get_surface_count():
		var st = SurfaceTool.new(); st.create_from(g, i); st.index(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, g.surface_get_material(i))
	im.generate_lods(60.0, 0.0, []); return im.get_mesh()

static func _topak(y: Yigin, o: Vector3, e: Vector3, don: float, col: Color, yuv := 2.6, n := 10, m := 6) -> void: # köşesi yuvarlak kabuk (süper elips)
	var B = Basis(Vector3.UP, don); var f = func(a: float, b: float) -> Vector3:
		var ca = cos(a); var sa = sin(a); var cb = cos(b); var sb = sin(b); var q = func(v: float) -> float: return signf(v) * pow(absf(v), 2.0 / yuv)
		return Vector3(q.call(cb) * q.call(ca) * e.x, q.call(sb) * e.y, q.call(cb) * q.call(sa) * e.z)
	for i in n:
		for j in m:
			var a0 = TAU * i / n; var a1 = TAU * (i + 1) / n; var b0 = PI * (float(j) / m - 0.5); var b1 = PI * (float(j + 1) / m - 0.5)
			var q = [f.call(a0, b0), f.call(a1, b0), f.call(a1, b1), f.call(a0, b1)]; var nr = ((q[0] + q[1] + q[2] + q[3]) / 4.0 / (e * e)).normalized() as Vector3
			y.dort(o + B * q[0], o + B * q[1], o + B * q[2], o + B * q[3], B * nr, col)
static func _serit(y: Yigin, t: Dictionary, on: bool, x0: float, x1: float, alt: Callable, ust: Callable, pay: float, col: Color, n := 8) -> void: # yüzeye oturan, alt ve üst kenarı eğri parça
	var s = 1.0 if on else -1.0; var z: float = t.onz if on else t.arz
	for i in n:
		var u0 = float(i) / n; var u1 = float(i + 1) / n; var a = lerpf(x0, x1, u0); var b = lerpf(x0, x1, u1); var za = _yay(t, z, a) + s * pay; var zb = _yay(t, z, b) + s * pay
		var q = [Vector3(a, alt.call(u0), za), Vector3(b, alt.call(u1), zb), Vector3(b, ust.call(u1), zb), Vector3(a, ust.call(u0), za)]
		var nr = (q[1] - q[0]).cross(q[3] - q[0]).normalized() as Vector3; if nr.z * s < 0.0: nr = -nr
		y.dort(q[0], q[1], q[2], q[3], nr, col); var g = Vector3(0, 0, -s * (pay + 0.02))
		y.dort(q[3], q[2], q[2] + g, q[3] + g, Vector3.UP, col); y.dort(q[0], q[1], q[1] + g, q[0] + g, Vector3.DOWN, col)
		if i == n - 1: y.dort(q[1], q[2], q[2] + g, q[1] + g, Vector3(signf(x1 - x0), 0, 0), col)
static func _mercek(y: Yigin, o: Vector3, r: float, col: Color, ic: Color) -> void:
	for i in 12:
		var a = TAU * i / 12.0; var b = TAU * (i + 1) / 12.0; var A = Vector3(cos(a), sin(a), 0); var B = Vector3(cos(b), sin(b), 0)
		y.dort(o + A * r, o + B * r, o + B * r * 0.72 - Vector3(0, 0, 0.008), o + A * r * 0.72 - Vector3(0, 0, 0.008), Vector3(0, 0, 1), col); y.ucgen(o + Vector3(0, 0, 0.004), o + A * r * 0.72, o + B * r * 0.72, Vector3(0, 0, 1), ic)

static func temas() -> Yigin:
	var gl = Yigin.new() # araba altındaki temas gölgesi
	var ic = [Vector3(-0.74, 0.05, -1.95), Vector3(0.74, 0.05, -1.95), Vector3(0.74, 0.05, 1.95), Vector3(-0.74, 0.05, 1.95)]
	var ds = [Vector3(-1.22, 0.05, -2.5), Vector3(1.22, 0.05, -2.5), Vector3(1.22, 0.05, 2.5), Vector3(-1.22, 0.05, 2.5)]
	gl.dort(ic[0], ic[1], ic[2], ic[3], Vector3.UP, Color(0, 0, 0, 0.8))
	for a in 4:
		var n0 = gl.v.size(); gl.dort(ic[a], ic[(a + 1) % 4], ds[(a + 1) % 4], ds[a], Vector3.UP)
		for q in range(n0, gl.v.size()): gl.c[q] = Color(0, 0, 0, 0.8 if absf(gl.v[q].x) < 1.0 else 0.0)
	return gl

# sade: park etmiş arabalar için üçte bir üçgen
static func yap(tur := 0, sade := false) -> Array:
	var t: Dictionary = ARAC[tur]
	if t.has("model"): # hazır model (tools/spor.gd çevirir)
		var h1: ArrayMesh = load("res://model/arac/%s_govde.res" % t.model); var h2: ArrayMesh = load("res://model/arac/%s_parca.res" % t.model); h1.surface_set_material(0, Malzeme.m.boya)
		for i in 3: h2.surface_set_material(i, [Malzeme.m.aksam, Malzeme.m.cam, Malzeme.m.golge][i])
		return [h1, h2]
	var b = Yigin.new(); var p = Yigin.new(); var cm = Yigin.new(); var ak = Color.WHITE
	var r = 0.372 * (1.0 + (t.get("teker", 1.0) - 1.0) * 0.9); var ty: float = 0.31 * t.get("teker", 1.0) - t.get("kalk", 0.0)
	var c0: float = t.cam[0]; var c1: float = t.cam[1]; var a0: float = t.arka[0]; var a1: float = t.arka[1]
	# cam boşlukları: kapı direkleri arasında
	var on_c = lerpf(c0, c1, 0.30); var dir = -0.34 if tur != 3 else 0.25; var ar_d = lerpf(a0, a1, 0.10) if tur != 3 else a0 + 0.1; var ikinci = (-1.02 if tur == 3 else (-1.16 if tur == 2 else INF))
	var zl: Array[float] = []
	var adim = 0.22 if sade else 0.105
	var z = t.onz as float
	while z > t.arz: zl.append(z); z -= adim
	for q: float in [t.arz, t.onz - 0.03, t.arz + 0.03, c0, c0 - 0.05, c1, c1 + 0.045, a0, a0 - 0.045, a1, a1 + 0.04, on_c, dir + 0.045, dir - 0.045, ar_d, ikinci + 0.04, ikinci - 0.04]:
		if q != INF and q < t.onz + 0.001 and q > t.arz - 0.001: zl.append(q)
	for w: float in TZ:
		for a in ([0, 4, 8] if sade else [0, 1, 2, 3, 4, 5, 6, 7, 8]): zl.append(w + cos(PI * a / 8.0) * r)
	zl.sort(); zl.reverse()
	var zs: Array[float] = []
	for q in zl:
		if zs.is_empty() or zs[-1] - q > 0.012: zs.append(q)
	var K = []
	for q in zs: K.append(_kesit(t, q, 0.035 if q > t.onz - 0.012 or q < t.arz + 0.012 else 0.0))
	for s: float in [-1.0, 1.0]:
		for i in K.size() - 1:
			var zo = (zs[i] + zs[i + 1]) / 2.0
			for j in YARI - 1:
				if sade and j in [2, 12]: continue
				var j1 = j + (2 if sade and j in [1, 11] else 1)
				var q = [K[i][j], K[i + 1][j], K[i + 1][j1], K[i][j1]]
				if j < 8: # çamurluk ağzı: dairenin içi boş, kenarı daireye yapışır
					var ic = 0
					for w: float in TZ:
						ic = 0
						for a in 4:
							var d = Vector2(q[a].z - w, q[a].y - ty)
							if absf(q[a].x) > t.en * 0.6 and d.length() < r - 0.002: ic += 1
						if ic == 4: break
						if ic:
							for a in 4:
								var d = Vector2(q[a].z - w, q[a].y - ty)
								if absf(q[a].x) > t.en * 0.6 and d.length() < r:
									var yy = sqrt(maxf(0.0, r * r - d.x * d.x))
									q[a].y = maxf(q[a].y, ty + yy)
							break
					if ic == 4: continue
				for a in 4: q[a].x *= s
				var n = (q[2] - q[0]).cross(q[3] - q[1]) as Vector3
				if n.length() < 1e-8: continue
				n = n.normalized(); var dis = (q[0] + q[2]) / 2.0 - Vector3(0, 0.62, zo) as Vector3
				if n.dot(dis) < 0.0: n = -n
				var cam = false
				if j == 9: cam = (zo < on_c and zo > ar_d and absf(zo - dir) > 0.045 and absf(zo - ikinci) > 0.04 and zo < c0) # yan camlar
				elif j >= 12 or (sade and j == 11): cam = (zo < c0 - 0.05 and zo > c1 + 0.045) or (zo < a0 - 0.045 and zo > a1 + 0.04) # ön ve arka cam
				if cam: cm.dort(q[0], q[1], q[2], q[3], n, Color("#0c1216"))
				elif j == 9 and (absf(zo - dir) <= 0.045 or absf(zo - ikinci) <= 0.04): p.dort(q[0], q[1], q[2], q[3], n, SIYAH)
				elif j <= 2 and (tur == 2 or j < 2): p.dort(q[0], q[1], q[2], q[3], n, Color("#1b1d1f"))
				else: b.dort(q[0], q[1], q[2], q[3], n, ak)
	for e: Array in [[K[0], 1.0], [K[-1], -1.0]]: # burun ve kuyruk yüzü: aynı yükseklikteki noktalar arasında şeritler
		for j in range(1, YARI - 1):
			var n = 2 if sade else 5
			for i in n:
				var f = func(pj: int, u: float) -> Vector3: var x: float = lerpf(-e[0][pj].x, e[0][pj].x, u); return Vector3(x, e[0][pj].y, _yay(t, t.onz if e[1] > 0.0 else t.arz, x))
				var q = [f.call(j, float(i) / n), f.call(j, float(i + 1) / n), f.call(j + 1, float(i + 1) / n), f.call(j + 1, float(i) / n)]
				var nr = Vector3((q[0].x + q[1].x) * 0.28, 0.0, e[1]).normalized()
				if absf(q[0].y - q[3].y) > 0.001: b.dort(q[0], q[1], q[2], q[3], nr, ak)
	# --- burun: ızgara, farlar, tampon ağzı
	var yf: float = t.kap[0]; var of: float = t.en / 0.88; var krom = Color("#b9bec2")
	var nk = 3 if sade else 8
	var iz = 0.055 if tur in [2, 3] else 0.03 # ızgara arazi aracında ve minibüste daha yüksek
	for s: float in [-1.0, 1.0]:
		_serit(p, t, true, 0.0, s * 0.42 * of, func(u: float) -> float: return yf - 0.125 - iz + 0.02 * u, func(u: float) -> float: return yf - 0.052 - 0.012 * u, 0.008, SIYAH, nk)
		_serit(p, t, true, 0.0, s * 0.66 * of, func(u: float) -> float: return 0.325 + 0.03 * u * u, func(u: float) -> float: return 0.425 - 0.05 * u * u, 0.008, SIYAH, nk) # tampon ağzı
		if not sade:
			for k in 3: _serit(p, t, true, 0.0, s * 0.40 * of, func(u: float) -> float: return yf - 0.112 - iz * 0.7 + k * (0.022 + iz * 0.2) + 0.006 * u, func(u: float) -> float: return yf - 0.106 - iz * 0.7 + k * (0.022 + iz * 0.2) + 0.006 * u, 0.014, Color("#4b4f53"), nk)
			_serit(p, t, true, s * 0.60 * of, s * 0.80 * of, func(u: float) -> float: return 0.345 + 0.03 * u, func(u: float) -> float: return 0.47 - 0.02 * u, 0.006, Color("#141618"), 4) # yan hava girişi
			_serit(b, t, true, 0.0, s * 0.72 * of, func(_u: float) -> float: return 0.285, func(u: float) -> float: return 0.318 + 0.02 * u * u, 0.020, ak, nk) # alt dudak
		# far: koyu yuva, yukarı kalkan dış uç, gündüz çizgisi ve mercekler
		_serit(p, t, true, s * 0.40 * of, s * 0.845 * of, func(u: float) -> float: return yf - 0.135 + 0.055 * u, func(u: float) -> float: return yf - 0.045 + 0.028 * u - 0.02 * u * u, 0.010, Color("#15191d"), nk)
		_serit(p, t, true, s * 0.42 * of, s * 0.84 * of, func(u: float) -> float: return yf - 0.066 + 0.032 * u - 0.018 * u * u, func(u: float) -> float: return yf - 0.050 + 0.028 * u - 0.02 * u * u, 0.016, Color("#f4f7fa"), nk)
		if sade: _serit(p, t, true, s * 0.46 * of, s * 0.72 * of, func(u: float) -> float: return yf - 0.118 + 0.03 * u, func(u: float) -> float: return yf - 0.078 + 0.02 * u, 0.014, Color("#b9c4cc"), 2)
		else:
			for k in 2: var mx: float = s * (0.50 + 0.14 * k) * of; _mercek(p, Vector3(mx, yf - 0.093 + 0.014 * k, _yay(t, t.onz, mx) + 0.016), 0.031, Color("#aeb8c0"), Color("#eef4f8"))
		# stop: dışa doğru genişler, içi koyu kırmızı, çevresi yanan çizgi
		var yb: float = t.bag[1]
		_serit(p, t, false, s * 0.36 * of, s * 0.845 * of, func(u: float) -> float: return yb - 0.155 - 0.075 * u, func(u: float) -> float: return yb - 0.105 + 0.015 * u, 0.010, Color("#5c080d"), nk)
		_serit(p, t, false, s * 0.38 * of, s * 0.84 * of, func(u: float) -> float: return yb - 0.124 + 0.012 * u, func(u: float) -> float: return yb - 0.111 + 0.014 * u, 0.016, Color("#d3252d"), nk)
		if not sade:
			_serit(p, t, false, s * 0.58 * of, s * 0.84 * of, func(u: float) -> float: return yb - 0.205 - 0.014 * u, func(u: float) -> float: return yb - 0.192 - 0.014 * u, 0.016, Color("#d3252d"), 5)
			_serit(p, t, false, s * 0.46 * of, s * 0.57 * of, func(u: float) -> float: return yb - 0.165 - 0.012 * u, func(u: float) -> float: return yb - 0.137 - 0.0 * u, 0.015, Color("#c9ccca"), 2)
		# ayna
		var bz = c0 - 0.16; var by = _bel(t, bz); var bx: float = _en(t, bz)
		_topak(b, Vector3(s * (bx + 0.10), by + 0.085, bz - 0.01), Vector3(0.105, 0.066, 0.058), s * 0.2, ak, 2.7, 8 if sade else 14, 4 if sade else 8)
		if sade: continue
		p.kutu(Vector3(s * (bx + 0.0), by + 0.025, bz), Vector3.RIGHT, Vector3.BACK, Vector3(0.12, 0.035, 0.06), SIYAH, true)
		_topak(p, Vector3(s * (bx + 0.10), by + 0.085, bz - 0.054), Vector3(0.088, 0.052, 0.016), s * 0.2, Color("#8fa3b0"), 3.0, 12, 4)
		# kapı aralıkları ve kolları gövdeyi izler
		var kap = [on_c + 0.02, dir, ar_d + 0.22] if tur != 4 else [on_c - 0.02, dir - 0.22]
		for kz: float in kap:
			if TZ.any(func(w: float) -> bool: return absf(kz - w) < r): kz = TZ[1] + r + 0.03 if kz < 0.0 else TZ[0] - r - 0.03
			var k = _kesit(t, kz)
			for j in range(3, 8):
				var n = Vector3(s, 0, 0); var q0 = Vector3(k[j].x * s, k[j].y, kz) + n * 0.002; var q1 = Vector3(k[j + 1].x * s, k[j + 1].y, kz) + n * 0.002
				p.dort(q0 - Vector3(0, 0, 0.004), q1 - Vector3(0, 0, 0.004), q1 + Vector3(0, 0, 0.004), q0 + Vector3(0, 0, 0.004), n, Color("#0b0c0d"))
		for hz: float in ([dir + 0.14, dir - 0.72] if tur != 4 else [dir - 0.06]):
			var hy = _bel(t, hz) - 0.085
			b.kutu(Vector3(s * (_en(t, hz) * 0.99 + 0.012), hy, hz), Vector3.RIGHT, Vector3.BACK, Vector3(0.03, 0.028, 0.17), ak, true)
			p.kutu(Vector3(s * (_en(t, hz) * 0.985), hy - 0.004, hz), Vector3.RIGHT, Vector3.BACK, Vector3(0.012, 0.05, 0.19), Color("#1b1d1f"), true)
		# cam altı çıtası
		for i in K.size() - 1:
			if zs[i] > on_c + 0.01 or zs[i + 1] < ar_d - 0.01: continue
			var q = [K[i][8], K[i + 1][8], K[i + 1][9], K[i][9]]
			for a in 4: q[a] = Vector3(q[a].x * s + s * 0.003, q[a].y + 0.003, q[a].z)
			p.dort(q[0], q[1], q[2], q[3], Vector3(s, 0.6, 0).normalized(), Color("#24272a") if tur != 1 else krom)
	# çamurluk ağzının iç yüzü
	for s: float in [-1.0, 1.0]:
		for w: float in TZ:
			var n = 6 if sade else 14
			for i in n:
				var t0 = PI * i / n; var t1 = PI * (i + 1) / n; var x0: float = s * t.en * 0.55; var x1: float = s * _en(t, w) * 0.985
				var q0 = Vector3(0, ty + sin(t0) * r, w + cos(t0) * r); var q1 = Vector3(0, ty + sin(t1) * r, w + cos(t1) * r)
				var nn = -Vector3(0, sin((t0 + t1) / 2.0), cos((t0 + t1) / 2.0))
				p.dort(q0 + Vector3(x0, 0, 0), q1 + Vector3(x0, 0, 0), q1 + Vector3(x1, 0, 0), q0 + Vector3(x1, 0, 0), nn, Color("#0a0b0c"))
				p.ucgen(Vector3(x0, ty - 0.05, w), q0 + Vector3(x0, 0, 0), q1 + Vector3(x0, 0, 0), Vector3(s, 0, 0), Color("#08090a"))
				if tur == 2: # arazi aracında siyah dodik
					var q2 = (q0 - Vector3(0, ty, w)) * 1.13 + Vector3(0, ty, w); var q3 = (q1 - Vector3(0, ty, w)) * 1.13 + Vector3(0, ty, w); var xx = Vector3(x1 * 1.03, 0, 0)
					p.dort(q0 + xx, q1 + xx, q3 + xx, q2 + xx, Vector3(s, 0, 0), Color("#1b1d1f")); p.dort(q2 + xx, q3 + xx, q3 + Vector3(x1 * 0.95, 0, 0), q2 + Vector3(x1 * 0.95, 0, 0), -nn, Color("#1b1d1f"))
	# kuyruk: tampon altı, plaka, egzoz, silecek
	for s: float in [-1.0, 1.0]: _serit(p, t, false, 0.0, s * 0.74 * of, func(u: float) -> float: return 0.335 + 0.02 * u * u, func(u: float) -> float: return 0.43 - 0.035 * u * u, 0.010, Color("#1b1d1f"), nk)
	for on: bool in [true, false]:
		var py: float = 0.47 if on else (t.bag[1] as float) - 0.30
		_yama(p, t, on, -0.26, 0.26, py, py + 0.11, 0.022, Color("#f1f1ec"), 0.0, 1)
		if not sade: _yama(p, t, on, -0.26 if on else 0.26, -0.215 if on else 0.215, py, py + 0.11, 0.025, Color("#1b4bb5"), 0.0, 1)
	if not sade:
		Malzeme._silindir(p, Vector3(-0.52, 0.30, t.arz - 0.0), Vector3(-0.52, 0.30, t.arz + 0.3), 0.034, 0.034, Color("#8b8f92"), 12)
		if tur == 4:
			Malzeme._silindir(p, Vector3(0.52, 0.30, t.arz), Vector3(0.52, 0.30, t.arz + 0.3), 0.034, 0.034, Color("#8b8f92"), 12)
			b.kutu(Vector3(0, t.bag[1] + 0.05, t.arz + 0.14), Vector3.RIGHT, Vector3.BACK, Vector3(1.36, 0.022, 0.17), ak, true)
			for s: float in [-0.55, 0.55]: p.kutu(Vector3(s, t.bag[1] + 0.02, t.arz + 0.14), Vector3.RIGHT, Vector3.BACK, Vector3(0.03, 0.06, 0.1), SIYAH)
		for s: float in [-0.08, 0.48]: # ön silecekler
			var e0 = Vector3(s, _ust(t, c0 - 0.03) + 0.022, c0 - 0.03); var e1 = Vector3(s - 0.42, _ust(t, c0 - 0.16) + 0.02, c0 - 0.16)
			Malzeme._silindir(p, e0, e1, 0.008, 0.006, SIYAH, 4)
		if tur in [2, 3]:
			for s: float in [-0.56, 0.56]: Malzeme._silindir(p, Vector3(s, t.tav + 0.03, c1 - 0.15), Vector3(s, t.tav + 0.03, a0 + 0.2), 0.018, 0.018, Color("#3a3d40"), 6)
		else: _topak(b, Vector3(0, t.tav + 0.02, a0 + 0.14), Vector3(0.022, 0.05, 0.085), 0.0, ak, 2.0, 10, 6)
	p.dort(Vector3(-0.7, 0.24, -1.9), Vector3(0.7, 0.24, -1.9), Vector3(0.7, 0.24, 1.9), Vector3(-0.7, 0.24, 1.9), Vector3.DOWN, Color("#0a0b0c"))
	for Y: Yigin in [b, p, cm]:
		for i in Y.v.size(): Y.v[i].y += t.get("kalk", 0.0)
	yumusat(b, 0.80); yumusat(cm, 0.8)
	var g1 = ArrayMesh.new(); b.ekle(g1, Malzeme.m.boya)
	var g2 = ArrayMesh.new(); p.ekle(g2, Malzeme.m.aksam); cm.ekle(g2, Malzeme.m.cam)
	temas().ekle(g2, Malzeme.m.golge)
	return [lodlu(g1), lodlu(g2)]

static func teker(sade := false) -> ArrayMesh: # yanağı yuvarlak lastik, beş çift kollu jant, disk
	var y = Yigin.new(); var las = Color("#17181a"); var jant = Color("#a9aeb3"); var n = 14 if sade else 36
	var pr = [Vector2(0.095, 0.215), Vector2(0.108, 0.245), Vector2(0.104, 0.285), Vector2(0.088, 0.306), Vector2(0.0, 0.312)]
	for s: float in [-1.0, 1.0]:
		for i in n:
			var t0 = TAU * i / n; var t1 = TAU * (i + 1) / n
			var e0 = Vector3(0, sin(t0), cos(t0)); var e1 = Vector3(0, sin(t1), cos(t1)); var x = Vector3(s, 0, 0)
			for k in pr.size() - 1:
				var nr = (x * (pr[k + 1].y - pr[k].y) + (e0 + e1) * 0.5 * (pr[k].x - pr[k + 1].x)).normalized()
				y.dort(x * pr[k].x + e0 * pr[k].y, x * pr[k].x + e1 * pr[k].y, x * pr[k + 1].x + e1 * pr[k + 1].y, x * pr[k + 1].x + e0 * pr[k + 1].y, nr, las)
			y.dort(x * 0.097 + e0 * 0.218, x * 0.097 + e1 * 0.218, x * 0.088 + e1 * 0.196, x * 0.088 + e0 * 0.196, (x - (e0 + e1) * 0.25).normalized(), jant)
			y.dort(x * 0.088 + e0 * 0.198, x * 0.088 + e1 * 0.198, x * 0.02 + e1 * 0.19, x * 0.02 + e0 * 0.19, -(e0 + e1).normalized(), Color("#3a3d40"))
			y.ucgen(x * 0.02, x * 0.02 + e0 * 0.19, x * 0.02 + e1 * 0.19, x, Color("#0d0e0f"))
			if not sade: y.dort(x * 0.03 + e0 * 0.07, x * 0.03 + e1 * 0.07, x * 0.03 + e1 * 0.145, x * 0.03 + e0 * 0.145, x, Color("#6a6e72"))
		for i in 10: # kollar ikişer ikişer
			var a = TAU * (i / 2) / 5.0 + (0.17 if i % 2 else -0.17); var d = Vector3(0, sin(a), cos(a)); var w = Vector3(0, -d.z, d.y); var X = Vector3(s, 0, 0)
			var k0 = X * 0.084 + d * 0.03; var k1 = X * 0.086 + d * 0.199; var g0 = w * 0.015; var g1 = w * 0.011; var de = X * 0.03
			y.dort(k0 - g0, k1 - g1, k1 + g1, k0 + g0, X, jant)
			for v: float in [-1.0, 1.0]: y.dort(k0 + g0 * v, k1 + g1 * v, k1 + g1 * v - de, k0 + g0 * v - de, w * v, jant.darkened(0.35))
		Malzeme._silindir(y, Vector3(s * 0.02, 0, 0), Vector3(s * 0.09, 0, 0), 0.042, 0.038, jant, 12)
		for i in 12:
			var t0 = TAU * i / 12.0; var t1 = TAU * (i + 1) / 12.0
			y.ucgen(Vector3(s * 0.092, 0, 0), Vector3(s * 0.09, sin(t0) * 0.038, cos(t0) * 0.038), Vector3(s * 0.09, sin(t1) * 0.038, cos(t1) * 0.038), Vector3(s, 0, 0), jant.darkened(0.15))
	var g = ArrayMesh.new(); y.ekle(g, Malzeme.m.aksam)
	return lodlu(g)
