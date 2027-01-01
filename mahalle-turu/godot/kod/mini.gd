class_name Mini
extends Control
# Görev içi kısa oyunlar. ritim: daralan halka çizgiye gelince dokun. tut: basılı tutup bırakarak ibreyi bantta tut.
var tip := ""
var yazi := ""
var hedef := 8.0
var zor := 1.0
var ilerle := 0.0
var kacan := 0
var oto := false # yalnız denemede
var _t := 0.0
var _vurdu := false
var _v := 0.3
var _hiz := 0.0
var _bas := false
var _parla := 0.0
var _iyi := true
var _s: AudioStreamPlayer
var _f: Font
signal bitti(oldu: bool)
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; _f = load("res://gorsel/Overpass.ttf"); hide()
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = 22050; var b := PackedByteArray(); b.resize(13230) # bakır sesi
	for i in 6615:
		var x := i / 22050.0; b.encode_s16(i * 2, int(9000.0 * exp(-x * 14.0) * (sin(TAU * 820.0 * x) * 0.5 + sin(TAU * 1963.0 * x) * 0.3 + sin(TAU * 3120.0 * x) * 0.2)))
	w.data = b; _s = AudioStreamPlayer.new(); _s.stream = w; add_child(_s)
func ac(a: Dictionary) -> void:
	tip = a.t; yazi = a.yazi; hedef = a.hedef; zor = a.get("zor", 1.0); ilerle = 0.0; kacan = 0; _t = -0.8; _vurdu = false; _v = 0.35; _hiz = 0.0; _bas = false; show()
func _tur() -> float: return 1.25 / zor # bir vuruşun süresi
func bant() -> float: return 0.5 + 0.24 * sin(_t * 0.9 * zor) + 0.10 * sin(_t * 2.1 * zor)
func vur() -> void:
	if tip != "ritim" or _vurdu or _t < 0.0: return
	_vurdu = true; _iyi = absf(_t / _tur() - 0.78) < 0.13; _parla = 0.35
	if _iyi: ilerle += 1.0; _s.pitch_scale = randf_range(0.97, 1.04); _s.play(); Input.vibrate_handheld(25)
	else: kacan += 1
func _process(dt: float) -> void:
	if not visible: return
	dt = minf(dt, 0.05); _t += dt; _parla -= dt; queue_redraw()
	if tip == "ritim":
		if oto and absf(_t / _tur() - 0.78) < 0.05: vur()
		if _t >= _tur():
			if not _vurdu: kacan += 1; _iyi = false; _parla = 0.2
			_t = 0.0; _vurdu = false
			if ilerle >= hedef: _kapat(true); return
			if kacan > 9: _kapat(false)
		return
	if oto: _bas = _v + _hiz * 0.25 < bant()
	_hiz += ((1.9 if _bas else -1.6) - _hiz * 1.6) * dt; _v = clampf(_v + _hiz * dt, 0.0, 1.0)
	if _v <= 0.0 or _v >= 1.0: _hiz = 0.0
	_iyi = absf(_v - bant()) < 0.15; ilerle = maxf(0.0, ilerle + (dt if _iyi else -dt * 0.35))
	if ilerle >= hedef: _kapat(true)
func _kapat(o: bool) -> void: hide(); bitti.emit(o)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		_bas = e.pressed
		if _bas: vur()
	accept_event()
func _unhandled_key_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_E] and not e.is_echo():
		_bas = e.is_pressed()
		if _bas: vur()
func _yaz(t: String, y: float, b: int, c: Color) -> void:
	var w := _f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x; var o := Vector2((size.x - w) / 2, y)
	draw_string_outline(_f, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, b, 10, Color("#0b1730")); draw_string(_f, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, b, c)
func _draw() -> void:
	var m := Vector2(size.x / 2, size.y * 0.56); var R := minf(size.x, size.y) * 0.13; var r := Color("#5be08a") if _iyi else Color("#ff6b5a")
	_yaz(yazi, 74, 28, Color("#ffc71f"))
	if tip == "ritim":
		_yaz("Halka beyaz çizgiye gelince dokun", 112, 20, Color.WHITE)
		draw_circle(m, R * 1.9, Color(0.04, 0.09, 0.2, 0.62), true, -1, true); draw_circle(m, R, Color.WHITE, false, 7, true)
		if _parla > 0.0: draw_circle(m, R * 0.86, Color(r, _parla * 2.4), true, -1, true)
		if _t > 0.0 and not _vurdu: draw_circle(m, R * (1.9 - 0.9 * (_t / _tur()) / 0.78), Color("#ffc71f"), false, 9, true)
		_yaz("%d / %d" % [ilerle, hedef], m.y + 14, 38, Color.WHITE); return
	_yaz("Basılı tutunca yükselir, bırakınca iner. Yeşilde tut.", 112, 20, Color.WHITE)
	var k := Rect2(m.x - 34, size.y * 0.27, 68, size.y * 0.52); var y := func(v: float) -> float: return k.end.y - v * k.size.y
	draw_rect(k.grow(8), Color(0.04, 0.09, 0.2, 0.75)); draw_rect(Rect2(k.position.x, y.call(minf(1.0, bant() + 0.15)), 68, k.size.y * 0.30), Color("#2f8f5b"))
	draw_rect(Rect2(k.position.x - 20, y.call(_v) - 5, 108, 10), r if _iyi else Color.WHITE)
	var c := Rect2(size.x / 2 - 170, size.y * 0.86, 340, 20); draw_rect(c, Color(0.04, 0.09, 0.2, 0.75)); draw_rect(Rect2(c.position, Vector2(340.0 * clampf(ilerle / hedef, 0, 1), 20)), Color("#ffc71f"))
