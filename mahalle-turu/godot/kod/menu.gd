class_name Menu
extends Control
# Açılış ekranı ve "Nereye?" paneli. Aynı arama kutusu ikisinde de çalışır.
var harita := Harita.new()
var kutu := LineEdit.new()
var liste := VBoxContainer.new()
var panel := PanelContainer.new()
var baslik := Label.new()
var not_ := Label.new()
var tamam := Button.new()
var geri := Button.new()
var kaynak := Button.new()
const KAYNAK := """Harita verisi: © OpenStreetMap katkıda bulunanlar, Overture Maps Foundation. Açık Veritabanı Lisansı (ODbL 1.0).
openstreetmap.org/copyright   overturemaps.org

Ağaçların yeri ve boyu: Meta ve World Resources Institute, CC BY 4.0.
Arazi örtüsü: ESA WorldCover (Copernicus Sentinel verisi içerir), CC BY 4.0. Veriler oyuna uyarlandı.
Yükseklik: Terrain Tiles (Mapzen), SRTM, EU-DEM, ETOPO1. github.com/tilezen/joerd
Yüzey dokuları, gökyüzü fotoğrafları ve sokak eşyası modelleri: Poly Haven, CC0.
Spor araç modeli: "Car Concept", Eric Chadwick / Darmstadt Graphics Group GmbH, aslı Unity Fan. CC BY 4.0 (creativecommons.org/licenses/by/4.0). Logoları çıkarıldı, sadeleştirildi.
İnsan modelleri ve hareketleri: Microsoft Rocketbox Avatar Library, MIT lisansı.
Araç fiziği: Godot Easy Vehicle Physics, © 2024 David Shoemaker, © 2021 Dechode, © 2024 Baron Wittman, MIT lisansı.
Copyright (c) 2020 Microsoft. Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the 'Software'), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software. THE SOFTWARE IS PROVIDED 'AS IS', WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
Oyun motoru: Godot Engine, MIT lisansı. godotengine.org/license
Yazı tipi: Overpass, SIL Open Font License 1.1.

Oyunda kullanılan harita veri tabanının kopyasını isteyen herkese ODbL kapsamında veririz.

Bu oyun bağımsız bir eğlence ürünüdür. Ünye Belediyesi'nin ya da başka bir resmi kurumun uygulaması değildir. Binaların görünüşü temsilîdir, dükkân tabelaları yalnızca tür gösterir, işletme adı ve logosu kullanılmaz. Dükkânının tabelasının kaldırılmasını istersen mağaza sayfasındaki iletişim adresine yaz. Gerçek trafikte yön bulmak için kullanılmaz."""
var d: Dunya
var hedef_modu := false
var _sokaklar: Array = JSON.parse_string(FileAccess.get_file_as_string("res://veri/sokaklar.json"))
var konum := Vector2(41.1262, 37.2854)
var _sira := 0
var _sec := {}
signal basla(la: float, lo: float, ad: String)
signal hedef(la: float, lo: float, ad: String)
signal kapandi

static func kutu_stil(c: Color, r := 12, kenar := 0, kc := Color.WHITE) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_border_width_all(kenar); s.border_color = kc
	s.content_margin_left = 18; s.content_margin_right = 18; s.content_margin_top = 12; s.content_margin_bottom = 12
	return s
static func dugme_yap(b: Button, c: Color, yazi: Color, boy := 22) -> void:
	for a: String in ["normal", "hover", "pressed", "disabled", "focus"]: b.add_theme_stylebox_override(a, kutu_stil(c.darkened(0.15) if a == "pressed" else (Color(c, 0.4) if a == "disabled" else (c if a != "focus" else Color(0, 0, 0, 0))), 10))
	for a: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(a, yazi)
	b.add_theme_color_override("font_disabled_color", yazi.lerp(c, 0.35)); b.add_theme_font_size_override("font_size", boy)

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(harita)
	panel.add_theme_stylebox_override("panel", kutu_stil(Color("#fffdf7"), 16)); add_child(panel)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); panel.add_child(v)
	baslik.add_theme_font_size_override("font_size", 30); baslik.add_theme_color_override("font_color", Arayuz.MAVI); baslik.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	not_.add_theme_font_size_override("font_size", 18); not_.add_theme_color_override("font_color", Color("#475067")); not_.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kutu.placeholder_text = "İl, ilçe, mahalle veya sokak"; kutu.add_theme_font_size_override("font_size", 22); kutu.custom_minimum_size.y = 56; kutu.clear_button_enabled = true
	kutu.add_theme_stylebox_override("normal", kutu_stil(Color.WHITE, 10, 2, Color("#9aa6bf"))); kutu.add_theme_stylebox_override("focus", kutu_stil(Color.WHITE, 10, 3, Arayuz.MAVI)); kutu.add_theme_color_override("font_color", Color("#101828")); kutu.add_theme_color_override("font_placeholder_color", Color("#667085")); kutu.add_theme_color_override("caret_color", Color("#101828"))
	liste.add_theme_constant_override("separation", 6)
	dugme_yap(tamam, Arayuz.MAVI, Color.WHITE, 26); dugme_yap(geri, Color("#e6eaf3"), Color("#1d2a44"), 20); geri.text = "Geri"
	for n: Control in [baslik, not_, kutu, liste, tamam, geri]: v.add_child(n)
	dugme_yap(kaynak, Color("#fffdf7"), Color("#33415c"), 15); kaynak.text = "© OpenStreetMap, Overture. Kaynaklar"; v.add_child(kaynak); kaynak.pressed.connect(_kaynak)
	kutu.text_changed.connect(_yazildi); kutu.text_submitted.connect(func(_t: String) -> void: kutu.release_focus())
	tamam.pressed.connect(_tamam); geri.pressed.connect(func() -> void: hide(); kapandi.emit()); harita.secildi.connect(sec)
	resized.connect(_yerles); _yerles()

func _kaynak() -> void: kaynak_ac(self)
static func kaynak_ac(nerede: Control) -> void:
	var o := ColorRect.new(); o.color = Color("#fffdf7"); nerede.add_child(o); o.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var v := VBoxContainer.new(); o.add_child(v); v.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 28); v.add_theme_constant_override("separation", 12)
	var b := Label.new(); b.text = "Kaynaklar ve lisanslar"; b.add_theme_font_size_override("font_size", 28); b.add_theme_color_override("font_color", Arayuz.MAVI); v.add_child(b)
	var s := ScrollContainer.new(); s.size_flags_vertical = SIZE_EXPAND_FILL; s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(s)
	var t := Label.new(); t.text = KAYNAK; t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.size_flags_horizontal = SIZE_EXPAND_FILL; t.add_theme_font_size_override("font_size", 18); t.add_theme_color_override("font_color", Color("#1d2a44")); s.add_child(t)
	var g := Button.new(); g.text = "Kapat"; dugme_yap(g, Arayuz.MAVI, Color.WHITE, 22); v.add_child(g); g.pressed.connect(o.queue_free)
func _yerles() -> void:
	panel.position = Vector2(24, 24); panel.size = Vector2(420, 0)
func ac(hedefe: bool) -> void:
	hedef_modu = hedefe; show(); _sec = {}; kutu.text = ""; _listele([])
	baslik.text = "Nereye gitmek istersin?" if hedefe else "Hangi sokakta başlayalım?"
	not_.text = "Cadde veya sokak adı yaz. Yakınındaki yollarda arar." if hedefe else "Adını yaz ya da haritada yerine dokun."
	tamam.text = "Yol tarifi al" if hedefe else "Başla"; tamam.disabled = hedefe; geri.visible = true
	if not hedefe: harita.k = 6000; harita.m = Vector2(37.2860, Harita.my(41.1300)); tamam.disabled = true; _listele(_bas_sokak(""))
	else: harita.k = 6000; harita.m = Vector2(konum.y, Harita.my(konum.x)); harita.igne = Vector2.INF
	if not hedefe: kutu.placeholder_text = "Cadde veya sokak adı"
	if hedefe:
		var t := Tarih.liste(konum.x, konum.y)
		if t: not_.text = "Sokak adı yaz ya da bir tarihi yer seç."; _listele(t)
	harita.queue_redraw()
func sec(y: Dictionary) -> void:
	_sec = y; tamam.disabled = false; tamam.visible = true; not_.text = str(y.ad) + (", " + y.ust if y.get("ust", "") else "")
	if d.sunucu == "" and not hedef_modu and not Yerel.var_mi(y.la, y.lo): # olmayan haritayı bekletme
		tamam.disabled = true; not_.text += " henüz açık değil. Ünye'den bir yer seç."
func _tamam() -> void:
	if _sec.is_empty(): return
	hide(); (hedef if hedef_modu else basla).emit(_sec.la, _sec.lo, str(_sec.ad))
func _listele(l: Array) -> void:
	for c in liste.get_children(): liste.remove_child(c); c.queue_free()
	for y: Dictionary in l.slice(0, 7):
		var b := Button.new(); b.text = str(y.ad) + ("  " + y.ust if y.get("ust", "") else ""); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.clip_text = true; b.custom_minimum_size.y = 48
		dugme_yap(b, Color("#eef2fb"), Color("#1d2a44"), 19); liste.add_child(b)
		b.pressed.connect(func() -> void: sec(y); harita.git(y); _listele([]); kutu.release_focus())
	tamam.visible = not tamam.disabled; panel.reset_size.call_deferred()
func _bas_sokak(t: String) -> Array:
	var s := Harita.sade(t.strip_edges())
	var on := [{"ad": Giris.BAS[2], "ust": "· önerilen", "la": Giris.BAS[0], "lo": Giris.BAS[1]}, {"ad": "Kadılar Yokuşu", "ust": "", "la": 41.1300, "lo": 37.2853}] if s == "" else []
	return on + _sokaklar.filter(func(y: Array) -> bool: return s == "" or s in Harita.sade(y[0])).slice(0, 5 - on.size()).map(func(y: Array) -> Dictionary: return {"ad": y[0], "ust": "", "la": y[1], "lo": y[2]})
func _yazildi(t: String) -> void:
	_sira += 1
	var n := _sira
	await get_tree().create_timer(0.35).timeout
	if n != _sira: return
	if not hedef_modu: _listele(_bas_sokak(t)); return
	if t.strip_edges().length() < 2: _listele([]); return
	var l := [] if hedef_modu else harita.ara(t)
	var la := konum
	var s := t
	if l.is_empty() and not hedef_modu: # "ünye niksar caddesi": yer adı + sokak adı
		var w := Array(t.split(" ", false))
		for p: String in w:
			var q := harita.ara(p)
			if q and q[0].duzey <= 2 and Harita.sade(q[0].ad) == Harita.sade(p): la = Vector2(q[0].la, q[0].lo); l = [q[0]]; w.erase(p); s = " ".join(w); break
	_listele(l)
	if s.length() > 1 and (hedef_modu or l.size() == 1 and s != t):
		if d.sunucu == "" and hedef_modu and d.c:
			var k := d.c.xz(konum.x, konum.y)
			var z := Yerel.sokak(d, s, k).map(func(y: Dictionary) -> Dictionary: return {"ad": y.name, "ust": "%.1f km" % (y.m / 1000.0), "la": y.lat, "lo": y.lon})
			_listele(z)
			if z.is_empty(): not_.text = "Yakınında \"%s\" yok. Haritaya dokunabilirsin." % s
			return
		var r := await d._indir(d.sunucu + "/api/sokak?q=%s&lat=%.4f&lon=%.4f" % [s.uri_encode(), la.x, la.y])
		if n != _sira: return
		var j: Variant = JSON.parse_string(r[0].get_string_from_utf8()) if r else []
		var o := []
		for y: Dictionary in j: o.append({"ad": y.name, "ust": "%.1f km" % (Vector2((y.lon - la.y) * 84.0, (y.lat - la.x) * 110.6).length()) if hedef_modu else "sokak", "la": y.lat, "lo": y.lon})
		if o: _listele(o + l)
		elif r: not_.text = "\"%s\" harita kaydında yok. Haritada yerine dokunabilirsin." % s
		else: not_.text = "Sokak araması şu an yanıt vermedi. Haritaya dokunabilirsin."
