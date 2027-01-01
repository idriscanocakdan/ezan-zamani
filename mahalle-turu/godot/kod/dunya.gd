class_name Dunya
extends Node3D
# Karoları indirir, kurdurur, sahneye koyar; uzaktakileri bırakır.
const ZN := 8192.0 * 256.0
var c: Cografya
var sunucu: String
var karolar := {}   # Vector2i -> Karo | null (yükleniyor)
var dugum := {}
var pik := {}       # yükseklik karoları
var nesil := 0
signal geldi(k: Vector2i)
var dilimli := "--dilimli" in OS.get_cmdline_user_args() # denemede tarayıcı gibi kurar
var _kuran := false

func sifirla(pc: Cografya) -> void:
	nesil += 1; c = pc
	for d: Node in dugum.values(): d.queue_free()
	karolar.clear(); dugum.clear(); pik.clear()

func _indir(url: String) -> Array:
	if url.begins_with("/"): return [] # sunucusuz deneme
	for dene in 3:
		var h := HTTPRequest.new(); add_child(h); h.timeout = 90.0; h.use_threads = OS.has_feature("threads")
		if h.request(url) != OK: h.queue_free(); return []
		var r: Array = await h.request_completed
		h.queue_free()
		if r[0] == HTTPRequest.RESULT_SUCCESS and r[1] == 200: return [r[3]]
		await get_tree().create_timer(1.5 * (dene + 1)).timeout
	return []

func _piksel(x: float, z: float) -> Vector2:
	if c == null: return Vector2.ZERO # oyun kapanırken
	var l := c.ll(Vector2(x, z))
	return Vector2((l.y + 180.0) / 360.0 * ZN - 0.5, (1.0 - asinh(tan(deg_to_rad(l.x))) / PI) / 2.0 * ZN - 0.5)

func _ham(u: int, v: int, d: Dictionary) -> float:
	var k := Vector2i(floori(u / 256.0), floori(v / 256.0))
	var b: Variant = d.get(k)
	if b == null: return NAN
	var o := ((v - k.y * 256) * 256 + u - k.x * 256) * 3
	return b[o] * 256.0 + b[o + 1] + b[o + 2] / 256.0 - 32768.0

func _yuk(x: float, z: float, d: Dictionary) -> float: # çatı gürültüsünü süzmek için ~45 m yumuşatma
	var p := _piksel(x, z)
	var iu := floori(p.x)
	var iv := floori(p.y)
	var s := 0.0
	var w := 0.0
	for a in range(-4, 6):
		for b in range(-4, 6):
			var q := _ham(iu + a, iv + b, d)
			if is_nan(q): continue
			var g := exp(-((iu + a - p.x) ** 2 + (iv + b - p.y) ** 2) / 5.0)
			s += maxf(q, -3.0) * g; w += g
	return s / w if w > 0.0 else 0.0

func iste(k: Vector2i) -> bool:
	while karolar.has(k) and karolar[k] == null: await get_tree().process_frame # zaten yükleniyor
	if karolar.has(k): return true
	if sunucu == "" and not Yerel.var_kutu(c.kutu(k.x, k.y)): return false # pakette yok, yükseklik için bekleme
	karolar[k] = null
	var n := nesil
	var m := Vector2(k) * Cografya.KARO
	var a := _piksel(m.x - 345.0, m.y - 345.0)
	var b := _piksel(m.x + 345.0, m.y + 345.0)
	for u in range(floori((a.x - 6) / 256.0), floori((b.x + 6) / 256.0) + 1):
		for v in range(floori((a.y - 6) / 256.0), floori((b.y + 6) / 256.0) + 1):
			var q := Vector2i(u, v)
			if pik.has(q): continue
			pik[q] = null
			var y := "res://veri/paket/z%d_%d.bin" % [u, v]
			var r := [FileAccess.get_file_as_bytes(y)] if sunucu == "" and FileAccess.file_exists(y) else await _indir("https://s3.amazonaws.com/elevation-tiles-prod/terrarium/13/%d/%d.png" % [u, v])
			if n != nesil: return false
			if r:
				var im := Image.new()
				if im.load_png_from_buffer(r[0]) == OK: im.convert(Image.FORMAT_RGB8); pik[q] = im.get_data()
	var r2 := Yerel.karo(c.kutu(k.x, k.y)) if sunucu == "" else await _indir(sunucu + "/api/karo?kutu=" + c.kutu(k.x, k.y))
	if n != nesil: return false
	if r2.is_empty(): karolar.erase(k); return false
	var ka := Karo.new(k.x, k.y, c)
	var d := pik.duplicate()
	var metin: PackedByteArray = r2[0]
	if OS.has_feature("threads") and not dilimli:
		var is_ := WorkerThreadPool.add_task(func() -> void:
			ka.arazi_kur(func(x: float, z: float) -> float: return _yuk(x, z, d))
			var j: Variant = JSON.parse_string(metin.get_string_from_utf8())
			ka.kur(j.elements if j else []))
		while not WorkerThreadPool.is_task_completed(is_): await get_tree().process_frame
		WorkerThreadPool.wait_for_task_completion(is_)
	else: # tarayıcı: sırayla ve karelere bölerek, oyun akmaya devam etsin
		while _kuran: await get_tree().process_frame
		if n != nesil: return false
		_kuran = true; ka.bitis = Time.get_ticks_usec() + Karo.dilim
		await ka.arazi_kur(func(x: float, z: float) -> float: return _yuk(x, z, d))
		await ka.ara()
		var j: Variant = JSON.parse_string(metin.get_string_from_utf8()); await ka.ara()
		await ka.kur(j.elements if j else []); _kuran = false
	if n != nesil: return false
	karolar[k] = ka
	var kok := Node3D.new(); add_child(kok); dugum[k] = kok
	for q: Array in ka.parca:
		var mi := MeshInstance3D.new(); mi.mesh = q[0]; kok.add_child(mi)
		if q[1] > 0.0: mi.visibility_range_end = q[1]
		if not q[2]: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if Time.get_ticks_usec() > ka.bitis: await ka.ara(); if n != nesil: return false
	for q: Array in ka.coklu:
		var mm := MultiMeshInstance3D.new(); mm.multimesh = q[0]
		if q[1] > 0.0: mm.visibility_range_end = q[1] + 75.0
		if not q[2]: mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kok.add_child(mm)
	for q: Array in ka.etiket:
		var l := Label3D.new(); l.text = q[1]; l.font = load("res://gorsel/Overpass.ttf"); l.font_size = 72; l.pixel_size = 0.0052; l.modulate = Color("#101214"); l.outline_size = 0
		l.position = q[0]; l.rotation.y = q[2]; l.visibility_range_end = 90.0; kok.add_child(l)
	if ka.deniz: # ufka uzanan deniz
		for e: Vector2i in ka.deniz_kenar:
			if karolar.get(k + e) != null: continue
			var Y := Yigin.new()
			var m0 := Vector2(k) * 600.0 + Vector2(e) * 1700.0
			var h := Vector2(1400, 1900) if e.x else Vector2(1900, 1400)
			Y.dort(Vector3(m0.x - h.x, 0, m0.y - h.y), Vector3(m0.x + h.x, 0, m0.y - h.y), Vector3(m0.x + h.x, 0, m0.y + h.y), Vector3(m0.x - h.x, 0, m0.y + h.y), Vector3.UP, Color(0.5, 0.5, 1.0))
			var me := ArrayMesh.new(); Y.ekle(me, Malzeme.m.su)
			var mi := MeshInstance3D.new(); mi.mesh = me; mi.position.y = -0.7; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; kok.add_child(mi)
	geldi.emit(k)
	return true

static func hucre(p: Vector2) -> Vector2i: return Vector2i((p / Cografya.KARO).round())

func eksik(p: Vector2, r: float) -> bool: # yakında hâlâ kurulan parça var mı
	for a in [-1, 1]:
		for b in [-1, 1]:
			var k := hucre(p + Vector2(a, b) * r)
			if karolar.has(k) and karolar[k] == null: return true
	return false
func guncelle(p: Vector2, v := Vector2.ZERO) -> void:
	if v.length() > 3.0: # gidilen yöndeki parça önce
		var o := hucre(p + v.normalized() * 380.0)
		if not karolar.has(o): iste(o)
	for a in [-1, 0, 1]:
		for b in [-1, 0, 1]:
			var k := hucre(p + Vector2(a, b) * 230.0)
			if not karolar.has(k): iste(k)
	for k: Vector2i in karolar.keys():
		if karolar[k] != null and (Vector2(k) * 600.0).distance_to(p) > 1150.0:
			dugum[k].queue_free(); dugum.erase(k); karolar.erase(k)

func karo(p: Vector2) -> Karo: return karolar.get(hucre(p))
func y(p: Vector2) -> float:
	var k := karo(p)
	return k.y(p) if k else 0.0
func egim(p: Vector2) -> Vector2:
	var k := karo(p)
	return k.egim(p) if k else Vector2.ZERO
func yakin(ad: String, p: Vector2, r: float) -> Array:
	var o := []
	for k: Karo in karolar.values():
		if k and absf(p.x - k.i * 600.0) < 300.0 + r + 30.0 and absf(p.y - k.j * 600.0) < 300.0 + r + 30.0: o.append_array(k.get(ad).yakin(p, r))
	return o
func yol(p: Vector2, r: float, adli := false) -> Dictionary:
	var b := {"d": INF}
	for s: Dictionary in yakin("yollar_i", p, r):
		if s.yol.yaya or (adli and s.yol.ad == ""): continue
		var q := Geometry2D.get_closest_point_to_segment(p, s.a, s.b)
		var d := p.distance_to(q)
		if d < b.d and d < r: b = {"d": d, "q": q, "yol": s.yol, "s": s}
	return b
func yerler(p: Vector2, r := 260.0) -> Array: # doğma adayları, yakından uzağa [nokta, açı]
	var o := []
	var g := {}
	for s: Dictionary in yakin("yollar_i", p, r):
		if s.yol.yaya or g.has(s.yol.no): continue
		g[s.yol.no] = true
		for q: Array in Karo._yuru(s.yol.p, 16.0, 8.0):
			var n = Vector2(-q[1].y, q[1].x) * (0.0 if s.yol.tek else -s.yol.en * 0.22)
			var z: Vector2 = q[0] - n * 1.0
			if z.distance_to(p) > r: continue
			var bos := true
			for d: Dictionary in yakin("direk", z, 3.0):
				if d.p.distance_to(z) < 2.6: bos = false
			if bos: o.append([z, atan2(q[1].x, q[1].y), z.distance_to(p) + (120.0 if s.yol.tur == "service" else 0.0)])
	o.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
	return o.slice(0, 40)
func otopark(p: Vector2) -> Array: # [en yakın otoparkın merkezi, içinde miyiz]
	var b := Vector2.INF
	for k: Karo in karolar.values():
		if not k: continue
		for o: Array in k.otopark:
			if o[0].distance_to(p) < 16.0 if o[1].is_empty() else not Geometry2D.offset_polygon(o[1], 2.5).filter(func(r: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(p, r)).is_empty(): return [o[0], true]
			if o[0].distance_to(p) < b.distance_to(p): b = o[0]
	return [b, false]
func istasyon(p: Vector2) -> Vector2: return _en_yakin(p, "istasyon")
func sanayi(p: Vector2) -> Vector2: # Ünye'de gerçek sanayi sitesi, başka yerde yüklenen karolardaki en yakını
	var s := c.xz(Unye.SANAYI[0], Unye.SANAYI[1])
	return s if s.distance_to(p) < 9000.0 else _en_yakin(p, "sanayi")
func _en_yakin(p: Vector2, ne: String) -> Vector2:
	var b := Vector2.INF
	for k: Karo in karolar.values():
		if not k: continue
		for s: Vector2 in k.get(ne):
			if s.distance_to(p) < b.distance_to(p): b = s
	return b
