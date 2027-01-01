class_name Profil
extends Control
# İlk açılışta oyuncu ve meslek seçimi. Seçim yalnızca görünüşü ve unvanı değiştirir, kazanç herkese aynıdır.
const OYUNCU := [["Erkek", 0], ["Kadın", 1]] # ikinci sayı sıralama unvanı
const MESLEK := {"kargocu": ["Kargocu", "Paketi adrese götür, ceza yemeden vardığında bonus al."], "taksici": ["Taksici", "Yolcuyu al, gideceği sokağa bırak."],
	"minibus": ["Minibüsçü", "Duraklardan yolcuları topla, son durağa götür."], "ambulans": ["Ambulans", "Hastayı al, hastaneye zamanında yetiştir."], "cekici": ["Çekici", "Yolda kalan arabayı al, istasyona götür."], "tamirci": ["Tamirci", "Parçayı al, arızalı arabaya götür."],
	"esnaf": ["Esnaf", "Çarşıdan malı al, müşterinin kapısına götür."], "polis": ["Polis", "Canlıda kırmızıda geçen oyuncunun peşine düş."]}
const RENK := {"kargocu": "#b5651d", "taksici": "#ffc71f", "minibus": "#1f8fa8", "ambulans": "#b3261e", "cekici": "#d9601a", "tamirci": "#56707e", "esnaf": "#0b6b4f", "polis": "#1d4f9e"}
var oyuncu: int = mini(Kayit.al("oyuncu", 0), 1)
var meslek: String = Kayit.al("meslek", "kargocu")
var _kutu := PanelContainer.new()
var _l := VBoxContainer.new()
signal bitti
static func secildi() -> bool: return Kayit.al("profil", false)
static func su_an() -> String: return Kayit.al("meslek", "kargocu")

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; hide()
	_kutu.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 16)); add_child(_kutu); _l.add_theme_constant_override("separation", 9); _kutu.add_child(_l)
	var o := func() -> void: _kutu.position = ((size - _kutu.size) / 2).max(Vector2(8, 8))
	_kutu.resized.connect(o); resized.connect(o)
func _draw() -> void:
	if not secildi(): draw_rect(Rect2(Vector2.ZERO, size), Arayuz.MAVI)
func ac() -> void: show(); _ciz(); queue_redraw()
func _ciz() -> void:
	for c in _l.get_children(): _l.remove_child(c); c.queue_free()
	var u := HBoxContainer.new(); u.add_theme_constant_override("separation", 18); _l.add_child(u)
	var r := Resim.new(); r.oyuncu = oyuncu; r.meslek = meslek; r.custom_minimum_size = Vector2(124, 138); u.add_child(r)
	var s := VBoxContainer.new(); u.add_child(s)
	var ilk := not secildi()
	s.add_child(_yazi("Deniz kim olsun?" if ilk else "Mesleğini seç", 30, 430, Arayuz.MAVI))
	s.add_child(_yazi("Deniz Kaptanoğlu, cebinde beş kuruş olmadan Ünye'ye dönüyor. Gerisi sana kalmış." if ilk else "Kazanç her meslekte aynıdır, yaptığın iş değişir.", 18, 430))
	_l.add_child(_yazi("Oyuncu", 19, 570, Color("#1d2a44")))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); _l.add_child(h)
	for o: Array in OYUNCU:
		h.add_child(_dugme(o[0], oyuncu == o[1], Vector2(281, 52), func() -> void: oyuncu = o[1]; _ciz()))
	if ilk: _son_dugme("Ünye'ye dön"); return
	_l.add_child(_yazi("Meslek", 19, 570, Color("#1d2a44")))
	var g := GridContainer.new(); g.columns = 4; g.add_theme_constant_override("h_separation", 8); _l.add_child(g)
	for m: String in MESLEK:
		if m == "polis": continue
		g.add_child(_dugme(MESLEK[m][0], meslek == m, Vector2(136, 50), func() -> void: meslek = m; _ciz()))
	_l.add_child(_yazi(MESLEK[meslek][1] + " İstediğin zaman değiştirebilirsin.", 17, 570))
	_son_dugme("Tamam")
func _son_dugme(ne: String) -> void:
	var t := _dugme(ne, true, Vector2(0, 56), _tamam); Menu.dugme_yap(t, Color("#ffc71f"), Color("#101828"), 24); _l.add_child(t)
	_kutu.reset_size.call_deferred()
func _tamam() -> void:
	if Kayit.al("oyuncu", -1) != oyuncu: Kayit.yaz("unvan", oyuncu)
	Kayit.yaz("oyuncu", oyuncu); Kayit.yaz("meslek", meslek); Kayit.yaz("profil", true); hide(); bitti.emit()
func _yazi(t: String, b: int, en: float, c := Color("#475067")) -> Label:
	var l := Label.new(); l.text = t; l.custom_minimum_size.x = en; l.add_theme_font_size_override("font_size", b); l.add_theme_color_override("font_color", c); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; return l
func _dugme(t: String, secili: bool, b: Vector2, f: Callable) -> Button:
	var d := Button.new(); d.text = t; d.custom_minimum_size = b; Menu.dugme_yap(d, Arayuz.MAVI if secili else Color("#e6eaf3"), Color.WHITE if secili else Color("#1d2a44"), 19); d.pressed.connect(f); return d

class Resim extends Control: # oyuncunun meslek kıyafetli portresi
	var oyuncu := 2
	var meslek := "kargocu"
	func _draw() -> void:
		var m := Vector2(62, 62); var ten := Color("#e0ab83"); var sac := Color("#33241c"); var k := Color(Profil.RENK[meslek])
		draw_style_box(Menu.kutu_stil(Color("#dfe7fa"), 14), Rect2(Vector2.ZERO, size))
		if oyuncu == 1: draw_circle(m + Vector2(0, 2), 35, sac, true, -1, true); draw_rect(Rect2(m + Vector2(-35, 2), Vector2(70, 34)), sac)
		draw_style_box(_g(k), Rect2(14, 104, 96, 34)); draw_rect(Rect2(m + Vector2(-10, 22), Vector2(20, 24)), ten.darkened(0.1))
		draw_circle(m, 28, ten, true, -1, true)
		if oyuncu == 1: draw_colored_polygon(_yay(m, 30, 185, 355, Vector2(-8, -8)), sac)
		else: draw_colored_polygon(_yay(m, 30, 195, 345, Vector2(0, -12)), sac)
		for x: float in [-10.0, 10.0]: draw_circle(m + Vector2(x, 2), 3, Color("#1d2a44"), true, -1, true); draw_line(m + Vector2(x - 5, -6), m + Vector2(x + 5, -6), sac, 2.5, true)
		draw_arc(m + Vector2(0, 8), 9, 0.4, PI - 0.4, 12, Color("#8c3b2e"), 2.5, true)
		if meslek in ["polis", "kargocu"]:
			draw_colored_polygon(_yay(m + Vector2(0, -6), 32, 188, 352, Vector2(0, -6)), k.darkened(0.25)); draw_style_box(_g(Color("#101828") if meslek == "polis" else k.darkened(0.45), 4), Rect2(m.x - 30, m.y - 17, 60, 8))
			if meslek == "polis": draw_circle(m + Vector2(0, -26), 5, Color("#ffc71f"), true, -1, true)
		if meslek == "esnaf": draw_rect(Rect2(40, 112, 44, 26), Color("#fffdf7"))
		if meslek == "taksici":
			for i in 12: draw_rect(Rect2(14 + i * 8, 124 + (i % 2) * 7, 8, 7), Color("#101828"))
	func _g(c: Color, r := 16) -> StyleBoxFlat:
		var s := StyleBoxFlat.new(); s.bg_color = c; s.corner_radius_top_left = r; s.corner_radius_top_right = r; return s
	func _yay(o: Vector2, r: float, a: float, b: float, ic: Vector2) -> PackedVector2Array:
		var p := PackedVector2Array()
		for i in 21: p.append(o + Vector2.from_angle(deg_to_rad(lerpf(a, b, i / 20.0))) * r)
		p.append(o + ic); return p
