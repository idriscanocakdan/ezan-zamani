class_name Arayuz
extends Control
# Dokunmatik göstergeler. Renkler sokak tabelasından: emaye mavisi, beyaz, taksi sarısı.
const MAVI := Color("#123a8c")
const SARI := Color("#ffc71f")
const CAM := Color(0.05, 0.10, 0.20, 0.58)
var d: Dunya
var ar: Araba
var canli: Canli
var sokak := ""
var yer := ""
var saat := ""
var hava := ""
var yakit := 1.0
var ileti := ""
var ileti_t := 0.0
var yukleniyor := true
var rota: Rota
var gorev: Gorev
var trafik: Trafik
var flas := 0.0
var kanal := "Radyo"
var g := {"gaz": 0.0, "fren": 0.0, "yon": 0.0, "el": false, "drift": false, "korna": false}
var _parmak := {}
var f: Font
var yaya := false
var eylem := ""
var dolmus := ""
var benp := Vector2.ZERO
var bena := 0.0
var hik: Hikaye
var araba_var := false
var joy := Vector2.ZERO
var kos := false
var bak := Vector2.ZERO # kamera sürüklemesi
var _joy_i := -1
var _joy_o := Vector2.ZERO
signal dugme(ad: String)

func _ready() -> void: f = load("res://gorsel/Overpass.ttf"); set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE

func _kutular() -> Dictionary:
	var w := size.x
	var h := size.y
	if yaya:
		var o := {"kos": Rect2(w - 150, h - 160, 116, 116), "zipla": Rect2(w - 142, h - 278, 100, 100), "nereye": Rect2(28, 212, 168, 56), "menu": Rect2(w - 104, 24, 80, 72)}
		if eylem: o["eylem"] = Rect2(w - 290, h - 190, 124, 124)
		if dolmus: o["dolmus"] = Rect2(28, 280, 168, 56)
		if araba_var: o["getir"] = Rect2(28, 348, 168, 56)
		if katla_t > 0.0: o["katla"] = Rect2(w / 2 - 190, 276, 380, 60)
		return o
	var o := {"sol": Rect2(28, h - 176, 128, 142), "sag": Rect2(168, h - 176, 128, 142), "fren": Rect2(w - 290, h - 156, 124, 122), "gaz": Rect2(w - 152, h - 224, 120, 190),
		"drift": Rect2(w - 290, h - 236, 124, 66), "el": Rect2(w - 378, h - 124, 74, 74), "menu": Rect2(w - 104, 24, 80, 72), "korna": Rect2(w - 194, 24, 80, 72), "bakis": Rect2(w - 284, 24, 80, 72), "radyo": Rect2(w - 284, 106, 260, 54), "nereye": Rect2(28, 256, 168, 58), "in": Rect2(28, 326, 168, 58), "yakit": Rect2(28, 208, 168, 34)}
	if sikis: o["kurtar"] = Rect2(w / 2 - 110, h - 300, 220, 64)
	if gorev.rol: o["birak"] = Rect2(28, 400, 168, 54)
	if katla_t > 0.0: o["katla"] = Rect2(w / 2 - 190, 276, 380, 60)
	return o

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or yukleniyor: _parmak.clear(); return
	e = make_input_local(e)
	if e is InputEventScreenDrag and not yaya and not _parmak.has(e.index): bak += e.relative; return # sürerken etrafa bak
	if (e is InputEventScreenDrag or e is InputEventScreenTouch): _nerede[e.index] = e.position
	if yaya and e is InputEventScreenDrag:
		if e.index == _joy_i:
			joy = ((e.position - _joy_o) / 70.0).limit_length(1.0)
			if joy.length() > 0.5: _ogren("yuru")
			return
		if not _parmak.has(e.index): bak += e.relative; _ogren("bak"); return
	if e is InputEventScreenTouch:
		if e.index == _joy_i and not e.pressed: _joy_i = -1; joy = Vector2.ZERO; return
		if e.pressed:
			for k: String in _kutular():
				if _kutular()[k].grow(8).has_point(e.position):
					_parmak[e.index] = k
					if k == "el": g.el = not g.el
					elif k == "zipla": zipla = true
					elif k == "kos": kos = not kos; _ogren("kos")
					elif k in ["menu", "katla", "kurtar", "birak", "bakis", "radyo", "nereye", "yakit", "in", "eylem", "dolmus", "getir"]: dugme.emit(k)
			if yaya and not _parmak.has(e.index) and e.position.x < size.x * 0.45 and e.position.y > size.y * 0.5: _joy_i = e.index; _joy_o = e.position; joy = Vector2.ZERO
		else: _parmak.erase(e.index)
	elif e is InputEventScreenDrag and _parmak.get(e.index, "") in ["sol", "sag", "gaz", "fren"]:
		if _parmak[e.index] in ["sol", "sag"]: _parmak[e.index] = "sol" if e.position.x < _dir_orta() else "sag" # direksiyon parmağı bırakılana kadar direksiyondur
		else:
			for k: String in ["gaz", "fren"]:
				if _kutular()[k].grow(8).has_point(e.position): _parmak[e.index] = k

var deneme_yon := 0.0
var zipla := false
static var ters: bool = Kayit.al("kam_ters", false)
var _nerede := {} # parmakların son yeri
func _dir_orta() -> float: var K := _kutular(); return (K.sol.end.x + K.sag.position.x) / 2.0
func _direksiyon() -> float: # oransal: oka ne kadar dıştan basarsan o kadar kırar
	for i: int in _parmak:
		if _parmak[i] in ["sol", "sag"]:
			var x: float = ((_nerede.get(i, Vector2.ZERO) as Vector2).x - _dir_orta()) / 100.0
			return signf(x) * pow(clampf((absf(x) - 0.06) / 0.94, 0.0, 1.0), 1.25)
	return 0.0
func yon() -> Vector2: # yürüyüş: x sağa, y ileri
	var t := func(k: Key) -> float: return 1.0 if Input.is_physical_key_pressed(k) else 0.0
	var v := Vector2(t.call(KEY_D) + t.call(KEY_RIGHT) - t.call(KEY_A) - t.call(KEY_LEFT), t.call(KEY_W) + t.call(KEY_UP) - t.call(KEY_S) - t.call(KEY_DOWN))
	if v != Vector2.ZERO: return v.limit_length(1.0)
	var j := Vector2(joy.x, -joy.y); var b := j.length()
	return j / b * clampf((b - 0.14) / 0.80, 0.0, 1.0) if b > 0.14 else Vector2.ZERO # parmak titremesi yürütmesin
func sifirla() -> void: _parmak.clear(); _joy_i = -1; joy = Vector2.ZERO; eylem = ""; dolmus = ""; g.el = false
func _yuvarlak(r: Rect2, t: String, c: Color, b := 24) -> void:
	draw_circle(r.get_center(), r.size.x / 2, c, true, -1, true); draw_circle(r.get_center(), r.size.x / 2, Color(1, 1, 1, 0.8), false, 3, true); _yaz(t, r.get_center(), b)
func _gorev_satiri(orta: float) -> void:
	var s := hik.satir() if gorev.rol == "" else ""
	if s == "": return
	var b := 20; var en := size.x - (60.0 if orta > 0.0 else 520.0)
	while b > 13 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x + 36 > en: b -= 1
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x + 36; var r := Rect2(size.x / 2 - w / 2, 222 + orta, w, 42)
	_kut(r, SARI if hik.sure <= 0.0 or hik.sure > 10.0 else Color("#ff8a5c"), 10); _yaz(s, r.get_center(), b, Color("#101828"))
func _yaya_ciz(K: Dictionary, orta: float) -> void:
	_yuvarlak(K.zipla, "Zıpla", CAM)
	_yuvarlak(K.kos, "Koş", SARI.darkened(0.1) if kos else CAM)
	if eylem: _yuvarlak(K.eylem, eylem, Color(MAVI, 0.9))
	_kut(K.nereye, Color(MAVI, 0.82), 22, 0, Color.WHITE); _yaz("Nereye?" if rota.hedef == Vector2.INF else "Tarifi bitir", K.nereye.get_center(), 22)
	if dolmus: _kut(K.dolmus, SARI, 22, 0, Color.WHITE); _yaz(dolmus, K.dolmus.get_center(), 19, Color("#101828"))
	if araba_var: _kut(K.getir, CAM, 22, 0, Color.WHITE); _yaz("Arabayı getir", K.getir.get_center(), 19)
	var o := _joy_o if _joy_i >= 0 else Vector2(150, size.y - 140); draw_circle(o, 78, CAM, true, -1, true); draw_circle(o, 78, Color(1, 1, 1, 0.5), false, 2, true); draw_circle(o + joy * 52.0, 34, Color(1, 1, 1, 0.85), true, -1, true)
	_ortak(K); _kut(Rect2(size.x - 284, 24, 168, 42), SARI, 10); _yaz("%d kredi" % gorev.kredi, Vector2(size.x - 200, 45), 20, Color("#101828"))
# Menü düğmesi, reklamla ikiye katlama ve ilk kullanımda ipuçları
var sikis := false # araba sıkıştı: "Yola dön" çıkar
var katla := 0
var katla_t := 0.0
var _ogr: Array = Kayit.al("ogrendi", [])
func _ogren(k: String) -> void:
	if not _ogr.has(k): _ogr.append(k); Kayit.yaz("ogrendi", _ogr)
func _ortak(K: Dictionary) -> void:
	var m: Rect2 = K.menu; _kut(m, CAM, 20, 2, Color(1, 1, 1, 0.5))
	for i in 3: draw_rect(Rect2(m.get_center() + Vector2(-17, -14 + i * 12), Vector2(34, 5)), Color.WHITE)
	if K.has("katla"): _kut(K.katla, Color("#0b6b4f"), 16, 2); _yaz("Reklam izle, %d kredi daha kazan" % katla, K.katla.get_center(), 20)
	var t := ""; var p := Vector2.ZERO
	if yaya:
		if not _ogr.has("yuru"): t = "Bu çubukla yürü"; p = Vector2(170, size.y - 250)
		elif not _ogr.has("bak"): t = "Etrafına bakmak için ekranı sürükle"; p = Vector2(size.x * 0.66, size.y * 0.62)
		elif not _ogr.has("kos"): t = "Hızlanmak için Koş"; p = K.kos.get_center() + Vector2(-50, -96)
	elif not _ogr.has("gaz"): t = "Basılı tut, araba gitsin"; p = Vector2(size.x - 170, K.gaz.position.y - 34)
	elif not _ogr.has("yon"): t = "Oklarla dön"; p = Vector2(162, size.y - 206)
	elif not _ogr.has("fren"): t = "Fren, durunca geri vites"; p = Vector2(size.x - 420, size.y - 190)
	if t == "": return
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 40; p.x = clampf(p.x, w / 2 + 12, size.x - w / 2 - 12); p.y += sin(Time.get_ticks_msec() * 0.005) * 4.0
	_kut(Rect2(p - Vector2(w / 2, 24), Vector2(w, 48)), SARI, 12); _yaz(t, p, 21, Color("#101828"))
func oku() -> Dictionary:
	var b := _parmak.values()
	var t := func(k: Key) -> bool: return Input.is_physical_key_pressed(k)
	g.gaz = 1.0 if "gaz" in b or t.call(KEY_UP) or t.call(KEY_W) else 0.0
	g.fren = 1.0 if "fren" in b or t.call(KEY_DOWN) or t.call(KEY_S) else 0.0
	g.yon = clampf(deneme_yon + _direksiyon() + (1.0 if t.call(KEY_RIGHT) or t.call(KEY_D) else 0.0) - (1.0 if t.call(KEY_LEFT) or t.call(KEY_A) else 0.0), -1.0, 1.0)
	g.drift = "drift" in b or t.call(KEY_SPACE); g.korna = "korna" in b or t.call(KEY_H)
	if g.gaz > 0.0 and g.el: g.el = false
	for k: String in ["gaz", "yon", "fren"]:
		if g[k] != 0.0: _ogren(k)
	return g

func _kut(r: Rect2, c: Color, yc := 16, kenar := 0, kc := Color.WHITE) -> void:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(yc); s.set_border_width_all(kenar); s.border_color = kc; s.anti_aliasing = true
	draw_style_box(s, r)
func _yaz(t: String, o: Vector2, b: int, c := Color.WHITE, orta := true) -> void:
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x
	draw_string(f, o + Vector2(-w / 2 if orta else 0.0, b * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, b, c)
func _ok(m: Vector2, s: float) -> void: draw_polyline(PackedVector2Array([m + Vector2(-12 * s, -24), m + Vector2(12 * s, 0), m + Vector2(-12 * s, 24)]), Color.WHITE, 7, true)

func _draw() -> void:
	if yukleniyor:
		draw_rect(Rect2(Vector2.ZERO, size).grow(300), MAVI)
		_yaz(yer.split(",")[0], size / 2 - Vector2(0, 40), 64); _yaz("Sokaklar, binalar ve hava hazırlanıyor", size / 2 + Vector2(0, 26), 24)
		for i in 7: draw_rect(Rect2(size.x / 2 - 190 + i * 56 - fmod(Time.get_ticks_msec() * 0.1, 56.0) + 28, size.y / 2 + 76, 34, 8), Color.WHITE)
		return
	var b := _parmak.values()
	var K := _kutular()
	var dik := size.y > size.x
	var alt := size.y - (250.0 if dik else 0.0)
	var orta := (230.0 if yaya else 410.0) if dik else 0.0
	_gorev_satiri(orta)
	if yaya:
		_yaya_ciz(K, orta); if rota.hedef != Vector2.INF: _tarif()
		_tabela_ciz(dik); _harita(Vector2(112, 112), 84.0); _ileti_ciz(orta); return
	for k: String in ["sol", "sag", "fren", "gaz", "drift", "el", "korna", "bakis", "radyo", "nereye", "in"]:
		var on: bool = k in b or (k == "el" and g.el)
		var c := CAM if not k in ["gaz", "nereye"] else Color(MAVI, 0.82)
		_kut(K[k], SARI if on else c, 22 if k != "el" else 37, 3 if k == "gaz" else 0, Color(1, 1, 1, 0.75))
	_ok(K.sol.get_center(), -1); _ok(K.sag.get_center(), 1)
	_yaz("Fren", K.fren.get_center(), 24); _yaz("Gaz", K.gaz.get_center(), 28); _yaz("Drift", K.drift.get_center(), 22); _yaz("P", K.el.get_center(), 30)
	_yaz("Korna", K.korna.get_center(), 19); _yaz("Bakış", K.bakis.get_center(), 19); _ortak(K)
	_yaz("Nereye?" if rota.hedef == Vector2.INF else "Tarifi bitir", K.nereye.get_center(), 22); _yaz("Arabadan in", K["in"].get_center(), 21)
	if K.has("kurtar"): _kut(K.kurtar, SARI, 18, 2); _yaz("Yola dön", K.kurtar.get_center(), 24, Color("#101828"))
	if K.has("birak"): _kut(K.birak, Color("#8a2b2b"), 22); _yaz("İşi bırak", K.birak.get_center(), 22)
	_kut(Rect2(size.x - 228, 170, 204, 42), SARI, 10); _yaz("%d kredi" % gorev.kredi, Vector2(size.x - 126, 191), 20, Color("#101828"))
	var gs := gorev.satir()
	if gs:
		var gw := f.get_string_size(gs, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 36
		var gr := Rect2(size.x / 2 - gw / 2, 222 + orta, gw, 40)
		_kut(gr, gorev.renk(), 10); _yaz(gs, gr.get_center(), 19)
		if gorev.cubuk() > 0.01: _kut(Rect2(gr.position + Vector2(0, 46), Vector2(gw, 12)), CAM, 6); _kut(Rect2(gr.position + Vector2(0, 46), Vector2(maxf(12, gw * gorev.cubuk()), 12)), Color("#ff4d4d"), 6)
	_yaz(kanal, K.radyo.get_center(), 18)
	if rota.hedef != Vector2.INF: _tarif()
	_tabela_ciz(dik)
	# hız
	_yaz(str(roundi(absf(ar.hiz) * 3.6)), Vector2(size.x / 2, alt - 76), 76); _yaz("km/sa", Vector2(size.x / 2, alt - 30), 19)
	var lm := Vector2(size.x / 2 + (96 if dik else 128), alt - 70)
	var asti := absf(ar.hiz) * 3.6 > trafik.limit * 1.1
	draw_circle(lm, 36, Color("#d3202a"), true, -1, true); draw_circle(lm, 27, SARI if asti else Color.WHITE, true, -1, true); _yaz(str(trafik.limit), lm, 24, Color("#101828"))
	if trafik.eds_m > 0.0:
		var hz := absf(ar.hiz) * 3.6 > trafik.eds_limit * 1.1
		var er := Rect2(size.x / 2 - 130, alt - 196, 260, 46)
		_kut(er, Color("#d3202a") if hz else Color("#101828"), 10); _yaz("EDS %s · sınır %d" % [_uz(maxf(10, trafik.eds_m)), trafik.eds_limit], er.get_center(), 20)
	if flas > 0.0: draw_rect(Rect2(Vector2.ZERO, size).grow(300), Color(1, 1, 1, minf(1.0, flas * 2.5)))
	_harita(Vector2(112, 112), 84.0)
	var yr := Rect2(28, 212, 168, 26)
	_kut(yr, CAM, 8); _kut(Rect2(yr.position, Vector2(maxf(16, yr.size.x * yakit), 26)), Color("#2f8f5b") if yakit > 0.2 else Color("#d3202a"), 8); _yaz("Yakıt", yr.get_center(), 16)
	_ileti_ciz(orta)
func _tabela_ciz(dik: bool) -> void:
	var sb := 30
	while dik and sb > 15 and f.get_string_size(sokak, HORIZONTAL_ALIGNMENT_LEFT, -1, sb).x > 190: sb -= 1
	var sw := maxf(f.get_string_size(sokak, HORIZONTAL_ALIGNMENT_LEFT, -1, sb).x, f.get_string_size(yer, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x) + 52
	var r := Rect2(size.x / 2 - sw / 2, 20, sw, 76)
	_kut(r.grow(4), MAVI, 10); _kut(r, MAVI, 8, 3)
	_yaz(sokak, r.position + Vector2(sw / 2, 30), sb); _yaz(yer, r.position + Vector2(sw / 2, 58), 17, Color("#cfdcfa"))
	_yaz(saat + ("   " + hava if hava else ""), Vector2(size.x / 2, 118), 19)
func _ileti_ciz(orta: float) -> void:
	if ileti_t > 0.0: var iw := f.get_string_size(ileti, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 40; _kut(Rect2(size.x / 2 - iw / 2, 168 + orta, iw, 46), Color("#101828"), 10); _yaz(ileti, Vector2(size.x / 2, 191 + orta), 20)

func _tarif() -> void:
	var r := Rect2(216, 24 if size.x > size.y else 136, 250, 112)
	_kut(r, Color("#0b6b4f"), 12)
	if rota.siradaki.is_empty(): _yaz("Yol hesaplanıyor", r.get_center(), 20); return
	var s := rota.siradaki
	var o := r.position + Vector2(46, 56)
	var y: String = s.yon
	if y == "var": draw_circle(o, 17, Color.WHITE, false, 7, true); draw_circle(o, 5, Color.WHITE, true, -1, true)
	else:
		var z := -1.0 if y == "sol" else 1.0
		var n := PackedVector2Array([Vector2(-10, 26), Vector2(-10, -8), Vector2(12, -8)]) if y != "u" else PackedVector2Array([Vector2(-12, 26), Vector2(-12, -14), Vector2(10, -14), Vector2(10, 8)])
		var u := PackedVector2Array([Vector2(10, -22), Vector2(28, -8), Vector2(10, 6)]) if y != "u" else PackedVector2Array([Vector2(-3, 4), Vector2(10, 22), Vector2(23, 4)])
		for i in n.size(): n[i] = o + n[i] * Vector2(z, 1)
		for i in u.size(): u[i] = o + u[i] * Vector2(z, 1)
		draw_polyline(n, Color.WHITE, 8, true); draw_colored_polygon(u, Color.WHITE)
	_yaz(_uz(s.m) if s.m > 0.0 else "U dönüşü", r.position + Vector2(92, 30), 28, Color.WHITE, false)
	var a: String = s.ad if s.ad else "İsimsiz yol"
	while f.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x > 150 and a.length() > 4: a = a.left(-2)
	_yaz(a, r.position + Vector2(92, 60), 17, Color.WHITE, false); _yaz("Kalan " + _uz(rota.kalan), r.position + Vector2(92, 88), 16, Color("#c9f0e0"), false)
static func _uz(m: float) -> String: return "%d m" % (roundi(m / 10.0) * 10) if m < 1000.0 else "%.1f km" % (m / 1000.0)

func _harita(m: Vector2, R: float) -> void:
	draw_circle(m, R + 4, Color.WHITE, true, -1, true); draw_circle(m, R, Color("#ded9cd"), true, -1, true)
	var o := R / 105.0
	var c := cos(bena - PI); var s := sin(bena - PI)
	var T := func(p: Vector2) -> Vector2: var q := (p - benp) * o; return Vector2(q.x * c - q.y * s, q.x * s + q.y * c)
	var L := d.yakin("yollar_i", benp, 105.0)
	for tur in 2:
		for e: Dictionary in L:
			var bu: bool = e.yol.tur in Karo.ANA
			if (tur == 1) != bu: continue
			var a: Vector2 = T.call(e.a); var z: Vector2 = T.call(e.b)
			var q := Geometry2D.segment_intersects_circle(a, z, Vector2.ZERO, R)
			var ica := a.length() < R; var icz := z.length() < R
			if not ica and q < 0.0: continue
			if not ica: a = a.lerp(z, q)
			if not icz:
				var q2 := Geometry2D.segment_intersects_circle(z, a, Vector2.ZERO, R)
				if q2 < 0.0: continue
				z = z.lerp(a, q2)
			draw_line(m + a, m + z, SARI if bu else Color.WHITE, 1.5 if e.yol.yaya else maxf(3.0, e.yol.en * o), true)
	for k in rota.yol.size() - 1:
		if rota.yol[k].distance_to(benp) > 400.0 and rota.yol[k + 1].distance_to(benp) > 400.0: continue
		var a: Vector2 = T.call(rota.yol[k]); var z: Vector2 = T.call(rota.yol[k + 1])
		var n := maxi(1, ceili(a.distance_to(z) / 6.0))
		for b in n:
			var x := a.lerp(z, float(b) / n); var y := a.lerp(z, float(b + 1) / n)
			if x.length() < R and y.length() < R: draw_line(m + x, m + y, Color("#1f5fff"), 5, true)
	for u: Dictionary in canli.liste():
		var q: Vector2 = T.call(u.p)
		if q.length() < R - 4: draw_circle(m + q, 6, Color("#d3202a") if u.rol & 4 else (Color("#8a5a00") if u.rol & 1 else MAVI), true, -1, true)
	if gorev.durum.has("yer"):
		var q: Vector2 = T.call(d.c.xz(gorev.durum.yer[0], gorev.durum.yer[1])); draw_circle(m + q.limit_length(R - 8), 8, Color("#d3202a"), true, -1, true)
	for k: Variant in d.karolar.values():
		if k == null: continue
		for e: Dictionary in k.eds:
			var q: Vector2 = T.call(e.p)
			if q.length() < R - 6: draw_rect(Rect2(m + q - Vector2(5, 5), Vector2(10, 10)), Color("#101828")); draw_circle(m + q, 2.5, SARI)
	var ht := hik.hedef()
	if ht != Vector2.INF: draw_circle(m + T.call(ht).limit_length(R - 9), 9, SARI, true, -1, true); draw_circle(m + T.call(ht).limit_length(R - 9), 9, Color("#101828"), false, 2, true)
	if yaya and araba_var: draw_rect(Rect2(m + T.call(ar.p).limit_length(R - 9) - Vector2(6, 6), Vector2(12, 12)), MAVI)
	var is_ := d.istasyon(benp)
	if is_ != Vector2.INF and not yaya:
		var q: Vector2 = T.call(is_); q = q.limit_length(R - 10); draw_circle(m + q, 9, Color("#0b6b4f"), true, -1, true); _yaz("Y", m + q, 12)
	draw_colored_polygon(PackedVector2Array([m + Vector2(0, -11), m + Vector2(8, 9), m + Vector2(0, 4), m + Vector2(-8, 9)]), Color("#d3202a"))
