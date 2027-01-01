class_name Hikaye
extends Control
# Hikâye: bölüm > görev > adım. Kişiler uydurmadır, silah ve kan yoktur. Tam akış: HIKAYE.md
# Adımlar: soz (telefon), git (oraya var), konus (kişiyi bul), topla (hepsini al), ver (ödül). "hiz" verilirse süre, yolun uzunluğuna göre kurulur.
const KISI := {
	"deniz": ["Deniz", "#123a8c", {}],
	"hacer": ["Hacer Nine", "#7a2f3a", {"kadin": true, "sac": "#b9b4ac", "sacmod": "yazma", "yazma": "#f2ede2", "etek": true, "ust": "#5d3a4a", "alt": "#33303c", "onluk": "#a33a2c", "boy": 0.87, "kilo": 1.12}],
	"temel": ["Temel Usta", "#8a4a22", {"sac": "#a9a49c", "sacmod": "kasket", "biyik": true, "ust": "#6b6250", "alt": "#3b352e", "onluk": "#5a3a26", "boy": 0.96, "kilo": 1.14}],
	"dursun": ["Dursun", "#0b6b4f", {"sac": "#2a1d16", "ust": "#1f1f24", "alt": "#23252b", "boy": 1.02, "kilo": 0.94}],
	"cemal": ["Tornacı Cemal", "#56707e", {"sac": "#3a3430", "biyik": true, "ust": "#2f4d66", "alt": "#2f4d66", "kilo": 1.22}],
	"fadime": ["Fadime Kaptan", "#1f8fa8", {"kadin": true, "sac": "#5a3018", "ust": "#d9a11f", "alt": "#27324a", "ayak": "#2f6b4a", "boy": 0.98}],
	"rifat": ["Rıfat Karayel", "#3b3b44", {"sac": "#8a8680", "ust": "#23252b", "alt": "#23252b", "boy": 1.03, "kilo": 1.15}]}
const EV := [41.1302, 37.2849] # Kadılar Yokuşu
const ARASTA := [41.1297, 37.28607]
const MEYDAN := [41.13123, 37.2863]
const BOLUM := ["1. BÖLÜM", "Sıfırdan"]
const GOREV := [
	{"ad": "Nineni bekletme", "odul": 0, "adim": [
		{"t": "soz", "soz": [["hacer", "Uşağum, geldun mi? Çay demlendi, soğursa karışmam."], ["deniz", "Geldim nine. Cebimde beş kuruş yok ama geldim."], ["hacer", "Parayi sormadum ki. Kadılar Yokuşu'na gel, kapidayim."]]},
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Kadılar Yokuşu'nda nineni bul", "soz": [["hacer", "Vuy, ne büyümişsun! Yüzün dedene çekmiş, inadin da çekmese bari."], ["deniz", "Dedemin dükkânı duruyor mu nine?"], ["hacer", "Duruyi durmasina... Onu sonra konuşuruz. Evde ekmek kalmadi, aç karnina laf olmaz."]]},
		{"t": "git", "y": ["Fırın", 41.1305, 37.2860], "yazi": "Fırından sıcak ekmek al", "not": "Ekmek alındı. Parasını ninen yazdırmış."},
		{"t": "konus", "kim": "hacer", "y": EV, "hiz": 2.6, "yazi": "Ekmek soğumadan nineye götür", "soz": [["hacer", "Hah, ucunu yememişsun. Dedenden iyi çıktun."], ["hacer", "Otur, ye. Sonra arastaya in, Temel Usta'yi bul. Seni sorup duruyi."]]}]},
	{"ad": "Çekiç sesi", "odul": 60, "adim": [
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Bakırcılar arastasında Temel Usta'yı bul", "soz": [["temel", "Sen Kaptanoğlu'nun torunisun. Yürüyişinden bildum, deden de böyle yürürdi."], ["deniz", "Usta, iş arıyorum. Ne olursa."], ["temel", "Üç bakır teslim edilecek. Kapı kapı gez, esnaf seni tanısın. Ünye'de para sonra gelir, önce selam."]]},
		{"t": "topla", "y": [["Lokanta", 41.1303, 37.2864], ["Kahve", 41.1296, 37.2869], ["Kuyumcu", 41.1292, 37.2865]], "yazi": "Bakırları esnafa dağıt", "not": ["Lokantacı: \"Eline sağlık, kolay gele.\"", "Kahveci: \"Kaptanoğlu mu? Çayın bizden.\"", "Kuyumcu: \"Dedenin dükkânına sahip çık evlat.\""]},
		{"t": "konus", "kim": "temel", "y": ARASTA, "yazi": "Temel Usta'ya dön", "soz": [["temel", "Üçü de arayip teşekkür etti. Al, alnının teri."], ["deniz", "Usta, herkes \"dükkâna sahip çık\" diyor. Ne oluyor?"], ["temel", "Duvarın kulağı var uşağum. Sen önce ayağa kalk, sonra konuşuruz."]]}]},
	{"ad": "Dursun'un kemençesi", "odul": 70, "adim": [
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "yazi": "Meydanda Dursun'la buluş", "soz": [["dursun", "Deniz! On yıl oldi da! Sarılırdum ama acelem var, kemençem iskelede kaldi."], ["dursun", "Düğün yarım saate başlayi. Kemençesiz gidersem gelin beni horon diye teper!"], ["deniz", "Dur, ben koşarım."]]},
		{"t": "git", "y": [41.13172, 37.28903], "tam": true, "hiz": 3.1, "yazi": "İskelenin ucundaki kemençeyi al", "not": "Kemençe sende. Islanmamış, şükür."},
		{"t": "konus", "kim": "dursun", "y": MEYDAN, "hiz": 3.1, "yazi": "Kemençeyi Dursun'a yetiştir", "soz": [["dursun", "Yetiştun! Sen koşmadun, uçtun uçtun!"], ["dursun", "Dedenun eski arabasi Cemal'in tamirhanesinde duruyi, biliyi misun? Sanayide. Git bak, belki çalışur."]]}]},
	{"ad": "Dede yadigârı", "odul": 0, "adim": [
		{"t": "konus", "kim": "cemal", "y": [41.11749, 37.26539], "yazi": "Sanayide Tornacı Cemal'i bul. Uzaksa dolmuşa bin", "soz": [["cemal", "Kaptanoğlu'nun arabasi mi? Bi şeyi yok. Motoru, aküsü, bi de tekeri eksik, o kadar."], ["deniz", "Geriye ne kalıyor ki usta?"], ["cemal", "Kaput sağlam! Parçalar sanayide dağınık. Topla gel, gerisi bende."]]},
		{"t": "topla", "y": [[41.1180, 37.2646], [41.1169, 37.2661], [41.1178, 37.2666]], "yazi": "Sanayideki parçaları topla", "not": ["Akü bulundu.", "Teker bulundu. Yuvarlanarak geldi.", "Karbüratör bulundu."]},
		{"t": "konus", "kim": "cemal", "y": [41.11749, 37.26539], "yazi": "Parçaları Cemal'e götür", "soz": [["cemal", "Ver bakayum... Şuni sıktım, buna vurdum... Çalıştı! Dedum ya, bi şeyi yok."], ["deniz", "Borcum ne kadar?"], ["cemal", "Deden bana bu dükkâni açarken para mi sordi? Anahtar senin. Yavaş sür, freni huyludur."]]},
		{"t": "ver", "araba": true, "not": "Dedenin arabası artık senin. Yanına git ve bin."}]},
	{"ad": "Karayel", "odul": 150, "adim": [
		{"t": "git", "y": ARASTA, "araba": true, "hiz": 6.0, "yazi": "Arabayla arastaya dön. Temel Usta acele çağırdı", "not": "Dükkânın kapısında bir kâğıt var."},
		{"t": "konus", "kim": "rifat", "y": [41.12985, 37.28603], "yazi": "Dükkânın önündeki adamla konuş", "soz": [["rifat", "Hoş geldin Deniz. Rıfat Karayel. Dedeni severdim, borcunu da severim."], ["deniz", "Ne borcu? Dedemin kimseye borcu yoktu."], ["rifat", "Kâğıt öyle demiyor. Fındık hasadına kadar süren var. Sonra dükkân da bahçe de Karayel Yapı'nın."], ["rifat", "Üzülme. Ünye küçük yer, sana da bir iş buluruz."]]},
		{"t": "konus", "kim": "hacer", "y": EV, "yazi": "Nineye sor: bu borç gerçek mi?", "soz": [["hacer", "Karayel esti diye ev yıkılmaz uşağum."], ["deniz", "Nine, o borç gerçek mi?"], ["hacer", "Deden borcuni ödemeden uyumazdi. Ama kâğıdi nerede, onu bir Temel bilur, bir de Allah."], ["deniz", "O zaman hasada kadar hem para bulacağım hem o kâğıdı."], ["hacer", "Hah şöyle! Yarın limana in, Fadime Kaptan adam arayi. Ama önce ye."]]}]}]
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
var _kisi_ad := ""
var _isaret := MeshInstance3D.new()
var _ham := []
var _kesin := false
var _tik := 0.0
var _bas := "" # ekrandaki büyük yazı
var _bas2 := ""
var _bas_t := 0.0
var _f: Font
signal soyle(s: String)
signal odul(n: int)
signal araba_verildi
signal konusma_basladi
signal konusma_bitti
signal yol_iste(p: Vector2, ad: String)
signal hedef_degisti
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; _f = load("res://gorsel/Overpass.ttf")
	var k: Array = Kayit.al("hikaye", [0, 0]); no = k[0]; adim = k[1]
	var c := CylinderMesh.new(); c.top_radius = 0.9; c.bottom_radius = 0.9; c.height = 2.4; c.cap_top = false; c.cap_bottom = false; _isaret.mesh = c; _isaret.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := ShaderMaterial.new(); s.shader = Shader.new(); s.shader.code = "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never; void fragment(){ ALBEDO=vec3(1.0,0.72,0.08); ALPHA=pow(UV.y*2.0,2.0)*(0.38+0.12*sin(TIME*4.0)); }"; _isaret.material_override = s; d.add_child(_isaret)
func bitti() -> bool: return no >= GOREV.size()
func su_an() -> Dictionary: return {} if bitti() else GOREV[no].adim[adim]
func baslat() -> void: # dünya kurulduktan sonra
	if no == 0 and adim == 0: _buyuk(BOLUM[0], BOLUM[1], 4.5); await get_tree().create_timer(3.0).timeout
	_ac()
func _kaydet() -> void: Kayit.yaz("hikaye", [no, adim])
func _ac() -> void:
	sure = 0.0; hedefler = []; _ham = []; _kesin = false; _kisi_sil(); hedef_degisti.emit()
	if bitti(): return
	var s := su_an()
	match s.t:
		"soz": _konus(s.soz); return
		"ver":
			if s.get("araba", false): araba_verildi.emit()
			soyle.emit(s.not); _ileri(); return
	_ham = s.y if s.t == "topla" else [s.y]; _coz()
	if s.has("hiz"): sure = nerede.distance_to(hedefler[0][0]) * 1.35 / float(s.hiz) + 14.0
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
		h.append([p, hedefler[i][1] if i < hedefler.size() else false])
	hedefler = h
	if _kesin and su_an().t == "konus": _kisi_koy(su_an().kim, h[0][0])
func _kisi_sil() -> void:
	if _kisi: _kisi.queue_free(); _kisi = null; _kisi_ad = ""
func _kisi_koy(ad: String, p: Vector2) -> void:
	_kisi_sil(); _kisi = Insan.new(KISI[ad][2]); _kisi_ad = ad; d.add_child(_kisi); _kisi.position = Vector3(p.x, Yaya.zemin(d, p), p.y)
func _siradaki() -> Vector2:
	var b := Vector2.INF
	for h: Array in hedefler:
		if not h[1] and h[0].distance_to(nerede) < b.distance_to(nerede): b = h[0]
	return b
func hedef() -> Vector2: return _siradaki() if konusma.is_empty() else Vector2.INF
func eylem() -> String: # yakındaki kişiyle konuşma düğmesi
	if bitti() or su_an().t != "konus" or not _kisi or arabada or not konusma.is_empty(): return ""
	return "Konuş" if hedefler[0][0].distance_to(nerede) < 3.4 else ""
func konus() -> void: if eylem(): _konus(su_an().soz)
func satir() -> String:
	if bitti() or not konusma.is_empty() or hedefler.is_empty(): return ""
	var s := su_an(); var n := hedefler.filter(func(h: Array) -> bool: return h[1]).size()
	return s.yazi + (" %d/%d" % [n, hedefler.size()] if hedefler.size() > 1 else "") + " · " + Arayuz._uz(maxf(10.0, _siradaki().distance_to(nerede))) + (" · %d sn" % ceili(sure) if sure > 0.0 else "")
func guncelle(dt: float, p: Vector2, oynuyor: bool) -> void:
	nerede = p; _bas_t -= dt; _tik += dt; queue_redraw()
	if not konusma.is_empty(): _harf += dt * 42.0
	if _kisi:
		_kisi.canlan(dt, 0.0); _kisi.konusuyor = not konusma.is_empty() and konusma[_kn][0] == _kisi_ad and _harf < konusma[_kn][1].length() + 12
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
	if a.t == "konus": return
	if a.get("araba", false) and not arabada: return
	for i in hedefler.size():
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
		if g.odul: odul.emit(g.odul)
		if bitti(): _buyuk("1. BÖLÜM TAMAM", "Sıradaki bölüm: Hamsi", 6.0)
		else: _buyuk("GÖREV TAMAM", "+%d kredi" % g.odul if g.odul else g.ad, 3.0)
	_kaydet(); _ac()
func _buyuk(a: String, b: String, t: float) -> void: _bas = a; _bas2 = b; _bas_t = t
func _konus(s: Array) -> void: konusma = s; _kn = 0; _harf = 0.0; mouse_filter = MOUSE_FILTER_STOP; konusma_basladi.emit()
func gec() -> void:
	if konusma.is_empty(): return
	if _harf < konusma[_kn][1].length(): _harf = 999.0; return
	_kn += 1; _harf = 0.0
	if _kn >= konusma.size(): konusma = []; mouse_filter = MOUSE_FILTER_IGNORE; konusma_bitti.emit(); _ileri()
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed: gec(); accept_event()
func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_pressed() and not e.is_echo() and e is InputEventKey and e.keycode in [KEY_ENTER, KEY_SPACE, KEY_E]: gec()
func kisi_yeri() -> Vector3: return _kisi.position if _kisi else Vector3.INF
func _draw() -> void:
	if _bas_t > 0.0:
		var al := clampf(_bas_t * 1.5, 0.0, 1.0); var m := Vector2(size.x / 2, size.y * 0.42); var b := mini(76, int(size.x / 11.0))
		for v: Array in [[_bas, 0.0, b, Color("#ffc71f")], [_bas2, b * 0.85, int(b * 0.55), Color.WHITE]]:
			var w := _f.get_string_size(v[0], HORIZONTAL_ALIGNMENT_LEFT, -1, v[2]).x; var o := m + Vector2(-w / 2, v[1])
			draw_string_outline(_f, o, v[0], HORIZONTAL_ALIGNMENT_LEFT, -1, v[2], 14, Color(0.04, 0.08, 0.18, al)); draw_string(_f, o, v[0], HORIZONTAL_ALIGNMENT_LEFT, -1, v[2], Color(v[3], al))
	if konusma.is_empty(): return
	var k: Array = KISI[konusma[_kn][0]]; var en := minf(size.x - 48.0, 860.0); var r := Rect2((size.x - en) / 2, size.y - 210.0, en, 170.0)
	draw_rect(Rect2(0, 0, size.x, 54), Color.BLACK); draw_rect(Rect2(0, size.y - 24, size.x, 24), Color.BLACK)
	draw_style_box(Menu.kutu_stil(Color("#fffdf7"), 14), r)
	var aw := _f.get_string_size(k[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 36; draw_style_box(Menu.kutu_stil(Color(k[1]), 10), Rect2(r.position + Vector2(20, -22), Vector2(aw, 42))); draw_string(_f, r.position + Vector2(38, 7), k[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
	draw_multiline_string(_f, r.position + Vector2(28, 58), konusma[_kn][1].left(int(_harf)), HORIZONTAL_ALIGNMENT_LEFT, en - 56, 25, 3, Color("#1d2a44"))
	if _harf > konusma[_kn][1].length(): draw_string(_f, r.end - Vector2(120, 16), "Devam", HORIZONTAL_ALIGNMENT_RIGHT, 96, 17, Color("#5b6784"))
