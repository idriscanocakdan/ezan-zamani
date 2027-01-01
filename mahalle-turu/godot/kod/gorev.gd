class_name Gorev
extends Control
# Meslekler paneli, kredi ve cezalar. Canlıda ödülü sunucu hesaplar; bağlantı koparsa kargo işi cihazda sürer.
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

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; hide()
	kredi = Kayit.al("kredi", 0)
	_kutu.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 16)); add_child(_kutu)
	var h := BoxContainer.new(); _ic = h; h.add_theme_constant_override("separation", 22); _kutu.add_child(h)
	var s := VBoxContainer.new(); s.add_theme_constant_override("separation", 8); h.add_child(s)
	s.add_child(_yazi("Kargocu", 28, 540, Arayuz.MAVI)); s.add_child(_yazi("Kargoyu adrese götür, krediyi kazan. Yolda hiç ceza yemezsen yüzde 25 bonus alırsın.", 18, 540))
	_isler.add_theme_constant_override("separation", 8); _isler.custom_minimum_size = Vector2(540, 222); s.add_child(_isler)
	var z := VBoxContainer.new(); z.add_theme_constant_override("separation", 8); h.add_child(z)
	z.add_child(_yazi("Polis", 28, 380, Color("#1d4f9e"))); z.add_child(_yazi("Kırmızıda geçen ya da sınırı çok aşan oyuncu aranır. 14 metre yaklaş, 4 saniye peşinde kal, 50 kredi kazan.", 18, 380))
	z.add_child(_dugme("Polis ol", Color("#1d4f9e"), _polis))
	z.add_child(_yazi("Günlük hayat ve görevler", 22, 380, Color("#a3141c"))); z.add_child(_yazi("Öğün, çay, okul ve alışveriş işleri. Her gün üç yeni görev.", 18, 380)); z.add_child(_dugme("Günlük işleri aç", Color("#0b6b4f"), func() -> void: hide(); gunluk.emit()))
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
	konum = k; show(); _kutu.reset_size.call_deferred(); _oneri = []; _isler_bosalt("Yakındaki işler aranıyor")
	if d.sunucu == "":
		_oneri = Yerel.isler(d, d.c.xz(k.x, k.y)); _ciz_isler()
		if _oneri.is_empty(): _isler_bosalt("Bu çevrede teslimat yapılacak sokak yok.")
		return
	var r := await d._indir(d.sunucu + "/api/isler?lat=%.5f&lon=%.5f" % [k.x, k.y])
	var j: Variant = JSON.parse_string(r[0].get_string_from_utf8()) if r else null
	if not j is Array or j.is_empty(): _isler_bosalt("Şu an iş gelmedi. Paneli kapatıp yeniden aç." if not r else "Bu çevrede teslimat yapılacak sokak yok."); return
	_oneri = j; _ciz_isler()
func _isler_bosalt(t := "") -> void:
	for c in _isler.get_children(): c.queue_free()
	if t: _isler.add_child(_yazi(t, 18, 540))
func _ciz_isler() -> void:
	if _oneri.is_empty(): return
	_isler_bosalt()
	for o: Dictionary in _oneri:
		var b := _dugme("%s  ·  %s  ·  %d kredi\n%s" % [o.yuk, Arayuz._uz(o.m), o.odul, o.ad], Arayuz.MAVI, kargo.bind(o))
		b.custom_minimum_size.y = 68; b.add_theme_font_size_override("font_size", 19); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.clip_text = true; _isler.add_child(b)

func kargo(o: Dictionary) -> void:
	_kapat(); birak(); rol = "kargo"
	is_ = o.duplicate(); is_.ihlal = 0; is_.yerel = not canli.acik
	canli.yolla({"t": "is", "rol": "kargo", "hedef": [o.la, o.lo]})
	rota.kur(d.c.xz(konum.x, konum.y), Vector2(o.la, o.lo), o.ad)
	soyle.emit("%s arabada. Adres: %s" % [o.yuk, o.ad])
func _polis() -> void:
	_kapat()
	if not canli.acik: soyle.emit("Polislik canlı bağlantı ister. Birazdan yeniden dene."); return
	birak(); rol = "polis"; canli.yolla({"t": "is", "rol": "polis"}); soyle.emit("Polis oldun. Aranan sürücüyü bekle.")
func ceza(ne: String, n: int, agir: bool) -> bool:
	if rol == "polis": return false
	if rol == "kargo": is_.ihlal += 1
	canli.yolla({"t": "ihlal", "agir": agir}); _kazan(-n)
	soyle.emit("%s. Ceza: %d kredi" % [ne, n]); return true
func birak() -> void:
	if rol == "": return
	if rol != "hayat": canli.yolla({"t": "is-birak"})
	rol = ""; is_ = {}; durum = {}
func _koptu() -> void:
	aranma = 0.0
	if rol == "kargo": is_.yerel = true
	elif rol == "polis": rol = ""; durum = {}; soyle.emit("Bağlantı koptu, görev bitti")
func _vardi() -> void:
	if rol != "kargo": return
	if is_.yerel: _teslim(int(is_.odul), 0 if is_.ihlal else roundi(is_.odul * 0.25))
	else: canli.yolla({"t": "is-bitir"})
func _teslim(n: int, temiz: int) -> void:
	_kazan(n + temiz); teslim.emit(n + temiz, temiz > 0); rol = ""; is_ = {}; durum = {}
	soyle.emit("Teslim edildi: +%d kredi" % (n + temiz) + (", %d temiz sürüş bonusu" % temiz if temiz else ""))
func _kazan(n: int) -> void:
	kredi = maxi(0, kredi + n)
	Kayit.yaz("kredi", kredi)
func _process(dt: float) -> void: aranma = maxf(0.0, aranma - dt)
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
			else: _kazan(int(m.kredi)); soyle.emit("%s yakalandı: +%d kredi" % [m.kim, int(m.kredi)])
		"varmadi": soyle.emit("Teslimat kabul edilmedi, adrese biraz daha yaklaş"); rota.kur(d.c.xz(konum.x, konum.y), Vector2(is_.la, is_.lo), is_.ad)

func satir() -> String:
	if aranma > 0.0: return "Aranıyorsun · %d sn kaç" % ceili(aranma)
	if rol == "kargo": return "%s · %d kredi%s" % [is_.yuk, is_.odul, "" if is_.ihlal else " · temiz sürüş"]
	if rol == "": return ""
	if rol == "hayat": return "%s · %d kredi" % [is_.yuk, is_.odul]
	if not durum.has("kim"): return "Polis · yakında aranan yok"
	return "Polis · %s %s" % [durum.kim, Arayuz._uz(durum.m)]
func renk() -> Color: return Color("#a3141c") if aranma > 0.0 else (Color("#8a5a00") if rol == "kargo" else (Color("#0b6b4f") if rol == "hayat" else Color("#1d4f9e")))
func cubuk() -> float: return tehdit if aranma > 0.0 else (durum.get("dolum", 0.0) if rol == "polis" else 0.0)
