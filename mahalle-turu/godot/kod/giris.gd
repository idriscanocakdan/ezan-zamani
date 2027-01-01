class_name Giris
extends Control
# Açılış: Ünye görüntüsü, oyunun adı, tek büyük düğme. Şehir yüklenene kadar da bu ekran kalır.
const BAS := [41.13098, 37.28632, "Cumhuriyet Meydanı"]
const KREM := Color("#fff6e6")
var oyuncu: int = mini(Kayit.al("oyuncu", 0), 1)
var _sec := VBoxContainer.new()
var _bek := Label.new()
var _kisi := []
var _t := 0.0
signal basla
signal sokak
signal kaynak

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP
	var r := TextureRect.new(); r.texture = load("res://gorsel/giris.jpg"); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var g := GradientTexture2D.new(); g.gradient = Gradient.new(); g.gradient.set_color(0, Color(0.05, 0.08, 0.16, 0.86)); g.gradient.set_color(1, Color(0.05, 0.08, 0.16, 0.0)); g.fill_to = Vector2(0.75, 0.0)
	var p := TextureRect.new(); p.texture = g; p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	for n: TextureRect in [r, p]: add_child(n); n.set_anchors_preset(PRESET_FULL_RECT); n.offset_left = -140; n.offset_right = 140; n.offset_top = -80; n.offset_bottom = 80 # çentik payının altını da kaplar
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 20); add_child(v)
	v.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.offset_left = 72; v.offset_bottom = -24; v.mouse_filter = MOUSE_FILTER_IGNORE
	var b := _yazi("Ünye", 118, KREM); b.add_theme_constant_override("line_spacing", 0); v.add_child(b)
	_bek.text = "Yükleniyor"; _bek.add_theme_font_size_override("font_size", 26); _bek.add_theme_color_override("font_color", KREM); v.add_child(_bek)
	_sec.add_theme_constant_override("separation", 14); _sec.hide(); v.add_child(_sec)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); _sec.add_child(h)
	for i in 2:
		var d := Button.new(); d.text = ["Erkek", "Kadın"][i]; d.custom_minimum_size = Vector2(165, 58); h.add_child(d); _kisi.append(d); d.pressed.connect(func() -> void: oyuncu = i; _boya())
	var t := Button.new(); t.text = "Başla"; t.custom_minimum_size = Vector2(340, 84); Menu.dugme_yap(t, Color("#ffc71f"), Color("#101828"), 34); _sec.add_child(t); t.pressed.connect(func() -> void: basla.emit())
	var s := Button.new(); s.text = "Başka sokaktan başla"; s.custom_minimum_size = Vector2(340, 52); Menu.dugme_yap(s, Color(0, 0, 0, 0), KREM, 21); _sec.add_child(s); s.pressed.connect(func() -> void: sokak.emit())
	var k := Button.new(); k.text = "Harita © OpenStreetMap, Overture"; Menu.dugme_yap(k, Color(0, 0, 0, 0), Color(KREM, 0.85), 15); add_child(k); k.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT, PRESET_MODE_MINSIZE, 6); k.offset_left = 54; k.pressed.connect(func() -> void: kaynak.emit())
	_boya()
func _yazi(t: String, b: int, c: Color) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", b); l.add_theme_color_override("font_color", c); return l
func _boya() -> void:
	for i in 2: Menu.dugme_yap(_kisi[i], KREM if oyuncu == i else Color(0.05, 0.08, 0.16, 0.72), Color("#101828") if oyuncu == i else KREM, 22)
func hazir(eski := false) -> void: # eski oyuncu yalnızca devam eder
	_bek.hide(); _sec.show(); _sec.get_child(0).visible = not eski; _sec.get_child(2).visible = not eski; _sec.get_child(1).text = "Devam et" if eski else "Başla"
func bekle() -> void: _sec.hide(); _bek.show()
func kapat() -> void:
	if not visible: return
	var w := create_tween(); w.tween_property(self, "modulate:a", 0.0, 0.5); mouse_filter = MOUSE_FILTER_IGNORE; w.tween_callback(hide)
func _process(dt: float) -> void:
	if _bek.visible and visible: _t += dt; _bek.text = "Yükleniyor" + ".".repeat(int(_t * 2.0) % 4)
