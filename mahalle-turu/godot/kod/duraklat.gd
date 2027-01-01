class_name Duraklat
extends Control
# Oyunu durduran menü: görev durumu, işler, garaj, ayarlar, gizlilik. Geri tuşu da burayı açar.
var hikaye: Hikaye
var magaza: Magaza
var reklam: Reklam
var kalite: Kalite
var arabada := false
var araba_var := false
var _kutu := PanelContainer.new()
var _l := VBoxContainer.new()
var _kay := ScrollContainer.new()
signal secildi(ne: String)
signal kapandi
const KONTROL := "Yürürken: soldaki çubuk yürütür, Koş düğmesi koşturur, ekranı sürüklemek bakış yönünü çevirir.\nArabada: oklar direksiyon, Gaz ve Fren sağda. P el freni, Drift arkayı kaydırır. Bakış düğmesi araç içi ve dışı görünüm arasında geçer.\nKonuş ve Bin düğmeleri yaklaşınca çıkar. Sarı çizgi ve ok seni göreve götürür. Hedef uzaksa dolmuşa binebilirsin."
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; hide()
	var k := ColorRect.new(); k.color = Color(0.03, 0.06, 0.14, 0.6); k.mouse_filter = MOUSE_FILTER_IGNORE; add_child(k); k.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_kutu.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 16)); add_child(_kutu); _kutu.add_child(_kay); _kay.add_child(_l)
	_kay.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; _l.size_flags_horizontal = SIZE_EXPAND_FILL; _l.add_theme_constant_override("separation", 10); resized.connect(_yer)
func _dizil() -> void: # yazılar genişliği öğrenince boy yeniden ölçülür
	_kutu.modulate.a = 0.0
	for i in 2: _yer(); await get_tree().process_frame
	_yer(); _kutu.modulate.a = 1.0
func _yer() -> void:
	var w := minf(620.0, size.x - 40.0); _kutu.size = Vector2(w, 0); _kay.custom_minimum_size = Vector2(w - 36.0, minf(_l.get_combined_minimum_size().y, size.y - 60.0)); _kutu.reset_size()
	_kutu.position = ((size - _kutu.size) / 2.0).max(Vector2(8, 8))
func ac() -> void:
	show(); get_tree().paused = true; AudioServer.set_bus_mute(0, true); _ana()
func kapat(ne := "") -> void:
	hide(); get_tree().paused = false; ses_uygula(); kapandi.emit()
	if ne: secildi.emit(ne)
static func ses_uygula() -> void:
	var s: float = Kayit.al("ses", 1.0); AudioServer.set_bus_mute(0, s <= 0.01); AudioServer.set_bus_volume_db(0, linear_to_db(maxf(s, 0.01)))
func _bos(t: String) -> void:
	for c in _l.get_children(): _l.remove_child(c); c.queue_free()
	_yazi(t, 32, Arayuz.MAVI); _kay.scroll_vertical = 0; _dizil()
func _ana() -> void:
	_bos("Oyun durdu")
	if hikaye.bitti(): _yazi("Hikâye bitti. Ünye artık senin: çalış, gez, tarihi yerleri topla.", 19)
	else:
		var b := 0
		for i in hikaye.no + 1: b += 1 if GOREVLER[i].has("bolum") else 0
		_yazi("%d. bölüm · Görev %d / %d\n%s" % [b, hikaye.no + 1, GOREVLER.size(), GOREVLER[hikaye.no].ad], 20)
	_dugme("Devam et", Arayuz.MAVI, kapat)
	if araba_var: _iki(["İşler", "gorev"], ["Garaj", "garaj"]); _iki(["Yakıt ve bakım", "yakit"], ["Farlar", "far"])
	_ikif(["Ayarlar", _ayar], ["Nasıl oynanır", func() -> void: _bos("Nasıl oynanır"); _yazi(KONTROL, 20); _dugme("Geri", ACIK, _ana, KOYU)])
	_ikif(["Gizlilik ve koşullar", func() -> void: _metin("Gizlilik ve koşullar", FileAccess.get_file_as_string("res://veri/gizlilik.txt"))], ["Kaynaklar", func() -> void: _metin("Kaynaklar ve lisanslar", Menu.KAYNAK)])
const GOREVLER := HikayeVeri.GOREV
const ACIK := Color("#e6eaf3")
const KOYU := Color("#1d2a44")
func _metin(b: String, t: String) -> void: _bos(b); _dugme("Geri", ACIK, _ana, KOYU); _yazi(t, 17)
func _ayar() -> void:
	_bos("Ayarlar")
	_yazi("Ses", 20); var s := HSlider.new(); s.max_value = 1.0; s.step = 0.05; s.value = Kayit.al("ses", 1.0); s.custom_minimum_size.y = 48; s.value_changed.connect(func(v: float) -> void: Kayit.yaz("ses", v)); _l.add_child(s)
	var ad := ["Yüksek", "Orta", "Düşük", "En akıcı"]
	_dugme("Grafik: " + (ad[kalite.no] if kalite.kilit else "Otomatik (%s)" % ad[kalite.no].to_lower()), ACIK, func() -> void: kalite.sonraki(); _ayar(), KOYU)
	_dugme("Kamera sürükleme: " + ("ters" if Arayuz.ters else "normal"), ACIK, func() -> void: Arayuz.ters = not Arayuz.ters; Kayit.yaz("kam_ters", Arayuz.ters); _ayar(), KOYU)
	_dugme("Satın alımları geri yükle", ACIK, func() -> void: magaza.yenile(); kapat("geriyukle"), KOYU)
	if reklam.ayar_gerekli(): _dugme("Reklam gizlilik ayarları", ACIK, func() -> void: kapat("gizlilik"), KOYU)
	_dugme("Hikâyeye baştan başla", ACIK, _sor, KOYU); _dugme("Geri", Arayuz.MAVI, _ana)
func _sor() -> void:
	_bos("Hikâye baştan başlasın mı?"); _yazi("Görevlerin ve görevden gelen araban sıfırlanır. Kredin ve satın aldıkların kalır.", 20)
	_dugme("Vazgeç", Arayuz.MAVI, _ayar); _dugme("Evet, baştan başla", Color("#a3141c"), func() -> void: kapat("bastan"))
func _yazi(t: String, b: int, c := KOYU) -> void:
	var n := Label.new(); n.text = t; n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; n.add_theme_font_size_override("font_size", b); n.add_theme_color_override("font_color", c); _l.add_child(n)
func _yap(t: String, c: Color, f: Callable, y: Color) -> Button:
	var d := Button.new(); d.text = t; d.custom_minimum_size.y = 60; d.size_flags_horizontal = SIZE_EXPAND_FILL; Menu.dugme_yap(d, c, y, 21); d.pressed.connect(f); return d
func _dugme(t: String, c: Color, f: Callable, y := Color.WHITE) -> void: _l.add_child(_yap(t, c, f, y))
func _iki(a: Array, b: Array) -> void: _ikif([a[0], func() -> void: kapat(a[1])], [b[0], func() -> void: kapat(b[1])])
func _ikif(a: Array, b: Array) -> void:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); h.add_child(_yap(a[0], ACIK, a[1], KOYU)); h.add_child(_yap(b[0], ACIK, b[1], KOYU)); _l.add_child(h)
