class_name Harita
extends Control
# Türkiye haritası: il, ilçe, mahalle ve köyler cihazda durur. Kaydır, yakınlaş, dokun.
const TON := ["#f3e3c3", "#efd9b4", "#f6ead2", "#ead2ab", "#f1dfbe"]
var il := [] # {ad, n:[PackedVector2Array], t:[PackedInt32Array], k:Rect2}
var ilce := []
var yer := [] # [ad, düzey, üst, x, y, sade ad, sade üst]
var m := Vector2(37.2854, 0)
var k := 210.0
var igne := Vector2.INF
var secili := {}
var hazir := false
var _p := {}
var _kaydi := false
var f: Font
signal secildi(y: Dictionary)

static func my(la: float) -> float: return -rad_to_deg(log(tan(PI / 4 + deg_to_rad(la) / 2)))
static func enlem(y: float) -> float: return rad_to_deg(2.0 * atan(exp(-deg_to_rad(y))) - PI / 2)
static func sade(s: String) -> String:
	s = s.replace("İ", "i").replace("I", "ı").to_lower()
	for q: String in ["ıi", "şs", "ğg", "üu", "öo", "çc", "âa", "îi", "ûu"]: s = s.replace(q[0], q[1])
	var o := ""
	for h in s: o += h if (h >= "a" and h <= "z") or (h >= "0" and h <= "9") else " "
	return " ".join(o.split(" ", false))

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); f = load("res://gorsel/Overpass.ttf"); m.y = my(41.05); clip_contents = true
	WorkerThreadPool.add_task(_yukle)

func _yukle() -> void:
	var t: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://veri/turkiye.json"))
	var oku := func(l: Array, dolu: bool) -> Array:
		var o := []
		for i: Dictionary in l:
			var e := {"ad": i.ad, "n": [], "t": [], "k": Rect2()}
			for h: Array in i.h:
				var p := PackedVector2Array()
				for a in range(0, h.size(), 2):
					var q := Vector2(h[a] / 1000.0, my(h[a + 1] / 1000.0))
					if p.is_empty() or p[-1] != q: p.append(q)
				if p.size() > 1 and p[0] == p[-1]: p.remove_at(p.size() - 1)
				if p.size() < 3: continue
				var b := Rect2(p[0], Vector2.ZERO)
				for q in p: b = b.expand(q)
				e.k = b if e.n.is_empty() else e.k.merge(b)
				if dolu: e.t.append(Geometry2D.triangulate_polygon(p))
				p.append(p[0]); e.n.append(p)
			o.append(e)
		return o
	var a: Array = oku.call(t.il, true)
	var b: Array = oku.call(t.ilce, false)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://veri/yerler.json"))
	var u: Array = d.ust.map(sade)
	var y := []
	for q: Array in d.yer: y.append([q[0], int(q[1]), d.ust[int(q[2])], q[4] / 1e4, my(q[3] / 1e4), sade(q[0]), u[int(q[2])]])
	y.sort_custom(func(p: Array, r: Array) -> bool: return p[1] < r[1])
	_bitti.call_deferred(a, b, y)
func _bitti(a: Array, b: Array, y: Array) -> void: il = a; ilce = b; yer = y; hazir = true; queue_redraw()

func ara(s: String) -> Array: # [{ad, ust, la, lo}]
	var w := Array(sade(s).split(" ", false)).filter(func(x: String) -> bool: return not x in ["mahallesi", "mahalle", "mah", "sokak", "sokagi", "sk", "cadde", "caddesi", "cad", "ilcesi", "ili"])
	if w.is_empty(): return []
	var q := " ".join(w)
	var b := []
	for p: Array in yer:
		var t: String = " " + p[5]
		var ilk := false
		var hep := true
		for x: String in w:
			var v := t.contains(" " + x)
			ilk = ilk or v
			if not v and not (" " + str(p[6])).contains(" " + x): hep = false; break
		if ilk and hep: b.append([(0 if p[5] == q or p[5] == q + " mahallesi" or p[5] in w else 10) + p[1], p])
		if b.size() > 400: break
	b.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var o := []
	var g := {}
	for x: Array in b:
		var t: String = str(x[1][5]).trim_suffix(" mahallesi") + x[1][6]
		if not g.has(t): g[t] = true; o.append(_soz(x[1]))
		if o.size() > 5: break
	return o
func _soz(p: Array) -> Dictionary: return {"ad": p[0], "ust": p[2], "la": enlem(p[4]), "lo": p[3], "duzey": p[1]}
func yakin(q: Vector2, a: int, b: int) -> Dictionary:
	var e := {}
	var d := INF
	for p: Array in yer:
		if p[1] < a or p[1] > b: continue
		var u: float = (p[3] - q.x) ** 2 + (p[4] - q.y) ** 2
		if u < d: d = u; e = {"p": p}
	return _soz(e.p) if e else {}

func git(y: Dictionary, kk := 2600.0) -> void: m = Vector2(y.lo, my(y.la)); igne = m; k = maxf(k, kk); secili = y; queue_redraw()
func _yakinlas(o: float, n: Vector2) -> void:
	var y := clampf(k * o, 20.0, 60000.0)
	m += (n - size / 2) * (1 / k - 1 / y); k = y; queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed: _p[e.index] = e.position; _kaydi = _p.size() > 1
		else:
			if _p.has(e.index) and not _kaydi: _dokun(e.position)
			_p.erase(e.index)
	elif e is InputEventScreenDrag and _p.has(e.index):
		if _p.size() == 1:
			if (e.position - _p[e.index]).length() > 9.0 or _kaydi: m -= (e.position - _p[e.index]) / k; _p[e.index] = e.position; _kaydi = true; queue_redraw()
		else:
			var v := _p.values(); var d0: float = v[0].distance_to(v[1]); _p[e.index] = e.position; v = _p.values()
			_yakinlas(v[0].distance_to(v[1]) / maxf(d0, 1.0), (v[0] + v[1]) / 2); _kaydi = true
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _yakinlas(1.25 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8, e.position)

func _dokun(n: Vector2) -> void:
	if not hazir: return
	var q := m + (n - size / 2) / k
	if k < 900.0:
		var y := yakin(q, 1, 1)
		if y: git(y, 1100.0); secildi.emit(y)
		return
	var y := yakin(q, 1, 3); y.la = enlem(q.y); y.lo = q.x; igne = q; secili = y; queue_redraw(); secildi.emit(y)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#9fcbe0"))
	if not hazir: draw_string(f, size / 2 - Vector2(110, 0), "Türkiye açılıyor", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("#3c2410")); return
	var g := Rect2(m - size / 2 / k, size / k)
	draw_set_transform(size / 2 - m * k, 0, Vector2(k, k))
	for i in il.size():
		if not g.intersects(il[i].k): continue
		for h in il[i].n.size():
			if il[i].t[h].size(): RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), il[i].t[h], il[i].n[h].slice(0, -1), PackedColorArray([Color(TON[i * 7 % 5])]))
	if k > 110.0:
		for e: Dictionary in ilce:
			if not g.intersects(e.k): continue
			for h: PackedVector2Array in e.n: draw_polyline(h, Color(0.48, 0.33, 0.16, 0.38), 1.2 / k)
	for e: Dictionary in il:
		if not g.intersects(e.k): continue
		for h: PackedVector2Array in e.n: draw_polyline(h, Color("#8a5a2b"), (2.2 if k > 110.0 else 1.2) / k)
	draw_set_transform(Vector2.ZERO)
	var goster := [0] if k < 110.0 else ([0, 1] if k < 900.0 else ([1, 2] if k < 3500.0 else [1, 2, 3]))
	var kul := []
	for p: Array in yer:
		if not p[1] in goster or not g.has_point(Vector2(p[3], p[4])): continue
		var n := (Vector2(p[3], p[4]) - m) * k + size / 2
		var b := 22 if p[1] == goster[0] else 17
		var r := Rect2(n - Vector2(str(p[0]).length() * b * 0.28, b * 0.6), Vector2(str(p[0]).length() * b * 0.56, b * 1.2))
		var bos := true
		for q: Rect2 in kul:
			if q.intersects(r): bos = false; break
		if not bos: continue
		kul.append(r)
		var w := f.get_string_size(p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, b).x
		draw_string_outline(f, n + Vector2(-w / 2, b * 0.36), p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, b, 7, Color("#fffaee")); draw_string(f, n + Vector2(-w / 2, b * 0.36), p[0], HORIZONTAL_ALIGNMENT_LEFT, -1, b, Color("#3c2410") if b == 22 else Color("#5f4020"))
		if kul.size() > 90: break
	if igne != Vector2.INF:
		var n := (igne - m) * k + size / 2
		draw_circle(n - Vector2(0, 26), 15, Color("#d3202a"), true, -1, true); draw_colored_polygon(PackedVector2Array([n, n + Vector2(-12, -18), n + Vector2(12, -18)]), Color("#d3202a")); draw_circle(n - Vector2(0, 26), 6, Color.WHITE, true, -1, true)
