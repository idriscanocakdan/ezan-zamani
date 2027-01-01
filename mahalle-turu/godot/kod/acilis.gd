class_name Acilis
extends Control
# Hikâye açılışı: kendi sahnelerimiz ve müziğimiz. 7/8 ölçü 1,19 saniye; her kesme ölçü başına düşer.
const B := 1.19
const LACI := Color("#1a1440")
const KREM := Color("#ffe9b8")
# [başladığı ölçü, tür, ...]
const AKIS := [[0, "yer", "sahil", "Karadeniz kıyısında", "bir şehir"], [2, "kisi", "deniz", "Deniz", "Cebinde sıfır lirayla döndü", "yokus", "#ff7f4f"], [4, "kisi", "hacer", "Hacer Nine", "Hep haklı çıkar", "cam", "#1f9aa6"],
	[6, "kisi", "temel", "Temel Usta", "Bir sırrı yıllardır saklıyor", "yokus", "#c93a6b"], [8, "kisi", "fadime", "Fadime Kaptan", "Limanda sözü geçer", "sahil", "#14507f"], [10, "kisi", "dursun", "Dursun", "Başını belaya sokar", "cinar", "#ffd27a"],
	[12, "yer", "cinar", "Dedenin dükkânı", "ve fındık bahçesi"], [14, "kisi", "karayel", "Rıfat Karayel", "Kimseye vurmaz, imza attırır", "yokus", "#1c1f52"],
	[16, "yer", "cam", "", ""], [16.5, "yer", "yokus", "", ""], [17, "yer", "sahil", "", ""], [17.5, "yer", "cinar", "", ""], [18, "ad"]]
const SURE := 24.0
var kadin := false
var elle := false
var an := 0.0
var _ses := AudioStreamPlayer.new()
var _bas := 0
var _r := {}
var _son := false
signal bitti

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP
	for k: String in ["sahil", "yokus", "cinar", "cam"]: _r[k] = load("res://gorsel/acilis_%s.jpg" % k)
	for k: String in ["hacer", "temel", "fadime", "dursun", "karayel"]: _r["k_" + k] = load("res://gorsel/acilis_%s.png" % k)
	_r.k_deniz = load("res://gorsel/acilis_deniz_%s.png" % ("k" if kadin else "e"))
	_ses.stream = load("res://ses/acilis.ogg"); _ses.volume_db = -4.0; add_child(_ses)
	if elle: return
	_ses.play(); _bas = Time.get_ticks_msec()
func _process(_dt: float) -> void:
	if elle or _son: return
	an = (Time.get_ticks_msec() - _bas) / 1000.0; queue_redraw()
	if an >= SURE: _kapan()
func _gui_input(e: InputEvent) -> void:
	if an > 0.6 and (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed: accept_event(); _kapan()
func _kapan() -> void:
	if _son: return
	_son = true; var w := create_tween().set_parallel(); w.tween_property(self, "modulate:a", 0.0, 0.5); w.tween_property(_ses, "volume_db", -50.0, 0.6); bitti.emit.call_deferred(); w.chain().tween_callback(queue_free)

static func _yumusa(x: float) -> float: x = clampf(x, 0.0, 1.0); return 1.0 - pow(1.0 - x, 3.0)
func _resim(t: Texture2D, k: Rect2, yak: float, kay: Vector2) -> void: # kutuyu kaplayan, yavaşça kayan görüntü
	var o := t.get_size(); var s := maxf(k.size.x / o.x, k.size.y / o.y) * yak; var b := k.size / s
	draw_texture_rect_region(t, k, Rect2((o - b) * (Vector2(0.5, 0.5) + kay * 0.5), b))
func _yaz(s: String, p: Vector2, b: int, c: Color, golge := Color(0, 0, 0, 0)) -> void:
	var f := get_theme_default_font()
	if golge.a > 0.0: draw_string(f, p + Vector2(b, b) * 0.07, s, HORIZONTAL_ALIGNMENT_LEFT, -1, b, golge)
	draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, b, c)
func _sigdir(s: String, b: int, en: float) -> int: return mini(b, int(b * en / maxf(1.0, get_theme_default_font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x)))
func _serit(x: float, en: float, c: Color) -> void: # ekran boyu eğik şerit
	var e := size.y * 0.32; draw_colored_polygon(PackedVector2Array([Vector2(x + e, -90), Vector2(x + en + e, -90), Vector2(x + en - e * 0.25, size.y + 90), Vector2(x - e * 0.25, size.y + 90)]), c)
func _draw() -> void:
	var i := 0
	while i + 1 < AKIS.size() and an >= AKIS[i + 1][0] * B: i += 1
	var a: Array = AKIS[i]; var t: float = an - a[0] * B; var sure: float = ((AKIS[i + 1][0] * B) if i + 1 < AKIS.size() else SURE) - a[0] * B; var u := clampf(t / sure, 0.0, 1.0)
	var hep := Rect2(Vector2.ZERO, size).grow(140); var dik := size.y > size.x; var yon := -1.0 if i % 2 else 1.0; var g := _yumusa(t / 0.45)
	draw_rect(hep, LACI)
	if a[1] == "yer":
		_resim(_r[a[2]], hep, 1.28 - 0.1 * u, Vector2(yon * (0.7 - 1.4 * u), 0.2))
		if a[3]:
			var b := _sigdir(a[3], int(minf(size.x, size.y) * 0.11), size.x * 0.86); var y := size.y * 0.5
			for j in 2:
				var q := _yumusa((t - 0.25 - j * 0.3) / 0.5); var s: String = a[3 + j]; var w := get_theme_default_font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x + b * 0.9
				draw_rect(Rect2(-140, y + j * b * 1.45 - b * 1.03, (size.x * 0.07 + w + 120) * q, b * 1.34), LACI)
				if q > 0.5: _yaz(s, Vector2(size.x * 0.07, y + j * b * 1.45), b, Color(KREM, q * 2.0 - 1.0))
	elif a[1] == "kisi":
		var c := Color(a[6]); var acik := c.get_luminance() > 0.45; var yazi := LACI if acik else KREM
		_resim(_r[a[5]], hep, 1.35, Vector2(0.5 - u, 0.0)); draw_rect(hep, Color(LACI, 0.45))
		var px := size.x * (0.44 if not dik else 0.1)
		_serit(lerpf(size.x + 200, px + size.x * 0.06, _yumusa((t - 0.08) / 0.5)), size.x * 1.2, c); _serit(lerpf(size.x + 200, px, g), size.x * 0.035, KREM)
		var r: Texture2D = _r["k_" + a[2]]; var h := size.y * (1.02 if not dik else 0.62); var en := h * r.get_width() / r.get_height(); var x := size.x * (0.74 if not dik else 0.56) - en / 2 + lerpf(size.x * 0.6, 0.0, _yumusa((t - 0.12) / 0.55)) - u * size.x * 0.03
		var k := Rect2(x, size.y - h + size.y * 0.05, en, h); draw_texture_rect(r, Rect2(k.position + Vector2(h * 0.03, 0), k.size), false, Color(LACI, 0.55)); draw_texture_rect(r, k, false)
		var b := _sigdir(a[3], int(size.y * 0.16) if not dik else int(size.x * 0.16), size.x * (0.44 if not dik else 0.86)); var q := _yumusa((t - 0.3) / 0.45); var yer := Vector2(lerpf(-size.x * 0.5, size.x * 0.06, q) + u * 14.0, size.y * (0.52 if not dik else 0.24))
		_yaz(a[3], yer, b, KREM, LACI); var b2 := _sigdir(a[4], int(b * 0.4), size.x * (0.38 if not dik else 0.8)); var q2 := _yumusa((t - 0.6) / 0.4)
		if q2 > 0.0:
			var w := get_theme_default_font().get_string_size(a[4], HORIZONTAL_ALIGNMENT_LEFT, -1, b2).x; draw_rect(Rect2(yer.x - b2 * 0.1, yer.y + b2 * 0.75, (w + b2 * 0.9) * q2, b2 * 1.6), c if c.get_luminance() > 0.12 else Color("#b0407f"))
			if q2 > 0.7: _yaz(a[4], yer + Vector2(b2 * 0.3, b2 * 1.87), b2, yazi)
	else:
		_resim(_r.sahil, hep, 1.1 + 0.05 * u, Vector2(0, 0.2)); draw_rect(hep, Color(LACI, 0.35 + 0.25 * g))
		for j in 5: # başlığın arkasından açılan gün batımı
			var q := _yumusa((t - j * 0.07) / 0.6); draw_circle(size / 2 - Vector2(0, size.y * 0.04), minf(size.y, size.x * 1.15) * (0.46 - j * 0.075) * q, [Color("#5b2167"), Color("#c93a6b"), Color("#ff7f4f"), Color("#ffb060"), Color("#ffd27a")][j], true, -1, true)
		var b := int(minf(size.y * 0.4, size.x * 0.3) * lerpf(1.35, 1.0, g)); var w := get_theme_default_font().get_string_size("ÜNYE", HORIZONTAL_ALIGNMENT_LEFT, -1, b).x; var yr := Vector2((size.x - w) / 2, size.y * 0.5 + b * 0.3); draw_string_outline(get_theme_default_font(), yr, "ÜNYE", HORIZONTAL_ALIGNMENT_LEFT, -1, b, int(b * 0.13), LACI); _yaz("ÜNYE", yr, b, KREM, LACI)
	var par := clampf(1.0 - t / 0.16, 0.0, 1.0) # kesmede kısa, yumuşak parlama
	if par > 0.0 and i > 0: draw_rect(hep, Color(KREM, par * 0.22))
	if an > 1.5 and a[1] != "ad": _yaz("Geçmek için dokun", Vector2(size.x - get_theme_default_font().get_string_size("Geçmek için dokun", HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x - 26, size.y - 22), 18, Color(KREM, 0.8), Color(LACI, 0.8))
