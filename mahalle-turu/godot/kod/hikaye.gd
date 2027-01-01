class_name Hikaye
extends Control
# Hikâye: bölüm > görev > adım. Kişiler uydurmadır, silah ve kan yoktur. Tam akış: HIKAYE.md
# Adımlar: soz (telefon), git (oraya var), konus (kişiyi bul), topla (hepsini al), ver (ödül). "hiz" verilirse süre, yolun uzunluğuna göre kurulur.
# Kısa oyunlar: ritim, tut (mini.gd). gizli: nöbetçilere görünmeden noktalara var. foto: hedefe yaklaşıp bak. "denge": "Yük adı" verilirse yük sarsılınca devrilir.
# Konuşmada ["?", [[cevap, doğru mu, kim, karşılık], ...]] seçim sorar. Görevde "saat" ve "hava" o görev boyunca geçerlidir.
# takip (öndeki arabayı ürkütmeden izle), yaris (rakipten önce sırayla noktalardan geç). ver.kalici: balikci, dukkan, selim, bahce.
const KISI := {
	"deniz": ["Deniz", "#123a8c", {}],
	"hacer": ["Hacer Nine", "#7a2f3a", {"kadin": true, "tip": "hacer", "boy": 0.93, "agir": true}],
	"temel": ["Temel Usta", "#8a4a22", {"tip": "temel", "agir": true}],
	"dursun": ["Dursun", "#0b6b4f", {"tip": "dursun"}],
	"cemal": ["Tornacı Cemal", "#56707e", {"tip": "cemal"}],
	"fadime": ["Fadime Kaptan", "#1f8fa8", {"kadin": true, "tip": "fadime"}],
	"rifat": ["Rıfat Karayel", "#3b3b44", {"tip": "rifat", "boy": 1.03}],
	"kuyumcu": ["Kuyumcu", "#8c6a14", {"tip": "e8", "agir": true}],
	"komsu": ["Eski komşu", "#5b6b3a", {"tip": "e7", "agir": true}],
	"katip": ["Emekli kâtip", "#4a5568", {"tip": "e5", "agir": true}],
	"selim": ["Selim", "#6b4a8c", {"tip": "e2"}]}
const GOREV := HikayeVeri.GOREV
var d: Dunya
var no := 0
var adim := 0
var nerede := Vector2.ZERO
var arabada := false
var hedefler := [] # [nokta, bitti]
var sure := 0.0
var konusma := []
var _kn := 0
var _harf := 0.0
var _kisi: Insan
var _rakip: Node3D # takip edilen ya da yarışılan araba
var _ry := PackedVector2Array()
var _rs := 0.0
var _rb := 0.0 # yolun boyu
var _risk := 0.0
var _kisi_ad := ""
var _isaret := MeshInstance3D.new()
var _ham := []
var _kesin := false
var _tik := 0.0
var _bas := "" # ekrandaki büyük yazı
var _bas2 := ""
var _bas_t := 0.0
var _f: Font
var mini := Mini.new()
var bakis := 0.0 # kameranın baktığı yön
var oto := false # yalnız denemede
var _secim := [] # seçeneklerin ekrandaki yerleri
var _bek := [] # nöbetçiler
var _gor := 0.0
var _secili := Vector2.INF
var _yuk := 1.0
var _yp := Vector2.INF
var _yv := Vector2.ZERO
var _foto := 0.0
var _flas := 0.0
var _koni: ArrayMesh
signal ortam(saat: float, hava: String)
signal soyle(s: String)
signal gorev_bitti(n: int)
signal odul(n: int)
signal araba_verildi
signal konusma_basladi
signal konusma_bitti
signal yol_iste(p: Vector2, ad: String)
signal hedef_degisti
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; _f = load("res://gorsel/Overpass.ttf")
	var k: Array = Kayit.al("hikaye", [0, 0]); var ad: String = k[0] if k[0] is String else ("" if int(k[0]) >= HikayeVeri.ESKI_SIRA.size() else HikayeVeri.ESKI_SIRA[int(k[0])])
	no = GOREV.size() if ad == "" else maxi(0, GOREV.find_custom(func(g: Dictionary) -> bool: return g.ad == ad)); adim = mini(k[1], GOREV[no].adim.size() - 1) if no < GOREV.size() else 0
	add_child(mini); mini.bitti.connect(_mini_bitti)
	var c := CylinderMesh.new(); c.top_radius = 0.9; c.bottom_radius = 0.9; c.height = 2.4; c.cap_top = false; c.cap_bottom = false; _isaret.mesh = c; _isaret.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := ShaderMaterial.new(); s.shader = Shader.new(); s.shader.code = "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never; void fragment(){ ALBEDO=vec3(1.0,0.72,0.08); ALPHA=pow(UV.y*2.0,2.0)*(0.38+0.12*sin(TIME*4.0)); }"; _isaret.material_override = s; d.add_child(_isaret)
func bitti() -> bool: return no >= GOREV.size()
func su_an() -> Dictionary: return {} if bitti() else GOREV[no].adim[adim]
func baslat() -> void: # dünya kurulduktan sonra
	_gunluk()
	if not bitti() and adim == 0 and GOREV[no].has("bolum"): _buyuk(GOREV[no].bolum[0], GOREV[no].bolum[1], 3.2); await get_tree().create_timer(3.4).timeout; _bas_t = 0.0
	_ac()
static func kalici(ad: String) -> bool: return ad in Kayit.al("kalici", [])
func _gunluk() -> void: # dükkân ve bahçe her gün bir kez kazandırır
	if not kalici("dukkan"): return
	var g := Time.get_date_string_from_system()
	if Kayit.al("dukkan_gun", "") == g: return
	Kayit.yaz("dukkan_gun", g); var n := 120 if kalici("bahce") else 60; odul.emit(n); soyle.emit("Dedenin dükkânından bugünkü kazancın: %d kredi" % n)
func _kaydet() -> void: Kayit.yaz("hikaye", ["" if bitti() else GOREV[no].ad, adim])
func _ac() -> void:
	sure = 0.0; hedefler = []; _ham = []; _kesin = false; _kisi_sil(); _rakip_sil(); _bek_sil(); _yuk = 1.0; _yp = Vector2.INF; _foto = 0.0; hedef_degisti.emit()
	if bitti(): ortam.emit(-1.0, ""); return
	ortam.emit(GOREV[no].get("saat", -1.0), GOREV[no].get("hava", ""))
	var s := su_an()
	match s.t:
		"soz": _konus(s.soz); return
		"ver":
			if s.get("araba", false): araba_verildi.emit()
			if s.has("kalici") and not kalici(s.kalici): Kayit.yaz("kalici", Kayit.al("kalici", []) + [s.kalici]); _gunluk()
			soyle.emit(s.not); _ileri(); return
	_ham = s.y if s.t in ["topla", "yaris", "gizli"] else [s.y]; _coz()
	if s.has("hiz"):
		var m := 0.0; var o := nerede
		for h: Array in hedefler: m += o.distance_to(h[0]); o = h[0]
		sure = m * 1.35 / float(s.hiz) + 14.0 * hedefler.size()
		if s.has("yardim"): # yardım edilen herkes yolu kolaylaştırır
			var y: int = Kayit.al("kalici", []).size(); sure += 15.0 * y
			if y: soyle.emit("Yardım ettiğin %d dost yolda: +%d saniye" % [y, y * 15])
	yol_iste.emit(_siradaki(), "Görev")
func _coz() -> void: # hedefleri, haritası yüklendikçe gerçek yol kenarına oturt
	var h := []; _kesin = true
	for i in _ham.size():
		var v: Array = _ham[i]; var p := Vector2.INF
		if v[0] is String:
			p = d.c.xz(v[1], v[2]); var en := 420.0; var ilk := p
			for k: Variant in d.karolar.values():
				if k == null: continue
				for m: Array in k.mekan:
					if m[1] == v[0] and m[0].distance_to(ilk) < en: en = m[0].distance_to(ilk); p = m[0]
		else: p = d.c.xz(v[0], v[1])
		if d.karo(p) == null: _kesin = false
		elif not su_an().get("tam", false): p = Yaya.kenar(d, p)
		if d.karo(p) != null and not su_an().get("tam", false) and not Yaya.gecer(d, p): p = _acik(p)
		if su_an().t == "yaris": # denetim noktası rakibin yolunun üstünde
			_ryol(su_an().yol); var en := INF; var ham := p
			for k in _ry.size() - 1:
				var z := Geometry2D.get_closest_point_to_segment(ham, _ry[k], _ry[k + 1])
				if z.distance_to(ham) < en: en = z.distance_to(ham); p = z
		elif su_an().get("araba", false) and d.karo(p) != null: # arabayla ulaşılan en yakın yol
			var r := Yerel.rota(d, nerede, p)
			if r and r.has("yol") and r.yol.size():
				var z := d.c.xz(r.yol[-1][0], r.yol[-1][1])
				if z.distance_to(p) < 120.0: p = z
		h.append([p, hedefler[i][1] if i < hedefler.size() else false])
	hedefler = h
	if _kesin and su_an().has("kim") and su_an().t in ["konus", "ritim", "tut"]: _kisi_koy(su_an().kim, h[0][0])
	if _kesin and su_an().t == "gizli" and _bek.is_empty(): _bek_kur()
func _bek_kur() -> void: # her hedefin iki yanı arasında gidip gelen nöbetçi
	if not _koni:
		var y := Yigin.new()
		for i in 8:
			var a := lerpf(-0.56, 0.56, i / 8.0); var b := lerpf(-0.56, 0.56, (i + 1) / 8.0); y.ucgen(Vector3.ZERO, Vector3(sin(a), 0, cos(a)) * 9.0, Vector3(sin(b), 0, cos(b)) * 9.0, Vector3.UP, Color.WHITE)
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(1, 0.25, 0.1, 0.30); m.cull_mode = BaseMaterial3D.CULL_DISABLED; _koni = ArrayMesh.new(); y.ekle(_koni, m)
	var i := 0
	for h: Array in hedefler:
		i += 1; var yo := d.yol(h[0], 40.0); var e: Vector2 = (yo.s.b - yo.s.a).normalized() if yo.d < INF else Vector2.RIGHT; var u := []
		for s: float in [1.0, -1.0]:
			var q: Vector2 = h[0]
			for a in 9:
				var z: Vector2 = q + e * s * 1.2
				if not Patika._gecit(d, q, z): break
				q = z
			u.append(q)
		var n := Insan.new({"tip": "e6" if i % 2 else "e3", "agir": true}); d.add_child(n); var k := MeshInstance3D.new(); k.mesh = _koni; k.position.y = 0.12; k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(k)
		_bek.append({"n": n, "a": u[0], "b": u[1], "p": u[0], "dur": 1.0 + i, "h": h})
func _bek_sil() -> void:
	for b: Dictionary in _bek: b.n.queue_free()
	_bek = []; _gor = 0.0
func _gizlen(dt: float, p: Vector2) -> bool: # görüldüyse true
	var g := 0.0
	for b: Dictionary in _bek:
		var u: float = b.p.distance_to(b.b); var v := 0.0
		if b.dur > 0.0: b.dur -= dt
		elif u < 0.3: b.dur = 2.6; var t: Vector2 = b.a; b.a = b.b; b.b = t
		else: v = 1.15; b.p = b.p.move_toward(b.b, v * dt)
		if b.b.distance_to(b.p) > 0.2 and b.dur < 0.9: var yn: Vector2 = b.b - b.p; b.n.rotation.y = lerp_angle(b.n.rotation.y, atan2(yn.x, yn.y), minf(1.0, dt * 4.0))
		b.n.position = Vector3(b.p.x, Yaya.zemin(d, b.p), b.p.y); b.n.canlan(dt, v)
		var f := Vector2(sin(b.n.rotation.y), cos(b.n.rotation.y)); var l := p.distance_to(b.p)
		if l > 9.0 or (l > 1.3 and absf(f.angle_to(p - b.p)) > 0.56): continue
		if d.yakin("duvarlar", (p + b.p) / 2.0, l / 2.0 + 0.5).any(func(s: Dictionary) -> bool: return Geometry2D.segment_intersects_segment(p, b.p, s.a, s.b) != null): continue
		g = maxf(g, 1.7 if l < 4.5 else 1.0)
	_gor = _gor + g * dt if g > 0.0 or _gor < 0.0 else maxf(0.0, _gor - dt * 0.7)
	return _gor > 1.2
func _dengele(dt: float, p: Vector2) -> bool: # yük devrildiyse true
	if _yp == Vector2.INF or _yp.distance_to(p) > 4.0 or dt <= 0.0: _yp = p; _yv = Vector2.ZERO; return false
	var v := (p - _yp) / dt; _yp = p; var ya := _yv.lerp(v, minf(1.0, dt * 8.0)); var iv := (ya - _yv).length() / dt; _yv = ya
	if arabada: _yuk -= maxf(0.0, minf(iv, 45.0) - 8.0) * 0.03 * dt
	elif ya.length() > 3.2: _yuk -= 0.075 * dt
	return _yuk <= 0.0
func _mini_bitti(o: bool) -> void:
	konusma_bitti.emit()
	if o: soyle.emit(su_an().not); _ileri()
	else: soyle.emit("Ritim kaçtı. Yeniden dene."); hedef_degisti.emit()
func _acik(p: Vector2) -> Vector2: # duvar içinde ya da suda kalan hedef için en yakın basılabilir yer
	if Yaya.gecer(d, p): return p
	for r in range(1, 40):
		for a in 12:
			var q := p + Vector2.from_angle(TAU * a / 12.0) * r * 2.0
			if d.karo(q) != null and Yaya.gecer(d, q): return q
	return p
func _kisi_sil() -> void:
	if _kisi: _kisi.queue_free(); _kisi = null; _kisi_ad = ""
func _kisi_koy(ad: String, p: Vector2) -> void:
	_kisi_sil(); _kisi = Insan.new(KISI[ad][2]); _kisi_ad = ad; d.add_child(_kisi); _kisi.position = Vector3(p.x, Yaya.zemin(d, p), p.y)
func _rakip_sil() -> void:
	if _rakip: _rakip.queue_free(); _rakip = null
	_ry.clear(); _rs = 0.0; _rb = 0.0; _risk = 0.0
func _ryol(ad: String) -> void: # rakibin yolu: tools/rakip_yol.py
	if _ry: return
	_rb = 0.0; _rs = 0.0
	for q: Array in JSON.parse_string(FileAccess.get_file_as_string("res://veri/rakip.json"))[ad]:
		var n := d.c.xz(q[0], q[1]); if _ry.size(): _rb += _ry[-1].distance_to(n)
		_ry.append(n)
func _yarista(dt: float, p: Vector2, a: Dictionary) -> bool: # takipte hep false; yarışta rakip önde bitirmediyse true
	var tk: bool = a.t == "takip"
	if not _rakip:
		_ryol(a.yol)
		if p.distance_to(_ry[0]) > 45.0 or d.karo(_ry[0]) == null: return false
		_rakip = Node3D.new(); d.add_child(_rakip)
		for g: Mesh in [Malzeme.m.govde[a.tur], Malzeme.m.parca[a.tur]]:
			var m := MeshInstance3D.new(); m.mesh = g; _rakip.add_child(m)
			if g == Malzeme.m.govde[a.tur]: var bo: StandardMaterial3D = Malzeme.m.boya.duplicate(); bo.albedo_color = Color(a.renk); m.material_override = bo
		for x: float in [-0.78, 0.78]:
			for z: float in ArabaModel.TZ: var t := MeshInstance3D.new(); t.mesh = Malzeme.m.park_teker; t.position = Vector3(x, 0.31, z); _rakip.add_child(t)
		_rakip.position = Vector3(_ry[0].x, d.y(_ry[0]), _ry[0].y)
		if tk: soyle.emit("Çok yaklaşma, gözden de kaçırma.")
		else: _buyuk("BAŞLA!", "Rakibin: " + String(a.kim), 2.5)
	var rp := Vector2(_rakip.position.x, _rakip.position.z); var u := rp.distance_to(p); var v := float(a.v)
	if tk: v *= 0.55 if u > 75.0 else (1.25 if u < 18.0 else 1.0)
	else: # fark açılınca bekler, geride kalınca asılır
		var son := _ry[-1]; var fark := p.distance_to(son) - rp.distance_to(son); v *= 0.72 if fark > 70.0 else (1.25 if fark < -60.0 else 1.0)
	if _rakip.visible and d.karo(rp + Vector2(sin(_rakip.rotation.y), cos(_rakip.rotation.y)) * 30.0) == null: v = 0.0 # sokak yüklensin
	_rs = minf(_rs + v * dt, _rb); var t := _rs; var k := 0
	while k < _ry.size() - 1 and t > _ry[k].distance_to(_ry[k + 1]): t -= _ry[k].distance_to(_ry[k + 1]); k += 1
	if _rs < _rb - 0.5 and k < _ry.size() - 1:
		var e := (_ry[k + 1] - _ry[k]).normalized(); var q := _ry[k] + e * t + Vector2(-e.y, e.x) * 1.7; q = rp.lerp(q, minf(1.0, dt * 6.0))
		var yn := q - rp; if yn.length() > 0.01: _rakip.rotation.y = lerp_angle(_rakip.rotation.y, atan2(yn.x, yn.y), minf(1.0, dt * 7.0))
		_rakip.position = Vector3(q.x, d.y(q) if d.karo(q) else _rakip.position.y, q.y)
	elif _rb > 0.0:
		if tk: hedefler[0][1] = true; soyle.emit(a.not); _ileri(); return false
		soyle.emit("Rakibin önce vardı. Yeniden dene."); _ac(); return false
	if tk:
		_risk = _risk + dt if u > 150.0 or u < 8.0 else maxf(0.0, _risk - dt)
		if _risk > 3.5: soyle.emit("Seni fark etti. Yeniden dene." if u < 20.0 else "Gözden kaçırdın. Yeniden dene."); _ac(); return false
	return not tk
func _siradaki() -> Vector2:
	var b := Vector2.INF
	if not bitti() and su_an().has("yol") and not hedefler.is_empty() and not hedefler[-1][1]:
		if not _rakip: _ryol(su_an().yol); return _ry[0]
		if su_an().t == "takip": return Vector2(_rakip.position.x, _rakip.position.z)
	if not bitti() and (su_an().t == "yaris" or su_an().get("sirali", false)):
		for h: Array in hedefler: if not h[1]: return h[0]
		return b
	for h: Array in hedefler:
		if not h[1] and h[0].distance_to(nerede) < b.distance_to(nerede): b = h[0]
	for h: Array in hedefler: # seçilen hedef yolda değişmesin; yalnız yarıdan yakını çıkarsa değişir
		if not h[1] and h[0] == _secili and b.distance_to(nerede) > _secili.distance_to(nerede) * 0.5: return _secili
	_secili = b; return b
func hedef() -> Vector2: return _siradaki() if konusma.is_empty() else Vector2.INF
func eylem() -> String: # yakındaki kişiyle konuşma düğmesi
	if bitti() or not su_an().t in ["konus", "ritim", "tut"] or hedefler.is_empty() or not _kesin or arabada or not konusma.is_empty() or mini.visible: return ""
	if su_an().has("kim") and not _kisi: return ""
	return ("Konuş" if su_an().t == "konus" else "Başla") if hedefler[0][0].distance_to(nerede) < 3.4 else ""
func konus() -> void:
	match eylem():
		"Konuş": _konus(su_an().soz)
		"Başla": mini.oto = oto; mini.ac(su_an()); konusma_basladi.emit()
func satir() -> String:
	if bitti() or not konusma.is_empty() or hedefler.is_empty() or mini.visible: return ""
	var s := su_an(); var n := hedefler.filter(func(h: Array) -> bool: return h[1]).size()
	return s.yazi + (" %d/%d" % [n, hedefler.size()] if hedefler.size() > 1 else "") + (" · %s %%%d" % [s.denge, ceili(_yuk * 100.0)] if s.has("denge") else "") + " · " + Arayuz._uz(maxf(10.0, _siradaki().distance_to(nerede))) + ("" if not s.has("yol") or _rakip else ". Başlangıca git") + (" · %d sn" % ceili(sure) if sure > 0.0 else "")
func guncelle(dt: float, p: Vector2, oynuyor: bool) -> void:
	nerede = p; _bas_t -= dt; _flas -= dt; _tik += dt; queue_redraw()
	if not konusma.is_empty(): _harf += dt * 42.0
	if _kisi:
		_kisi.canlan(dt, 0.0); _kisi.dinliyor = not konusma.is_empty(); _kisi.konusuyor = not konusma.is_empty() and konusma[_kn][0] == _kisi_ad and konusma[_kn][0] != "?" and _harf < konusma[_kn][1].length() + 12
		if _kisi.position.distance_to(Vector3(p.x, _kisi.position.y, p.y)) < 14.0: _kisi.rotation.y = lerp_angle(_kisi.rotation.y, atan2(p.x - _kisi.position.x, p.y - _kisi.position.z), minf(1.0, dt * 4.0))
	var s := _siradaki(); _isaret.visible = s != Vector2.INF and konusma.is_empty() and d.karo(s) != null
	if bitti() or not konusma.is_empty() or hedefler.is_empty(): return
	if _isaret.visible: _isaret.position = Vector3(s.x, Yaya.zemin(d, s) + 1.2, s.y); _isaret.scale = Vector3(2.6, 1, 2.6) if arabada else Vector3.ONE
	if _tik > 0.5: _tik = 0.0; if not _kesin: _coz()
	if not oynuyor: return
	if sure > 0.0:
		sure -= dt
		if sure <= 0.0: # konuşmadan yeniden başla
			sure = 0.0; soyle.emit("Süre doldu. Yeniden dene."); _ac(); return
	var a := su_an()
	if a.t in ["konus", "ritim", "tut"]: return
	if a.has("denge") and _dengele(dt, p): soyle.emit("%s devrildi. Yeniden dene." % a.denge); _ac(); _yuk = 1.0; return
	if a.t == "gizli" and _gizlen(dt, p): soyle.emit("Seni gördüler. Yeniden dene."); _ac(); _coz(); _gor = -4.0; return
	if a.t == "foto":
		var u: Vector2 = hedefler[0][0] - p; var iyi := u.length() < 16.0 and (u.length() < 2.0 or absf(angle_difference(bakis, atan2(u.x, u.y))) < 0.24) and not arabada
		_foto = _foto + dt if iyi else maxf(0.0, _foto - dt)
		if _foto > 1.5: _flas = 0.5; hedefler[0][1] = true; soyle.emit(a.not); _ileri()
		return
	if a.get("araba", false) and not arabada: return
	if a.t in ["takip", "yaris"] and not _yarista(dt, p, a): return
	for i in hedefler.size():
		if (a.t == "yaris" or a.get("sirali", false)) and hedefler[i][0] != _siradaki(): continue
		if hedefler[i][1] or hedefler[i][0].distance_to(p) > (9.0 if arabada else 2.6): continue
		hedefler[i][1] = true
		var say := hedefler.filter(func(h: Array) -> bool: return h[1]).size()
		soyle.emit(a.not[say - 1] if a.not is Array else a.not)
		if say == hedefler.size(): _ileri()
		else: yol_iste.emit(_siradaki(), "Görev"); hedef_degisti.emit()
		return
func _ileri() -> void:
	adim += 1
	if adim >= GOREV[no].adim.size():
		var g: Dictionary = GOREV[no]; no += 1; adim = 0
		if g.odul: odul.emit(g.odul); gorev_bitti.emit(g.odul)
		if bitti(): _buyuk("SON", "Şehir senin. Gezmeye devam et.", 7.0)
		elif GOREV[no].has("bolum"): _buyuk(GOREV[no].bolum[0], GOREV[no].bolum[1], 5.0)
		else: _buyuk("GÖREV TAMAM", "+%d kredi" % g.odul if g.odul else g.ad, 3.0)
	_kaydet(); _ac()
func _buyuk(a: String, b: String, t: float) -> void: _bas = a; _bas2 = b; _bas_t = t
func _konus(s: Array) -> void: konusma = s.duplicate(); _kn = 0; _harf = 0.0; mouse_filter = MOUSE_FILTER_STOP; konusma_basladi.emit()
func gec() -> void:
	if konusma.is_empty(): return
	if konusma[_kn][0] == "?":
		if oto: _sec(0)
		return
	if _harf < konusma[_kn][1].length(): _harf = 999.0; return
	_kn += 1; _harf = 0.0
	if _kn >= konusma.size(): konusma = []; mouse_filter = MOUSE_FILTER_IGNORE; konusma_bitti.emit(); _ileri()
func _sec(i: int) -> void: # seçilen cevabı konuşmaya ekle; yanlışsa soru o cevap olmadan yeniden sorulur
	var l: Array = konusma[_kn][1]; var c: Array = l[i]; var ek := [["deniz", c[0]], [c[2], c[3]]]
	if not c[1]: var k := l.duplicate(); k.remove_at(i); ek.append(["?", k])
	konusma.remove_at(_kn)
	for a in ek.size(): konusma.insert(_kn + a, ek[a])
	_harf = 0.0; _secim = []
func atla() -> void: # okunmuş konuşmayı geç; seçimde durur
	while not konusma.is_empty() and konusma[_kn][0] != "?": _harf = 999.0; gec()
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		accept_event()
		if konusma.is_empty(): return
		if konusma[_kn][0] == "?":
			for i in _secim.size():
				if _secim[i].has_point(e.position): _sec(i); return
		elif Rect2(size.x - 150, 62, 130, 52).has_point(e.position): atla()
		else: gec()
func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and not e.is_echo() and e is InputEventKey and e.keycode in [KEY_ENTER, KEY_SPACE, KEY_E]: gec()
func kisi_yeri() -> Vector3: return _kisi.position if _kisi else Vector3.INF
func _draw() -> void:
	if _bas_t > 0.0:
		var al := clampf(_bas_t * 1.5, 0.0, 1.0); var m := Vector2(size.x / 2, size.y * 0.42); var b := mini(76, int(size.x / 11.0))
		for v: Array in [[_bas, 0.0, b, Color("#ffc71f")], [_bas2, b * 0.85, int(b * 0.55), Color.WHITE]]:
			var w := _f.get_string_size(v[0], HORIZONTAL_ALIGNMENT_LEFT, -1, v[2]).x; var o := m + Vector2(-w / 2, v[1])
			draw_string_outline(_f, o, v[0], HORIZONTAL_ALIGNMENT_LEFT, -1, v[2], 14, Color(0.04, 0.08, 0.18, al)); draw_string(_f, o, v[0], HORIZONTAL_ALIGNMENT_LEFT, -1, v[2], Color(v[3], al))
	if _flas > 0.0: draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, _flas * 1.8))
	if not bitti() and konusma.is_empty() and su_an().t == "foto" and not hedefler.is_empty() and hedefler[0][0].distance_to(nerede) < 26.0: # fotoğraf çerçevesi
		var c := size / 2; var w := minf(size.x, size.y) * 0.30; var r := Color("#5be08a") if _foto > 0.0 else Color.WHITE
		for s: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: var k0 := c + s * Vector2(w * 1.3, w); draw_line(k0, k0 - Vector2(s.x * 46, 0), r, 6); draw_line(k0, k0 - Vector2(0, s.y * 46), r, 6)
		if _foto > 0.0: draw_arc(c, 34, -PI / 2, -PI / 2 + TAU * _foto / 1.5, 40, r, 8, true)
	if _gor > 0.05 and not _bek.is_empty(): draw_rect(Rect2(size.x / 2 - 120, size.y * 0.36, 240, 14), Color(0.04, 0.08, 0.18, 0.7)); draw_rect(Rect2(size.x / 2 - 120, size.y * 0.36, 240.0 * minf(1.0, _gor / 1.2), 14), Color("#ff5a3c"))
	if konusma.is_empty(): return
	if konusma[_kn][0] == "?":
		_secim = []; var l: Array = konusma[_kn][1]; var gn := minf(size.x - 48.0, 760.0); var yk := size.y - 40.0 - l.size() * 82.0
		draw_rect(Rect2(0, yk - 76, size.x, size.y - yk + 76), Color(0.04, 0.08, 0.18, 0.72)); draw_string(_f, Vector2((size.x - gn) / 2, yk - 24), "Ne dersin?", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#ffc71f"))
		for i in l.size():
			var b := Rect2((size.x - gn) / 2, yk + i * 82.0, gn, 70); _secim.append(b); draw_style_box(Menu.kutu_stil(Color("#fffdf7"), 14), b); draw_multiline_string(_f, b.position + Vector2(24, 43), l[i][0], HORIZONTAL_ALIGNMENT_LEFT, gn - 48, 23 if size.x > 700 else 19, 2, Color("#1d2a44"))
		return
	draw_style_box(Menu.kutu_stil(Color(0.07, 0.23, 0.55, 0.9), 12), Rect2(size.x - 150, 62, 130, 52)); draw_string(_f, Vector2(size.x - 150, 95), "Atla", HORIZONTAL_ALIGNMENT_CENTER, 130, 22, Color.WHITE)
	var k: Array = KISI[konusma[_kn][0]]; var en := minf(size.x - 48.0, 860.0); var r := Rect2((size.x - en) / 2, size.y - 210.0, en, 170.0)
	draw_rect(Rect2(0, 0, size.x, 54), Color.BLACK); draw_rect(Rect2(0, size.y - 24, size.x, 24), Color.BLACK)
	draw_style_box(Menu.kutu_stil(Color("#fffdf7"), 14), r)
	var aw := _f.get_string_size(k[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 36; draw_style_box(Menu.kutu_stil(Color(k[1]), 10), Rect2(r.position + Vector2(20, -22), Vector2(aw, 42))); draw_string(_f, r.position + Vector2(38, 7), k[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
	draw_multiline_string(_f, r.position + Vector2(28, 58), konusma[_kn][1].left(int(_harf)), HORIZONTAL_ALIGNMENT_LEFT, en - 56, 25, 3, Color("#1d2a44"))
	if _harf > konusma[_kn][1].length(): draw_string(_f, r.end - Vector2(120, 16), "Devam", HORIZONTAL_ALIGNMENT_RIGHT, 96, 17, Color("#5b6784"))
