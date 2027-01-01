class_name Sirala
extends Control
# Haftalık mahalle sıralaması. Birinci olan, kendi seçtiği unvanı taşır.
const UNVAN_TAM := ["Mahallenin Kralı", "Mahallenin Kraliçesi", "Mahallenin Efsanesi"]
const UNVAN := ["Kral", "Kraliçe", "Efsane"]
var canli: Canli
var _kutu := PanelContainer.new()
var _l := VBoxContainer.new()
var _son := {}
signal kapandi
signal degisti
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; hide()
	_kutu.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 16)); add_child(_kutu); _l.add_theme_constant_override("separation", 8); _kutu.add_child(_l)
	var o := func() -> void: _kutu.position = ((size - _kutu.size) / 2).max(Vector2(8, 8))
	_kutu.resized.connect(o); resized.connect(o)
	canli.mesaj.connect(func(m: Dictionary) -> void:
		if m.t == "sira": _son = m; if visible: _ciz())
func ac() -> void:
	show(); _son = {}; _ciz()
	if canli.acik: canli.yolla({"t": "sira"})
func _yazi(t: String, b: int, c := Color("#475067")) -> Label:
	var l := Label.new(); l.text = t; l.custom_minimum_size.x = 560; l.add_theme_font_size_override("font_size", b); l.add_theme_color_override("font_color", c); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; return l
func _ciz() -> void:
	for c in _l.get_children(): _l.remove_child(c); c.queue_free()
	_l.add_child(_yazi(_son.yer if _son.get("yer", "") else "Mahalle sıralaması", 30, Arayuz.MAVI))
	if not canli.acik: _l.add_child(_yazi("Sıralama canlı bağlantı ister. Bağlanınca bu mahallenin birincisini burada görürsün.", 18))
	elif _son.is_empty(): _l.add_child(_yazi("Sıralama geliyor", 18))
	else:
		var gun := maxi(0, ceili((_son.bitis - Time.get_unix_time_from_system()) / 86400.0))
		_l.add_child(_yazi("%s. Hafta %d gün sonra biter ve herkes sıfırdan başlar." % [_son.ust, gun], 17))
		if _son.l.is_empty(): _l.add_child(_yazi("Bu hafta henüz puan alan yok. İlk kargoyu teslim eden birinci olur.", 19, Color("#1d2a44")))
		for i in _son.l.size(): _l.add_child(_satir(i + 1, _son.l[i]))
		if _son.sira > 8: _l.add_child(_satir(int(_son.sira), {"ad": "Sen", "puan": _son.puan, "ben": 1}))
	_l.add_child(_yazi("Birinci olursan unvanın: Mahallenin ...", 18, Color("#1d2a44")))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); _l.add_child(h)
	var sec: int = Kayit.al("unvan", 2)
	for i in 3:
		var b := Button.new(); b.text = ["Kralı", "Kraliçesi", "Efsanesi"][i]; b.custom_minimum_size = Vector2(181, 50); Menu.dugme_yap(b, Arayuz.MAVI if i == sec else Color("#e6eaf3"), Color.WHITE if i == sec else Color("#1d2a44"), 20); h.add_child(b)
		b.pressed.connect(func() -> void: Kayit.yaz("unvan", i); degisti.emit(); _ciz())
	var k := Button.new(); k.text = "Kapat"; k.custom_minimum_size.y = 52; Menu.dugme_yap(k, Color("#e6eaf3"), Color("#1d2a44"), 20); k.pressed.connect(func() -> void: hide(); kapandi.emit()); _l.add_child(k)
	_kutu.reset_size.call_deferred()
func _satir(no: int, e: Dictionary) -> PanelContainer:
	var p := PanelContainer.new(); var c := Color("#ffc71f") if no == 1 else (Color("#dfe7fa") if e.has("ben") else Color("#f0eee6"))
	var s := Menu.kutu_stil(c, 10); s.content_margin_top = 7; s.content_margin_bottom = 7; p.add_theme_stylebox_override("panel", s)
	var h := HBoxContainer.new(); p.add_child(h)
	var a := _yazi("%d.  %s%s" % [no, e.ad, "  (sen)" if e.has("ben") and e.ad != "Sen" else ""] + ("\n     " + e.unvan if e.has("unvan") else ""), 20, Color("#101828")); a.custom_minimum_size.x = 0; a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(a)
	var q := _yazi("%d puan" % int(e.puan), 20, Color("#101828")); q.custom_minimum_size.x = 120; q.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; h.add_child(q)
	return p
