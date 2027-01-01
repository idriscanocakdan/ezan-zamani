class_name Hayat
extends Control
# Günlük hayat işleri, günün görevleri ve seviye. Saat ve gün oyunun gerçek Türkiye saatinden gelir.
const YEMEK := ["Lokanta", "Büfe", "Kahve", "Pastane", "Fırın", "Tatlıcı"]
const ESNAF := ["Bakkal", "Kasap", "Manav", "Terzi", "Kuaför", "Hırdavat", "Mobilya", "Kuyumcu", "Ayakkabı", "Elektronik", "Çiçekçi", "Kitapçı", "Oto Tamir", "Giyim"]
# ad, başlangıç, bitiş saati, günler (0 pazar), yerler, kredi, kendiliğinden sorulur mu, soru, sonuç
const ISLER := {
	"kahvalti": ["Kahvaltı", 6.0, 11.0, [], ["Fırın", "Pastane", "Büfe", "Kahve", "Lokanta"], 30, true, "Günaydın! Kahvaltıyı nerede yapalım?", "Afiyet olsun"],
	"ogle": ["Öğle yemeği", 12.0, 15.0, [], ["Lokanta", "Büfe", "Pastane", "Kahve"], 30, true, "Karnın acıktı. Öğle yemeğini nerede yersin?", "Afiyet olsun"],
	"aksam": ["Akşam yemeği", 18.0, 22.0, [], ["Lokanta", "Büfe", "Pastane", "Kahve"], 30, true, "Akşam oldu, karnın acıktı. Nerede yersin?", "Afiyet olsun"],
	"cay": ["Esnafa çay ziyareti", 15.0, 18.0, [], ESNAF, 25, true, "Çay vakti. Hangi esnafa uğrayalım?", "Çayını içtin, sohbet güzeldi"],
	"okul": ["Çocuğu okula bırak", 7.5, 9.0, [1, 2, 3, 4, 5], ["Okul", "Anaokulu"], 35, false, "", "Tam zamanında okulda"],
	"ekmek": ["Akşam ekmeği al", 16.5, 20.0, [], ["Fırın", "Bakkal", "Market"], 20, false, "", "Sıcak ekmek arabada"],
	"ilac": ["Komşunun ilacını al", 9.0, 19.0, [1, 2, 3, 4, 5, 6], ["Eczane"], 30, false, "", "İlaç alındı, komşun dua ediyor"],
	"fatura": ["Faturayı yatır", 9.0, 17.0, [1, 2, 3, 4, 5], ["Banka", "Postane"], 25, false, "", "Fatura ödendi, sıra kısaydı"],
	"kimlik": ["Kimliğini yenile", 9.0, 16.5, [1, 2, 3, 4, 5], ["Hükümet Konağı"], 30, false, "", "Başvurun alındı, kimliğin yolda"],
	"vergi": ["Araba vergisini öde", 9.0, 16.5, [1, 2, 3, 4, 5], ["Vergi Dairesi"], 30, false, "", "Vergi ödendi, için rahat"],
	"noter": ["Noterde vekâlet çıkar", 9.0, 16.5, [1, 2, 3, 4, 5], ["Noter"], 30, false, "", "İmza tamam, evrak hazır"],
	"kitap": ["Kütüphaneye kitap bırak", 9.0, 18.0, [1, 2, 3, 4, 5, 6], ["Kütüphane"], 30, false, "", "Kitap zamanında teslim edildi"],
	"misafir": ["Misafiri otogardan al", 8.0, 22.0, [], ["Otogar"], 40, false, "", "Hoş geldin Ünye'ye!"],
	"hasta": ["Hasta ziyareti", 13.0, 20.0, [], ["Hastane", "Sağlık Merkezi"], 35, false, "", "Geçmiş olsun dileğini ilettin"],
	"tiras": ["Berbere git", 9.0, 20.0, [5, 6], ["Kuaför"], 25, false, "", "Sıhhatler olsun"],
	"pazar": ["Haftalık alışveriş", 9.0, 20.0, [6, 0], ["Market", "Manav", "Kasap"], 35, false, "", "Bagaj doldu, alışveriş tamam"],
}
# olay, hedef, yazı, kredi
const GUNLUK := [["teslim", 3, "3 meslek işi bitir", 50], ["temiz", 2, "2 işi cezasız bitir", 50], ["km", 5, "5 kilometre sür", 40], ["hayat", 2, "2 günlük işi bitir", 40], ["yemek", 1, "Bir öğünü dışarıda ye", 30], ["cay", 1, "Bir esnafta çay iç", 30], ["yakit", 1, "İstasyonda depoyu doldur", 30]]
const UNVAN := ["Acemi", "Çırak", "Kalfa", "Usta", "Mahallenin şoförü", "İlçenin şoförü", "Şehrin şoförü", "Yolların ustası"]
var d: Dunya
var gorev: Gorev
var rota: Rota
var reklam: Reklam
var konum := Vector2.ZERO # yerel metre
var simdi := 0.0 # Türkiye saatiyle unix
var puan := 0
var gun := {}
var seri := 0
var _kutu := PanelContainer.new()
var _l := VBoxContainer.new()
var _bekle := 0.0
var _dur := 0.0
var _soruldu := ""
var _kat := PanelContainer.new()
var _kat_d := Button.new()
var _kat_n := 0
var _kat_t := 0.0
var _kom := PanelContainer.new() # aynı işi yapan komşu esnafın takılması
var _kom_y := Label.new()
var _kom_m := []
var _kom_t := 0.0
var _son_tur := ""
var _son_yer := Vector2.INF
const SAKA := ["%s: \"Bize de bekleriz!\"", "%s seni gördü: \"Komşuya gittin de bize niye uğramadın?\"", "%s el sallıyor: \"Bir dahakine bizdesin, söz mü?\""]
signal soyle(s: String)
signal kapandi

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; hide()
	_kutu.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 16)); add_child(_kutu); _l.add_theme_constant_override("separation", 8); _kutu.add_child(_l)
	var o := func() -> void: _kutu.position = ((size - _kutu.size) / 2).max(Vector2(8, 8))
	_kutu.resized.connect(o); resized.connect(o)
	puan = Kayit.al("puan", 0); gun = Kayit.al("gun", {}); seri = Kayit.al("seri", 0)
	gorev.teslim.connect(_teslim)
func kur_kat(k: CanvasLayer) -> void: # teslimattan sonra, oyuncu isterse
	_kur_komsu(k)
	_kat.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 14)); _kat.hide(); k.add_child(_kat)
	Menu.dugme_yap(_kat_d, Color("#0b6b4f"), Color.WHITE, 21); _kat_d.custom_minimum_size = Vector2(430, 54); _kat.add_child(_kat_d)
	_kat.set_anchors_and_offsets_preset(PRESET_CENTER); _kat_d.pressed.connect(_katla)

func _kur_komsu(k: CanvasLayer) -> void:
	_kom.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 14)); _kom.hide(); k.add_child(_kom)
	var v := VBoxContainer.new(); _kom.add_child(v); _kom_y.add_theme_font_size_override("font_size", 20); _kom_y.add_theme_color_override("font_color", Color("#1d2a44")); _kom_y.custom_minimum_size.x = 400; _kom_y.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(_kom_y)
	var a := Button.new(); a.text = "Uğra, +15 kredi"; Menu.dugme_yap(a, Color("#0b6b4f"), Color.WHITE, 20); a.pressed.connect(_komsuya); v.add_child(a)
	var b := Button.new(); b.text = "Başka zaman"; Menu.dugme_yap(b, Color("#e6eaf3"), Color("#1d2a44"), 18); b.pressed.connect(_kom.hide); v.add_child(b)
func _komsu_bul(tur: String) -> void: # uğramamak cezasız, uğramak küçük ikramiye; günde en çok üç kez
	if int(gun.get("komsu", 0)) >= 3 or not (tur in YEMEK or tur in ESNAF or tur in ["Eczane", "Market"]): return
	var b := []
	for k: Karo in d.karolar.values():
		if not k: continue
		for m: Array in k.mekan:
			var u: float = m[0].distance_to(_son_yer)
			if m[1] == tur and u > 15.0 and u < 350.0 and (b.is_empty() or u < b[3]) and d.yol(m[0], 60.0).d < INF: b = [m[0], tur, "", u]
	if b.is_empty(): return
	_kom_m = b; _kom_t = 14.0; _kom_y.text = SAKA.pick_random() % ("Öteki " + tur.to_lower()); _kom.show(); _kom.reset_size.call_deferred()
func _komsuya() -> void:
	_kom.hide(); gorev.birak(); _son_yer = _kom_m[0]; gorev.rol = "hayat"; gorev.is_ = {"id": "komsu", "yuk": "Komşu esnafa uğra", "odul": 15}
	rota.kur(konum, d.c.ll(_kom_m[0]), _kom_m[1])
func parketti(yer: Vector2) -> void: # her otopark günde bir kez kazandırır
	_yenile_gun(); var ad := "%d,%d" % [yer.x, yer.y]; var l: Array = gun.get_or_add("park", [])
	if ad in l: soyle.emit("Düzgün park ettin"); return
	l.append(ad); kazan(10); _yaz(); soyle.emit("Otoparka düzgün park ettin. +10 kredi")
static func seviye(p: int) -> int: return 1 + floori((sqrt(1.0 + p / 25.0) - 1.0) / 2.0) # 1→2 için 200, sonra 400, 600 ...
static func esik(s: int) -> int: return 100 * (s - 1) * s
func unvan() -> String: return UNVAN[mini((seviye(puan) - 1) / 2, UNVAN.size() - 1)]
func _zaman() -> Dictionary: return Time.get_datetime_dict_from_unix_time(int(simdi))
func _bugun() -> int: return floori(simdi / 86400.0)
func _yenile_gun() -> void:
	if int(gun.get("no", -1)) == _bugun(): return
	if int(gun.get("no", -1)) != _bugun() - 1 or not gun.get("hepsi", false): seri = 0
	var R := RandomNumberGenerator.new(); R.seed = _bugun(); var s := range(GUNLUK.size()); var sec := []
	for i in 3: sec.append(s.pop_at(R.randi() % s.size()))
	gun = {"no": _bugun(), "sec": sec, "say": {}, "odenen": [], "bitti": [], "hepsi": false, "kat": 0}; _yaz()
func _yaz() -> void: Kayit.yaz("gun", gun); Kayit.yaz("seri", seri)

func say(olay: String, n := 1.0) -> void:
	_yenile_gun()
	var e: float = gun.say.get(olay, 0.0); gun.say[olay] = e + n
	for i: int in gun.sec:
		var g: Array = GUNLUK[i]
		if g[0] == olay and not i in gun.odenen and gun.say[olay] >= g[1]:
			gun.odenen.append(i); kazan(g[3]); soyle.emit("Günün görevi tamam: %s. +%d kredi" % [g[2], g[3]])
	if gun.odenen.size() == 3 and not gun.hepsi:
		gun.hepsi = true; seri += 1; var o := 60 + 20 * mini(seri - 1, 6); kazan(o); soyle.emit("Günün üç görevi de bitti. %d günlük seri: +%d kredi" % [seri, o])
	if olay != "km" or floori(e * 2.0) != floori(gun.say[olay] * 2.0): _yaz()
func kazan(n: int) -> void: gorev._kazan(n); tecrube(n)
func tecrube(n: int) -> void:
	var s := seviye(puan); puan += n; Kayit.yaz("puan", puan)
	if seviye(puan) > s:
		var o := 50 * seviye(puan); gorev._kazan(o); soyle.emit("Seviye %d oldun: %s. Hediyen %d kredi" % [seviye(puan), unvan(), o])

func _teslim(n: int, temiz: bool) -> void:
	tecrube(n); say("teslim")
	if temiz: say("temiz")
	if reklam.odul_var() and int(gun.kat) < 5: # günde en çok beş kez
		_kat_n = n; _kat_t = 12.0; _kat_d.text = "Reklam izle, %d kredi daha kazan" % n; _kat.show(); _kat.reset_size.call_deferred()
func _katla() -> void:
	_kat.hide(); var n := _kat_n
	if await reklam.odullu(): gun.kat = int(gun.kat) + 1; gorev._kazan(n); soyle.emit("Kazancın ikiye katlandı: +%d kredi" % n); _yaz()
	else: soyle.emit("Şu an reklam yok")

func acik_mi(id: String) -> bool:
	var i: Array = ISLER[id]; var z := _zaman(); var s: float = z.hour + z.minute / 60.0
	return s >= i[1] and s < i[2] and (i[3].is_empty() or int(z.weekday) in i[3]) and not id in gun.get("bitti", [])
func yakin(tur: Array) -> Array: # iş alınacak dükkânlar, 90 ile 700 metre arası, karışık
	var o := []
	for k: Karo in d.karolar.values():
		if not k: continue
		for m: Array in k.mekan:
			if m[1] in tur and m[0].distance_to(konum) > 90.0 and m[0].distance_to(konum) < 700.0 and d.yol(m[0], 60.0).d < INF: o.append(m)
	o.shuffle(); return o
func _yerler(id: String, n: int) -> Array: # yakındaki farklı yerler: [nokta, ad, sokak, metre]
	var o := []
	for k: Karo in d.karolar.values():
		if not k: continue
		for m: Array in k.mekan:
			if m[1] in ISLER[id][4] and m[0].distance_to(konum) > 60.0: o.append([m[0], m[1], "", m[0].distance_to(konum)])
	o.sort_custom(func(a: Array, b: Array) -> bool: return absf(a[3] - 400.0) < absf(b[3] - 400.0)) # kısa ama gerçek bir sürüş çıksın
	var s := []; var ad := {}
	for m: Array in o: # önce çeşit, sonra yakınlık
		if s.size() >= n: break
		if not ad.has(m[1]): ad[m[1]] = true; s.append(m)
	for m: Array in o:
		if s.size() >= n: break
		if not m in s and s.all(func(q: Array) -> bool: return q[0].distance_to(m[0]) > 80.0): s.append(m)
	s.sort_custom(func(a: Array, b: Array) -> bool: return a[3] < b[3])
	for m: Array in s:
		var y := d.yol(m[0], 60.0)
		if y.d < INF: m[2] = y.yol.ad
	return s

func guncelle(dt: float, p: Vector2, hiz: float, s: float, bos: bool) -> void:
	konum = p; simdi = s; _bekle += dt; _yenile_gun()
	if _kat.visible:
		_kat_t -= dt; _kat.position = Vector2((size.x - _kat.size.x) / 2, size.y * 0.36)
		if _kat_t <= 0.0 or not bos_ekran: _kat.hide()
	if _kom.visible:
		_kom_t -= dt; _kom.position = Vector2((size.x - _kom.size.x) / 2, size.y * 0.3)
		if _kom_t <= 0.0 or not bos_ekran or gorev.rol: _kom.hide()
	_dur = _dur + dt if absf(hiz) < 0.6 else 0.0
	if _bekle < 40.0 or not bos or gorev.rol or rota.hedef != Vector2.INF: return
	for id: String in ISLER:
		if not ISLER[id][6] or not acik_mi(id) or _soruldu == id + "!": continue
		if _soruldu != id: _soruldu = id; soyle.emit(ISLER[id][7].split("?")[0].split(". ")[0] + ". Durunca yer seçebilirsin.")
		if _dur > 2.0 and not _yerler(id, 1).is_empty(): _soruldu = id + "!"; sor(id)
		return
var bos_ekran := true

func _temizle() -> void:
	for c in _l.get_children(): _l.remove_child(c); c.queue_free()
func _yazi(t: String, b: int, c := Color("#475067")) -> void:
	var n := Label.new(); n.text = t; n.custom_minimum_size.x = 580; n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; n.add_theme_font_size_override("font_size", b); n.add_theme_color_override("font_color", c); _l.add_child(n)
func _dugme(t: String, c: Color, f: Callable, y := Color.WHITE) -> void:
	var b := Button.new(); b.text = t; b.custom_minimum_size.y = 54; Menu.dugme_yap(b, c, y, 20); b.clip_text = true; b.pressed.connect(f); _l.add_child(b)
func _kapat() -> void: hide(); kapandi.emit()
func sor(id: String) -> void:
	show(); _temizle(); _yazi(ISLER[id][7] if ISLER[id][7] else ISLER[id][0], 27, Arayuz.MAVI)
	var y := _yerler(id, 3)
	if y.is_empty(): _yazi("Yakında uygun yer görünmüyor. Biraz ilerleyip yeniden bak.", 18)
	for m: Array in y: _dugme("%s  ·  %s%s" % [m[1], Arayuz._uz(m[3]), "  ·  " + m[2] if m[2] else ""], Arayuz.MAVI, _git.bind(id, m))
	_dugme("Şimdi değil", Color("#e6eaf3"), _kapat, Color("#1d2a44")); _kutu.reset_size.call_deferred()
func ac() -> void:
	_yenile_gun(); show(); _temizle()
	var s := seviye(puan)
	_yazi("Seviye %d · %s" % [s, unvan()], 27, Arayuz.MAVI); _yazi("Sonraki seviyeye %d kredi kazanç kaldı" % (esik(s + 1) - puan), 17)
	_yazi("Günün görevleri" + (" · %d günlük seri" % seri if seri else ""), 21, Color("#1d2a44"))
	for i: int in gun.sec:
		var g: Array = GUNLUK[i]
		_yazi("%s   %s   +%d" % [g[2], "tamam" if i in gun.odenen else "%d / %d" % [floori(gun.say.get(g[0], 0.0)), g[1]], g[3]], 18, Color("#0b6b4f") if i in gun.odenen else Color("#1d2a44"))
	_yazi("Günlük hayat", 21, Color("#1d2a44")); var n := 0
	for id: String in ISLER:
		if n < 5 and acik_mi(id) and not _yerler(id, 1).is_empty(): n += 1; _dugme("%s  ·  +%d kredi" % [ISLER[id][0], ISLER[id][5]], Arayuz.MAVI, sor.bind(id))
	if not n: _yazi("Şu saatte yakında bir iş yok. Öğün, okul, çay ve alışveriş kendi saatinde çıkar.", 18)
	_dugme("Kapat", Color("#e6eaf3"), _kapat, Color("#1d2a44")); _kutu.reset_size.call_deferred()
func _git(id: String, m: Array) -> void:
	_kapat(); gorev.birak(); gorev.rol = "hayat"; gorev.is_ = {"id": id, "yuk": ISLER[id][0], "odul": ISLER[id][5]}
	_son_yer = m[0]; _son_tur = m[1]
	rota.kur(konum, d.c.ll(m[0]), m[1])
func vardi() -> void:
	var id: String = gorev.is_.id; gorev.birak()
	if id == "komsu": gun.komsu = int(gun.get("komsu", 0)) + 1; kazan(15); _yaz(); soyle.emit("Komşu esnafın gönlünü aldın. +15 kredi"); return
	gun.bitti.append(id)
	soyle.emit("%s. +%d kredi" % [ISLER[id][8], ISLER[id][5]]); kazan(ISLER[id][5]); say("hayat")
	if id in ["kahvalti", "ogle", "aksam"]: say("yemek")
	if id == "cay": say("cay")
	_komsu_bul(_son_tur)
