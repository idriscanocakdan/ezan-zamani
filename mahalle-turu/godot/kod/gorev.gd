class_name Gorev
extends Control
# Meslekler paneli, kredi ve cezalar. Canlıda ödülü sunucu hesaplar; bağlantı koparsa kargo işi cihazda sürer.
const BEKLEYEN := ["polis", "cekici", "tamirci"] # canlıda başka oyuncuyu bekleyen işler
const AD := {"kargo": "Kargocu", "polis": "Polis"}
var d: Dunya
var canli: Canli
var rota: Rota
var konum := Vector2.ZERO
var kredi := 0
var rol := ""
var is_ := {}
var durum := {}
var aranma := 0.0
var tehdit := 0.0
var _isler := VBoxContainer.new()
var _ic: BoxContainer
var _kutu := PanelContainer.new()
signal soyle(s: String)
signal kapandi
signal teslim(n: int, temiz: bool)
signal gunluk
signal profil
var yer_bul: Callable # yakındaki dükkânlar
var _bas: Label
var _acik: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; hide()
	kredi = Kayit.al("kredi", 0)
	_kutu.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 16)); add_child(_kutu)
	var h := BoxContainer.new(); _ic = h; h.add_theme_constant_override("separation", 22); _kutu.add_child(h)
	var s := VBoxContainer.new(); s.add_theme_constant_override("separation", 8); h.add_child(s)
	_bas = _yazi("", 28, 540, Arayuz.MAVI); _acik = _yazi("", 18, 540); s.add_child(_bas); s.add_child(_acik)
	_isler.add_theme_constant_override("separation", 8); _isler.custom_minimum_size = Vector2(540, 222); s.add_child(_isler)
	var z := VBoxContainer.new(); z.add_theme_constant_override("separation", 8); h.add_child(z)
	z.add_child(_yazi("Günlük hayat ve görevler", 22, 380, Color("#a3141c"))); z.add_child(_yazi("Öğün, çay, okul ve alışveriş işleri. Her gün üç yeni görev.", 18, 380)); z.add_child(_dugme("Günlük işleri aç", Color("#0b6b4f"), func() -> void: hide(); gunluk.emit()))
	z.add_child(_yazi("Meslek ve oyuncu", 22, 380, Color("#1d4f9e"))); z.add_child(_dugme("Mesleğini değiştir", Color("#1d4f9e"), func() -> void: hide(); profil.emit()))
	var g := _dugme("Kapat", Color("#e6eaf3"), _kapat); g.add_theme_color_override("font_color", Color("#1d2a44")); z.add_child(g)
	_kutu.resized.connect(_ortala); resized.connect(_ortala)
	canli.mesaj.connect(_mesaj); canli.koptu.connect(_koptu); rota.vardi.connect(_vardi)

func _ortala() -> void:
	if _ic.vertical != (size.x < 1000.0): _ic.vertical = size.x < 1000.0; _kutu.reset_size.call_deferred()
	_yer()
func _yer() -> void: _kutu.position = ((size - _kutu.size) / 2).max(Vector2(8, 8))
func _yazi(t: String, b: int, en: float, c := Color("#475067")) -> Label:
	var l := Label.new(); l.text = t; l.custom_minimum_size.x = en; l.add_theme_font_size_override("font_size", b); l.add_theme_color_override("font_color", c); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; return l
func _dugme(t: String, c: Color, f: Callable) -> Button:
	var b := Button.new(); b.text = t; b.custom_minimum_size.y = 54; Menu.dugme_yap(b, c, Color.WHITE); b.pressed.connect(f); return b
func _kapat() -> void: hide(); kapandi.emit()

var _oneri := []
func ac(k: Vector2) -> void:
	var m := Profil.su_an(); _bas.text = Profil.MESLEK[m][0]
	_acik.text = {"kargocu": "Kargoyu adrese götür, krediyi kazan.", "taksici": "Önce yolcuyu al, sonra gideceği sokağa bırak.", "minibus": "Üç duraktan yolcuları topla, son durakta indir. Her durak 15 kredi daha kazandırır.", "ambulans": "Hastayı al ve süre dolmadan yetiştir. Zamanında varırsan 30 kredi fazla.", "cekici": "Yolda kalan arabayı al, istasyona götür. Canlıda yakıtı biten oyunculara da gidersin.", "tamirci": "Parçayı al, arızalı arabaya götür. Canlıda bakımı gelen oyunculara da gidersin.", "esnaf": "Önce malı çarşıdan al, sonra müşteriye götür.", "polis": "Kırmızıda geçen ya da sınırı çok aşan oyuncu aranır. 14 metre yaklaş, 4 saniye peşinde kal, 50 kredi kazan."}[m] + ("" if m == "polis" else " Yolda hiç ceza yemezsen yüzde 25 bonus alırsın.")
	konum = k; show(); _kutu.reset_size.call_deferred(); _oneri = []; _isler_bosalt("Yakındaki işler aranıyor")
	if m == "polis": _isler_bosalt(); _isler.add_child(_dugme("Göreve başla", Color("#1d4f9e"), _bekle.bind(m))); return
	if d.sunucu == "":
		_oneri = Yerel.isler(d, d.c.xz(k.x, k.y)); _donustur(m); _ciz_isler()
		if _oneri.is_empty(): _isler_bosalt("Bu çevrede teslimat yapılacak sokak yok.")
		return
	var r := await d._indir(d.sunucu + "/api/isler?lat=%.5f&lon=%.5f" % [k.x, k.y])
	var j: Variant = JSON.parse_string(r[0].get_string_from_utf8()) if r else null
	if not j is Array or j.is_empty(): _isler_bosalt("Şu an iş gelmedi. Paneli kapatıp yeniden aç." if not r else "Bu çevrede teslimat yapılacak sokak yok."); return
	_oneri = j; _donustur(m); _ciz_isler()
const YOLCU := ["Öğretmen", "Öğrenci", "Hemşire", "Emekli amca", "Turist", "Düğün davetlisi", "Aceleci yolcu"]
const MAL := {"Bakkal": "Erzak kolisi", "Market": "Market siparişi", "Manav": "Meyve sebze kasası", "Kasap": "Et siparişi", "Fırın": "Sıcak ekmek", "Mobilya": "Sandalye", "Çiçekçi": "Çiçek buketi", "Hırdavat": "Boya ve fırça", "Kitapçı": "Kitap kolisi", "Giyim": "Takım elbise", "Ayakkabı": "Ayakkabı kolisi", "Elektronik": "Televizyon"}
func _donustur(m: String) -> void: # önce bir ya da birkaç yere uğranan işler
	if m in ["kargocu", "polis"]: return
	var tum: Array = Hayat.YEMEK + Hayat.ESNAF + ["Okul", "Hastane", "Market", "Eczane"]
	var tur: Array = {"esnaf": MAL.keys(), "tamirci": ["Oto Tamir", "Hırdavat", "Elektronik"], "ambulans": ["Hastane", "Sağlık Merkezi"]}.get(m, tum)
	var y: Array = yer_bul.call(tur); var l := []; var ad := YOLCU.duplicate(); ad.shuffle()
	var ilac := m == "ambulans" and y.is_empty() # yakında hastane yoksa eczaneden hastaya ilaç yetiştirir
	if ilac: y = yer_bul.call(["Eczane"])
	if m == "tamirci" and y.is_empty(): y = yer_bul.call(tum)
	var ist := d.istasyon(d.c.xz(konum.x, konum.y))
	for o: Dictionary in _oneri:
		var h := d.c.xz(o.la, o.lo); var sokak: String = o.ad; var ugra := []
		if m == "cekici" or (m == "ambulans" and not ilac): # önce sokaktaki adrese, sonra kuruma
			var son := ist if m == "cekici" else (y[0][0] as Vector2 if y else Vector2.INF)
			if son == Vector2.INF or son.distance_to(h) < 240.0: continue
			ugra = [[h, sokak]]; o.ad = "Benzin istasyonu" if m == "cekici" else y[0][1]; h = son; var g := d.c.ll(son); o.la = g.x; o.lo = g.y
		else:
			for q: Array in y.duplicate():
				if ugra.size() < (3 if m == "minibus" else 1) and q[0].distance_to(h) > 240.0: ugra.append(q); y.erase(q)
			if ugra.size() < (3 if m == "minibus" else 1): continue
		var u: float = ugra[-1][0].distance_to(h); var k: String = ugra[0][1]
		o.ugra = ugra; o.m = roundi(u); o.odul = roundi(40.0 + u / 1000.0 * 45.0); o.ek = 45 if m == "minibus" else 0
		match m:
			"taksici": o.yuk = "%s, %s önünde" % [ad.pop_back(), k]
			"esnaf": o.yuk = "%s, %s" % [MAL[k], k]
			"minibus": o.yuk = "Yolcular, 3 durak"
			"ambulans": o.yuk = "İlaç, Eczane" if ilac else "Hasta, %s" % k
			"cekici": o.yuk = "Yolda kalan araba, %s" % k
			"tamirci": o.yuk = "Yedek parça, %s" % k
		l.append(o)
	_oneri = l
	if l.is_empty(): _isler_bosalt("Yakında uygun iş yok. Biraz ilerleyip yeniden bak.")
func _alis(o: Dictionary) -> void:
	_kapat(); birak(); rol = "alis"; is_ = o.duplicate(); is_.ihlal = 0; is_.ugra = o.ugra.duplicate(); _ugra()
func _ugra() -> void:
	var q: Array = is_.ugra[0]; rota.kur(d.c.xz(konum.x, konum.y), d.c.ll(q[0]), q[1]); soyle.emit("Önce %s: %s" % ["durağa uğra" if Profil.su_an() == "minibus" else "buradan al", q[1]])
func _isler_bosalt(t := "") -> void:
	for c in _isler.get_children(): c.queue_free()
	if t: _isler.add_child(_yazi(t, 18, 540))
func _ciz_isler() -> void:
	if _oneri.is_empty(): return
	_isler_bosalt()
	for o: Dictionary in _oneri:
		var b := _dugme("%s  ·  %s  ·  %d kredi\n%s" % [o.yuk, Arayuz._uz(o.m), o.odul, o.ad], Arayuz.MAVI, (_alis if o.has("ugra") else kargo).bind(o))
		b.custom_minimum_size.y = 68; b.add_theme_font_size_override("font_size", 19); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.clip_text = true; _isler.add_child(b)
	if Profil.su_an() in ["cekici", "tamirci"] and canli.acik: _isler.add_child(_dugme("Canlı çağrı bekle", Color("#0b6b4f"), _bekle.bind(Profil.su_an())))

func kargo(o: Dictionary) -> void:
	_kapat(); birak(); rol = "kargo"
	is_ = o.duplicate(); is_.ihlal = o.get("ihlal", 0); is_.ek = o.get("ek", 0); is_.yerel = not canli.acik
	canli.yolla({"t": "is", "rol": "kargo", "hedef": [o.la, o.lo]})
	rota.kur(d.c.xz(konum.x, konum.y), Vector2(o.la, o.lo), o.ad)
	is_.sure = 25.0 + float(o.m) / 6.0 if Profil.su_an() == "ambulans" else 0.0
	soyle.emit("Alındı: %s. Adres: %s" % [o.yuk.split(",")[0], o.ad])
func _bekle(m: String) -> void:
	_kapat()
	if not canli.acik: soyle.emit("Bu iş canlı bağlantı ister. Birazdan yeniden dene."); return
	birak(); rol = m; canli.yolla({"t": "is", "rol": m}); soyle.emit("Polis oldun. Aranan sürücüyü bekle." if m == "polis" else "Canlı çağrı bekliyorsun. Yardım isteyen çıkınca burada görünür.")
func ceza(ne: String, n: int, agir: bool) -> bool:
	if rol == "polis": return false
	if rol in ["kargo", "alis"]: is_.ihlal += 1
	canli.yolla({"t": "ihlal", "agir": agir}); _kazan(-n)
	soyle.emit("%s. Ceza: %d kredi" % [ne, n]); return true
func birak() -> void:
	if rol == "": return
	if not rol in ["hayat", "alis"]: canli.yolla({"t": "is-birak"})
	rol = ""; is_ = {}; durum = {}
func _koptu() -> void:
	aranma = 0.0
	if rol == "kargo": is_.yerel = true
	elif rol in BEKLEYEN: rol = ""; durum = {}; soyle.emit("Bağlantı koptu, görev bitti")
var isteydi := false # varış bir işe aitti
func _vardi() -> void:
	isteydi = rol != ""
	if rol == "alis":
		is_.ugra.pop_front()
		if is_.ugra.is_empty(): kargo.call_deferred(is_)
		else: _ugra.call_deferred()
		return
	if rol != "kargo": return
	if is_.yerel: _teslim(int(is_.odul), 0 if is_.ihlal else roundi(is_.odul * 0.25))
	else: canli.yolla({"t": "is-bitir"})
func _teslim(n: int, temiz: int) -> void:
	n += int(is_.get("ek", 0)) + (30 if is_.get("sure", 0.0) > 0.01 else 0)
	_kazan(n + temiz); teslim.emit(n + temiz, temiz > 0); rol = ""; is_ = {}; durum = {}
	soyle.emit("İş tamam: +%d kredi" % (n + temiz) + (", %d temiz sürüş bonusu" % temiz if temiz else ""))
func _kazan(n: int) -> void:
	kredi = maxi(0, kredi + n)
	Kayit.yaz("kredi", kredi)
func _process(dt: float) -> void:
	aranma = maxf(0.0, aranma - dt)
	if rol == "kargo" and is_.get("sure", 0.0) > 0.0: is_.sure = maxf(0.001, is_.sure - dt)
func _mesaj(m: Dictionary) -> void:
	match m.t:
		"isd": durum = m
		"ara": aranma = m.sn; tehdit = m.tehdit
		"yakalandi": aranma = 0.0; _kazan(-int(m.kredi)); soyle.emit("%s seni yakaladı. Ceza: %d kredi" % [m.kim, int(m.kredi)])
		"is":
			if m.get("rol") == null: rol = ""; is_ = {}; rota.iptal(); soyle.emit("Bu iş artık geçerli değil")
			elif rol == "kargo" and m.rol == "kargo": is_.odul = int(m.deger)
		"odul":
			if m.neden == "teslim": _teslim(int(m.kredi) - int(m.temiz), int(m.temiz))
			else: _kazan(int(m.kredi)); soyle.emit("%s %s: +%d kredi" % [m.kim, "yakalandı" if m.neden == "polis" else "yardımını aldı", int(m.kredi)])
		"varmadi": soyle.emit("Teslimat kabul edilmedi, adrese biraz daha yaklaş"); rota.kur(d.c.xz(konum.x, konum.y), Vector2(is_.la, is_.lo), is_.ad)

func satir() -> String:
	if aranma > 0.0: return "Aranıyorsun · %d sn kaç" % ceili(aranma)
	if rol == "kargo": return "%s · %d kredi%s" % [is_.yuk, is_.odul, (" · %d sn" % ceili(is_.sure)) if is_.get("sure", 0.0) > 0.01 else ("" if is_.ihlal else " · temiz sürüş")]
	if rol == "alis": return "Alınacak: %s" % is_.yuk
	if rol == "": return ""
	if rol == "hayat": return "%s · %d kredi" % [is_.yuk, is_.odul]
	var ad: String = Profil.MESLEK[rol][0]
	if not durum.has("kim"): return "%s · yakında %s yok" % [ad, "aranan" if rol == "polis" else "çağrı"]
	return "%s · %s %s" % [ad, durum.kim, Arayuz._uz(durum.m)]
func renk() -> Color: return Color("#a3141c") if aranma > 0.0 else (Color("#8a5a00") if rol in ["kargo", "alis"] else (Color("#0b6b4f") if rol == "hayat" else Color("#1d4f9e")))
func cubuk() -> float: return tehdit if aranma > 0.0 else (durum.get("dolum", 0.0) if rol in BEKLEYEN else 0.0)
