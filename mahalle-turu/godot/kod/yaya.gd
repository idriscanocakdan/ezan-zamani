class_name Yaya
extends Node3D
# Oyuncunun yürüyen hâli.
var d: Dunya
var p := Vector2.ZERO
var a := 0.0
var hiz := 0.0
var insan: Insan
var _saglam := Vector2.INF
var _gercek := 0.0
var h := 0.0 # yerden yükseklik; zıplama mantığı GDQuest üçüncü şahıs örneğinden (MIT)
var _vh := 0.0
var zipladi := 0.0 # düğmeye basıldı: yere değene kadar kısa süre hatırlanır
var indi := false
var kalabalik: Kalabalik
var _sik := 0.0 # yürümek isteyip ilerleyememe süresi: araba ile duvar arasında kalmasın
func _init(pd: Dunya) -> void: d = pd
func giydir(kadin: bool) -> void:
	if insan: insan.queue_free()
	insan = Insan.new({"kadin": kadin}); add_child(insan)
func koy(q: Vector2, pa: float) -> void: p = q; a = pa; hiz = 0.0; h = 0.0; _vh = 0.0; _saglam = Vector2.INF; poz()
func adim(dt: float, yon: Vector2, kos: bool, araba: Araba) -> void: # yon: dünya düzleminde, boyu 0..1
	# çubuk az itilince yürür, sonuna kadar itilince tempolu koşar; Koş düğmesi depar
	var it := minf(1.0, yon.length()); var ist := it * (5.7 if kos else 3.05) if kos or it > 0.7 else it * 2.2
	hiz = move_toward(hiz, ist, (9.0 if ist > hiz else 13.0) * dt)
	if it > 0.05:
		var don := angle_difference(a, atan2(yon.x, yon.y)); a = wrapf(a + clampf(don * minf(1.0, 12.0 * dt), -9.0 * dt, 9.0 * dt), -PI, PI)
		if absf(don) > 1.9: hiz = move_toward(hiz, minf(hiz, 1.2), 30.0 * dt) # geri dönerken önce yavaşlar
	zipladi -= dt; indi = false
	if h <= 0.0 and zipladi > 0.0: _vh = 4.7; zipladi = 0.0
	if _vh != 0.0 or h > 0.0:
		h += _vh * dt; _vh -= 13.5 * dt
		if h <= 0.0: h = 0.0; _vh = 0.0; indi = true; hiz *= 0.8
	var once := p; var n := maxi(1, ceili(hiz * dt / 0.12))
	for _i in n:
		p += Vector2(sin(a), cos(a)) * hiz * dt / n
		for s: Dictionary in d.yakin("duvarlar", p, 0.4): _it(Geometry2D.get_closest_point_to_segment(p, s.a, s.b), 0.34)
		for s: Dictionary in d.yakin("direk", p, 2.0): _it(s.p, 0.28 + s.r)
		if kalabalik and h < 0.5:
			for o: Dictionary in kalabalik.l: if o.q.distance_to(p) < 0.6: _it(o.q, 0.5); hiz = minf(hiz, 2.6)
		if araba.visible and _sik < 0.5:
			for o: float in [1.45, 0.5, -0.5, -1.45]: _it(araba.p + Vector2(sin(araba.a), cos(araba.a)) * o, 1.15)
	if not gecer(d, p): p = _saglam if _saglam != Vector2.INF else p; hiz = 0.0
	else: _saglam = p
	if hiz > 0.5 and p.distance_to(once) < hiz * dt * 0.3: _sik = minf(_sik + dt, 1.5)
	elif _sik < 0.5 or araba.p.distance_to(p) > 2.8: _sik = 0.0
	_gercek = lerpf(_gercek, p.distance_to(once) / maxf(dt, 0.001), minf(1.0, dt * 14.0)); poz(); insan.havada = h > 0.0; insan.canlan(dt, minf(hiz, _gercek + 0.1)) # duvara dayanınca yerinde koşmaz
func _it(q: Vector2, r: float) -> void:
	var u := p - q; var l := u.length()
	if l < r and l > 0.0001: p = q + u / l * r
func poz() -> void: position = Vector3(p.x, zemin(d, p) + h, p.y); rotation.y = a
static func iskelede(dd: Dunya, q: Vector2) -> bool:
	for z: Array in Unye.ISKELE:
		var A := dd.c.xz(z[0], z[1]); var B := dd.c.xz(z[2], z[3])
		if Geometry2D.get_closest_point_to_segment(q, A, B).distance_to(q) < float(z[4]) / 2.0 - 0.4: return true
	return false
static func zemin(dd: Dunya, q: Vector2) -> float: return maxf(dd.y(q) + 0.03, 1.91) if iskelede(dd, q) else dd.y(q) + 0.03
static func gecer(dd: Dunya, q: Vector2) -> bool: # bina içi ve su kapalı
	for b: Dictionary in dd.yakin("binalar", q, 0.5):
		if Geometry2D.is_point_in_polygon(q, b.r): return false
	var k := dd.karo(q)
	if k == null and dd.karolar.has(Dunya.hucre(q)): return false # orası daha kuruluyor
	if k and not iskelede(dd, q):
		for s: Array in k._su:
			if Geometry2D.is_point_in_polygon(q, s[0]): return false
	return true
static func kenar(dd: Dunya, q: Vector2) -> Vector2: # hedefin en yakınındaki yol kenarı
	var y := dd.yol(q, 90.0)
	if y.d == INF: return q
	var yy: Vector2 = (y.s.b - y.s.a).normalized(); var n := Vector2(-yy.y, yy.x)
	if (q - y.q).dot(n) < 0.0: n = -n
	for o: float in [y.yol.en / 2.0 + 1.1, y.yol.en / 2.0 + 0.3]:
		for s: float in [1.0, -1.0]:
			for t: float in [0.0, 3.0, -3.0, 6.0, -6.0]:
				var z: Vector2 = y.q + n * s * o + yy * t
				if gecer(dd, z) and dd.yakin("direk", z, 1.5).all(func(e: Dictionary) -> bool: return e.p.distance_to(z) > e.r + 0.5) and dd.yakin("duvarlar", z, 0.5).all(func(e: Dictionary) -> bool: return Geometry2D.get_closest_point_to_segment(z, e.a, e.b).distance_to(z) > 0.45): return z
	return y.q
