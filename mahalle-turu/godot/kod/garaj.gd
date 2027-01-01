class_name Garaj
extends Control
# Araba seç, boya. Arkada kendi araban döner.
const RENK := [["Beyaz", "#f4f4f1"], ["Gümüş", "#a9b0b5"], ["Siyah", "#17191c"], ["Kırmızı", "#b3161d"], ["Lacivert", "#17306b"], ["Deniz mavisi", "#1d7fb5"], ["Fıstık yeşili", "#7fa83a"], ["Zeytin", "#55603a"], ["Taksi sarısı", "#f5b800"], ["Turuncu", "#d9601a"], ["Bordo", "#5c1220"], ["Mor", "#5b3b8c"]]
const FIYAT := 150
var ar: Araba
var gorev: Gorev
var magaza: Magaza
var _kutu := PanelContainer.new()
var _l := VBoxContainer.new()
var _bak_arac := 0
var _bak_renk := 0
signal kapandi
signal degisti

static func renkler() -> Array: return Kayit.al("renkler", [0])
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; hide()
	_kutu.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 16)); add_child(_kutu)
	_l.add_theme_constant_override("separation", 10); _kutu.add_child(_l)
	_kutu.resized.connect(_yerles); resized.connect(_yerles); magaza.degisti.connect(func() -> void:
		if visible: _ciz())
func _yerles() -> void:
	if size.y > size.x: _kutu.position = Vector2((size.x - _kutu.size.x) / 2, size.y - _kutu.size.y - 24); return
	_kutu.position = Vector2(size.x - _kutu.size.x - 20, maxf(8, (size.y - _kutu.size.y) / 2))
func ac() -> void: _bak_arac = Kayit.al("arac", 0); _bak_renk = Kayit.al("renk", 0); show(); _ciz()
func kur() -> void: # kayıtlı arabayı giydir
	var i: int = Kayit.al("arac", 0)
	if i and not magaza.var_mi("arac_%d" % i): i = 0
	ar.giydir(i, Color(RENK[Kayit.al("renk", 0)][1]))

func _yazi(t: String, b: int, c := Color("#475067")) -> Label:
	var l := Label.new(); l.text = t; l.custom_minimum_size.x = 440; l.add_theme_font_size_override("font_size", b); l.add_theme_color_override("font_color", c); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; return l
func _dugme(t: String, c: Color, y: Color, f: Callable, boy := 20) -> Button:
	var b := Button.new(); b.text = t; b.custom_minimum_size.y = 52; Menu.dugme_yap(b, c, y, boy); b.pressed.connect(f); return b

func _ciz() -> void:
	for c in _l.get_children(): _l.remove_child(c); c.queue_free()
	ar.giydir(_bak_arac, Color(RENK[_bak_renk][1]))
	_l.add_child(_yazi("Garaj", 28, Arayuz.MAVI))
	var h := GridContainer.new(); h.columns = 3; h.add_theme_constant_override("h_separation", 8); h.add_theme_constant_override("v_separation", 8); _l.add_child(h)
	for i in ArabaModel.ARAC.size():
		var s := i == _bak_arac
		var b := _dugme(ArabaModel.ARAC[i].ad, Arayuz.MAVI if s else Color("#e6eaf3"), Color.WHITE if s else Color("#1d2a44"), func() -> void: _bak_arac = i; _ciz(), 18)
		b.custom_minimum_size.x = 141; h.add_child(b)
	_l.add_child(_yazi("Renk: %s" % RENK[_bak_renk][0], 20, Color("#1d2a44")))
	var r := GridContainer.new(); r.columns = 6; r.add_theme_constant_override("h_separation", 8); r.add_theme_constant_override("v_separation", 8); _l.add_child(r)
	for i in RENK.size():
		var b := Button.new(); b.custom_minimum_size = Vector2(66, 52); b.tooltip_text = RENK[i][0]
		for a: String in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(a, Menu.kutu_stil(Color(RENK[i][1]), 10, 4 if i == _bak_renk else 1, Arayuz.MAVI if i == _bak_renk else Color("#9aa6bf")))
		b.pressed.connect(func() -> void: _bak_renk = i; _ciz()); r.add_child(b)
	var aid := "arac_%d" % _bak_arac
	var arac_var := _bak_arac == 0 or magaza.var_mi(aid)
	var renk_var := float(_bak_renk) in renkler().map(func(x: Variant) -> float: return float(x))
	if not arac_var: _l.add_child(_dugme("%s al · %s" % [ArabaModel.ARAC[_bak_arac].ad, magaza.yazi(aid)], Color("#0b6b4f"), Color.WHITE, func() -> void: magaza.al(aid)))
	if not renk_var:
		var b := _dugme("%s boya · %d kredi" % [RENK[_bak_renk][0], FIYAT], Color("#ffc71f"), Color("#101828"), _boya); b.disabled = gorev.kredi < FIYAT; _l.add_child(b)
		if gorev.kredi < FIYAT: _l.add_child(_yazi("%d kredin var. Kargo taşıyarak kazanabilirsin." % gorev.kredi, 17))
	if arac_var and renk_var: _l.add_child(_dugme("Bununla sür", Arayuz.MAVI, Color.WHITE, _tamam, 24))
	_l.add_child(_dugme("Vazgeç", Color("#e6eaf3"), Color("#1d2a44"), func() -> void: kur(); hide(); kapandi.emit(), 18))
	_kutu.reset_size.call_deferred()

func _boya() -> void:
	if gorev.kredi < FIYAT: return
	gorev._kazan(-FIYAT); var l := renkler(); l.append(_bak_renk); Kayit.yaz("renkler", l); _ciz()
func _tamam() -> void:
	Kayit.yaz("arac", _bak_arac); Kayit.yaz("renk", _bak_renk); hide(); degisti.emit(); kapandi.emit()
