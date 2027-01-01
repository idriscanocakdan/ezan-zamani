class_name Oynayan
extends RefCounted
# Deneme oyuncusu: ışınlanmadan yürür, biner, yol tarifini izleyip sürer; süreleri ve takıldığı yerleri yazar.
# godot --headless --fixed-fps 30 --path . -- --resim=x --sunucu= --oyna=1
var n: Node # Ana
var t := 0.0
var dur := 99 # bu görevde bırak
var bas := 0.0
var adi := ""
var _gt := 0.0 # geri vites süresi
var _gy := 1.0
var _son := Vector2.INF
var _sont := 0.0
var _uz := 0.0 # hedefe en yakın uzaklık
var _uzt := 0.0
var _ok := 0.0
var _yan := 0.0
var takil := 0
var tekrar := 0
var carpma := 0
var yol := 0.0
var _once := Vector2.INF
func _init(pn: Node) -> void:
	n = pn
	n.hikaye.soyle.connect(func(s: String) -> void: if "eniden dene" in s: tekrar += 1; print("oy   ! ", s, "  ", adi))
func _adim_yaz() -> void:
	var h: Hikaye = n.hikaye; var ad := "SON" if h.bitti() else "%d.%d %s" % [h.no, h.adim, h.su_an().t]
	if ad == adi: return
	if adi: print("oy %-16s %4d sn  %5d m  takılma %d  tekrar %d  çarpma %d  kredi %d" % [adi, t - bas, yol, takil, tekrar, carpma, n.gorev.kredi])
	adi = ad; bas = t; takil = 0; tekrar = 0; carpma = 0; yol = 0.0; _uz = 1e9; _uzt = t
	if not h.bitti() and h.no >= dur:
		print("iş parça bitti"); n.get_tree().quit(); dur = 999
	if h.bitti(): print("oy BİTTİ toplam dk ", t / 60.0); print("iş bitti")
func hazir() -> bool: # hızlı benzetimde harita geride kalmasın
	var p: Vector2 = n.ben(); n.dunya.guncelle(p)
	for a in [-1, 0, 1]:
		for b in [-1, 0, 1]:
			var k := Dunya.hucre(p + Vector2(a, b) * 200.0)
			if n.dunya.karolar.has(k) and n.dunya.karolar[k] == null: return false
	return true
func her(dt: float) -> void:
	t += dt; _adim_yaz(); var h: Hikaye = n.hikaye; var p: Vector2 = n.ben()
	if _once != Vector2.INF and _once.distance_to(p) < 5.0: yol += _once.distance_to(p)
	_once = p
	h.oto = true
	if h.mini.visible: _sont = t; _uzt = t; return
	if not h.konusma.is_empty():
		_ok += dt; _sont = t; _uzt = t
		if _ok > (4.0 if h.konusma[h._kn][0] == "?" else 0.8 + h.konusma[h._kn][1].length() / 17.0): _ok = 0.0; h._harf = 999.0; h.gec()
		return
	_ok = 0.0
	if h.bitti() or h.hedefler.is_empty(): return
	if not n.ui.visible: n.yakitci.hide(); n.ui.show(); print("oy   ekran kapandı, açıldı")
	if n.ui.yakit < 0.15: n.ui.yakit = 1.0; print("oy   depo dolduruldu")
	var q := h.hedef(); var u := q.distance_to(p)
	if u < _uz - 4.0 or h.su_an().t == "takip": _uz = u; _uzt = t; _uzk = t
	if p.distance_to(_ank) > 60.0 and t - _uzk < 320.0: _ank = p; _uzt = t # yol dolanıyor, ilerliyoruz
	if n.ui.sikis: n._yola_don(); print("oy   yola dön ", adi, " ", n.dunya.c.ll(p))
	if t - _uzt > 100.0: # oyuncu burada bırakırdı
		print("oy   TAKILDI ", adi, " hedefe ", int(u), " m, yer ", n.dunya.c.ll(p), " hedef ", n.dunya.c.ll(q), " yayan ", n.yayan, " karo ", n.dunya.karo(q) != null, " rota ", n.rota.yol.size(), " i ", n.rota._i, " araba ", n.araba.p.distance_to(p), " hız ", snappedf(n.araba.hiz, 0.1), " vites ", n.araba.fizik.current_gear, " donuk ", n.araba.fizik.freeze, " zemin ", n.araba.zemin.hazir(n.araba.p), " teker ", n.araba.fizik.get_wheel_contact_count(), " yakıt ", n.ui.yakit, " açı ", snappedf(n.araba.a, 0.1))
		_uz = 1e9; _uzt = t; _uzk = t; takil += 1
		if n.yayan: n.yaya.koy(q + Vector2(0.8, 0), 0.0)
		else: n.araba.koy(q, 0.0)
		return
	if _son.distance_to(p) > 1.5: _son = p; _sont = t
	elif t - _sont > 3.0: _sont = t; _gt = 1.6; _gy = -1.0 if randf() < 0.5 else 1.0; _yan = 1.5; takil += 1; print("oy   takıldı ", adi, " ", n.dunya.c.ll(p), " yayan ", n.yayan, " u ", int(u), " rota ", n.rota.yol.size(), " i ", n.rota._i)
	var arac: bool = h.su_an().get("araba", false)
	if h.su_an().t == "foto": n.kam_a = atan2(q.x - p.x, q.y - p.y)
	if n.yayan:
		if h.eylem(): h.konus(); return
		if (arac or (n.araba_var and u > 260.0 and h.sure <= 0.0)):
			if n.araba.p.distance_to(p) > (60.0 if arac else 12.0): n._getir()
			elif n.araba.p.distance_to(p) < 3.5: n._bin(); _uz = 1e9; _uzt = t
		elif u > 450.0 and n.ui.dolmus and not n.ui.yukleniyor: n._dolmus(); _uz = 1e9; _uzt = t
	elif not arac and (u < 28.0 or u < 150.0 and n.rota.yol.size() < 2 and not n.rota.hesap) and absf(n.araba.hiz) < 1.0: n._in(); _uz = 1e9; _uzt = t
func _ileri(p: Vector2, q: Vector2, b: float) -> Vector2: # yol şeridinde b metre ilerideki nokta
	var r: Rota = n.rota
	if r.yol.size() < 2 or p.distance_to(q) < (4.0 if n.yayan else 22.0): return q
	var k := r._i; var o := Geometry2D.get_closest_point_to_segment(p, r.yol[k], r.yol[mini(k + 1, r.yol.size() - 1)])
	while k < r.yol.size() - 1:
		var l := o.distance_to(r.yol[k + 1])
		if l >= b: return o.move_toward(r.yol[k + 1], b)
		b -= l; k += 1; o = r.yol[k]
	return o
func _cizgi(y: PackedVector2Array, p: Vector2, b: float) -> Vector2:
	var k := 0; var en := INF; var o := p
	for i in y.size() - 1:
		var z := Geometry2D.get_closest_point_to_segment(p, y[i], y[i + 1])
		if z.distance_to(p) < en: en = z.distance_to(p); k = i; o = z
	while k < y.size() - 1:
		var l := o.distance_to(y[k + 1])
		if l >= b: return o.move_toward(y[k + 1], b)
		b -= l; k += 1; o = y[k]
	return o
func yuru(dt: float) -> Vector2: # dünya düzleminde yön
	var h: Hikaye = n.hikaye; var p: Vector2 = n.yaya.p; var q := h.hedef()
	if q == Vector2.INF or h.konusma.size(): return Vector2.ZERO
	var arac: bool = h.su_an().get("araba", false) or (n.araba_var and q.distance_to(p) > 260.0 and h.sure <= 0.0)
	var y: Vector2 = (n.araba.p if arac and (not n._arabaya or n.rota.yol.size() < 2 or n.araba.p.distance_to(p) < 24.0) else _ileri(p, q, 2.2)) - p
	if h.su_an().t == "gizli": # nöbetçi bu yana bakarken bekle
		for k: Dictionary in h._bek:
			var g: Vector2 = p - k.p; var fy := Vector2(sin(k.n.rotation.y), cos(k.n.rotation.y))
			if g.length() < 14.0 and absf(fy.angle_to(g)) < 1.0: _sont = t; return g.normalized() if g.length() < 10.0 and h._gor > 0.1 else Vector2.ZERO
	_yan -= dt
	if _yan > 0.0: y = y.rotated(1.5 * _gy)
	return y.normalized()
func sur(dt: float) -> Dictionary:
	var g := {"gaz": 0.0, "fren": 0.0, "yon": 0.0, "el": false, "drift": false, "korna": false}
	var h: Hikaye = n.hikaye; var a: Araba = n.araba; var q := h.hedef()
	if q == Vector2.INF or h.konusma.size(): g.fren = 1.0 if a.hiz > 0.5 else 0.0; g.el = true; return g
	if a.carpma > 3.0: carpma += 1
	_gt -= dt
	if _gt > 0.0: g.fren = 1.0; g.yon = _gy; return g
	var s := h.su_an(); var b := 3.4 + maxf(0.0, a.hiz) * 0.6; var z := _ileri(a.p, q, b); var z2 := _ileri(a.p, q, b * 2.4); var v := 15.0
	if s.t in ["takip", "yaris"] and h._rakip:
		z = _cizgi(h._ry, a.p, b); z2 = _cizgi(h._ry, a.p, b * 2.4)
		if s.t == "takip": v = clampf((q.distance_to(a.p) - 25.0) * 0.6, 0.0, 15.0)
	var f := Vector2(sin(a.a), cos(a.a)); var y := (z - a.p).normalized(); var ac := f.angle_to(y); var ac2 := absf(f.angle_to((z2 - a.p).normalized()))
	g.yon = clampf(ac * 2.0, -1.0, 1.0)
	v = minf(v, 15.0 / (1.0 + ac2 * 2.6)); var u := q.distance_to(a.p)
	if not s.get("araba", false) or s.t == "git": v = minf(v, 2.0 + u * 0.28)
	if not s.get("araba", false) and u < 24.0: v = 0.0
	if absf(ac) > 2.2 and u > 9.0: g.fren = 1.0; g.yon = -signf(ac); return g # geri manevra
	if a.hiz < v - 0.5: g.gaz = 1.0
	elif a.hiz > v + 1.0: g.fren = 1.0
	if v == 0.0: g.el = true; g.fren = 1.0 if a.hiz > 0.6 else 0.0
	return g
var _ank := Vector2.INF
var _uzk := 0.0
