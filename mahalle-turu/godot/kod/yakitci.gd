class_name Yakitci
extends Control
# Yakıt ekranı: istasyon herkese ücretsiz, biten depoyu reklam ya da aylık yol yardımı doldurur.
var magaza: Magaza
var reklam: Reklam
var canli: Canli
var _kutu := PanelContainer.new()
var _l := VBoxContainer.new()
var _y := 1.0
var _km := 0.0
signal secildi(ne: String)
signal kapandi
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; hide()
	_kutu.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 16)); add_child(_kutu); _l.add_theme_constant_override("separation", 10); _kutu.add_child(_l)
	var o := func() -> void: _kutu.position = ((size - _kutu.size) / 2).max(Vector2(8, 8))
	_kutu.resized.connect(o); resized.connect(o); magaza.degisti.connect(func() -> void:
		if visible: ac(_y, _km))
func ac(yakit: float, kalan: float) -> void:
	show(); _y = yakit; _km = kalan
	for c in _l.get_children(): _l.remove_child(c); c.queue_free()
	_yazi("Yakıtın bitti" if yakit <= 0.0 else "Yakıt: %%%d" % roundi(yakit * 100), 30, Arayuz.MAVI)
	_yazi("Bakıma %d km var" % ceili(kalan) if kalan > 0.0 else "Bakım zamanı geldi, sanayiye uğra", 18, Color("#1d2a44"))
	if magaza.abone(): _ekle("Çekici çağır, istasyonda depoyu doldur", Arayuz.MAVI, func() -> void: _sec("cekici"))
	if yakit > 0.0: _ekle("En yakın istasyona yol tarifi", Arayuz.MAVI, func() -> void: _sec("istasyon"))
	if not magaza.abone():
		if yakit < 0.95: _ekle("Reklam izle, depoyu doldur", Color("#0b6b4f"), func() -> void: _sec("reklam"))
		_ekle("Aylık yol yardımı · %s" % magaza.yazi("yakit_ay"), Color("#ffc71f"), func() -> void: magaza.al("yakit_ay"), Color("#101828"))
		_yazi("Çekici her çağırdığında ücretsiz gelir, depoyu doldurur. Açılış reklamı da çıkmaz. Abonelik iptal edene kadar her ay yenilenir, mağazadan dilediğin an iptal edebilirsin.", 15, Color("#475067"))
	else: _ekle("Aboneliği yönet", Color("#e6eaf3"), func() -> void: _sec("yonet"), Color("#1d2a44"))
	if canli.acik and (yakit < 0.2 or kalan <= 0.0): _ekle("Canlı yardım çağır", Color("#0b6b4f"), func() -> void: _sec("yardim"))
	if reklam.ayar_gerekli(): _ekle("Reklam gizlilik ayarları", Color("#e6eaf3"), func() -> void: _sec("gizlilik"), Color("#1d2a44"))
	if not magaza.abone(): _ekle("Gizlilik ve kullanım koşulları", Color("#e6eaf3"), func() -> void: _sec("kosul"), Color("#1d2a44"))
	_ekle("Kapat", Color("#e6eaf3"), func() -> void: _sec(""), Color("#1d2a44"))
	_kutu.reset_size.call_deferred()
func _yazi(t: String, b: int, c: Color) -> void:
	var n := Label.new(); n.text = t; n.custom_minimum_size.x = 560; n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; n.add_theme_font_size_override("font_size", b); n.add_theme_color_override("font_color", c); _l.add_child(n)
func _ekle(t: String, c: Color, f: Callable, y := Color.WHITE) -> void:
	var d := Button.new(); d.text = t; d.custom_minimum_size.y = 56; Menu.dugme_yap(d, c, y, 21); d.pressed.connect(f); _l.add_child(d)
func _sec(n: String) -> void: hide(); kapandi.emit(); secildi.emit(n)
