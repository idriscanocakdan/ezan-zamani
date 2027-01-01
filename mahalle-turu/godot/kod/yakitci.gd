class_name Yakitci
extends Control
# Yakıt ekranı: ücretsiz çekici her zaman var, reklam ve sınırsız yakıt isteğe bağlı.
var magaza: Magaza
var reklam: Reklam
var _kutu := PanelContainer.new()
var _l := VBoxContainer.new()
signal secildi(ne: String)
signal kapandi
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; hide()
	_kutu.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 16)); add_child(_kutu); _l.add_theme_constant_override("separation", 10); _kutu.add_child(_l)
	var o := func() -> void: _kutu.position = ((size - _kutu.size) / 2).max(Vector2(8, 8))
	_kutu.resized.connect(o); resized.connect(o); magaza.degisti.connect(func() -> void:
		if visible: _sec("doldur"))
func ac(yakit: float) -> void:
	show()
	for c in _l.get_children(): _l.remove_child(c); c.queue_free()
	var b := Label.new(); b.text = "Yakıtın bitti" if yakit <= 0.0 else "Yakıt: %%%d" % roundi(yakit * 100); b.add_theme_font_size_override("font_size", 30); b.add_theme_color_override("font_color", Arayuz.MAVI); _l.add_child(b)
	_ekle("Çekiciyle istasyona git · ücretsiz", Arayuz.MAVI, func() -> void: _sec("cekici"))
	_ekle("Reklam izle, depoyu doldur", Color("#0b6b4f"), func() -> void: _sec("reklam"))
	var y := Label.new(); y.text = "Sınırsız yakıt"; y.add_theme_font_size_override("font_size", 20); y.add_theme_color_override("font_color", Color("#1d2a44")); _l.add_child(y)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); _l.add_child(h)
	for u: Array in [["yakit_hafta", "Haftalık"], ["yakit_ay", "Aylık"], ["yakit_yil", "Yıllık"]]:
		var d := Button.new(); d.text = "%s\n%s" % [u[1], magaza.yazi(u[0])]; d.custom_minimum_size = Vector2(190, 72); Menu.dugme_yap(d, Color("#ffc71f"), Color("#101828"), 17); d.pressed.connect(func() -> void: magaza.al(u[0])); h.add_child(d)
	var n := Label.new(); n.text = "Abonelik, iptal edene kadar her dönem otomatik yenilenir. Mağazadan dilediğin an iptal edebilirsin."; n.custom_minimum_size.x = 580; n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; n.add_theme_font_size_override("font_size", 15); n.add_theme_color_override("font_color", Color("#475067")); _l.add_child(n)
	_ekle("Aboneliği yönet", Color("#e6eaf3"), func() -> void: _sec("yonet"), Color("#1d2a44"))
	if reklam.ayar_gerekli(): _ekle("Reklam gizlilik ayarları", Color("#e6eaf3"), func() -> void: _sec("gizlilik"), Color("#1d2a44"))
	_ekle("Kapat", Color("#e6eaf3"), func() -> void: _sec(""), Color("#1d2a44"))
	_kutu.reset_size.call_deferred()
func _ekle(t: String, c: Color, f: Callable, y := Color.WHITE) -> void:
	var d := Button.new(); d.text = t; d.custom_minimum_size.y = 56; Menu.dugme_yap(d, c, y, 21); d.pressed.connect(f); _l.add_child(d)
func _sec(n: String) -> void: hide(); kapandi.emit(); secildi.emit(n)
