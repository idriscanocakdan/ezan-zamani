class_name Tarih
extends Control
# Gezi rehberi: tarihi yere yaklaşınca kısa bilgi kartı açılır. Bilgiler Doğu Karadeniz Kültür Envanteri ve Ünye Belediyesi'nden.
const YER := [
	["Kadılar Yokuşu", 41.1302, 37.2849, "Adını Osmanlı döneminde burada yetişen kadılardan alır. Taş döşeli yolu ve eski konaklarıyla bilinir."],
	["Süleyman Paşa Sarayı Surları", 41.1321, 37.2862, "1800'lerin başında yapılan saraydan deniz tarafındaki bu moloz taş duvar kaldı. Yüksekliği 7-8 metreyi bulur."],
	["Cumhuriyet Meydanı", 41.13123, 37.2863, "Ünye'nin kalbi. Saray Camii, çınar ve iskele hemen yanı başında."],
	["Tarihi Çınar", 41.1314225, 37.2859453, "Yaklaşık 30 metre boyunda, gövdesinin çevresi 9 metre. Anlatıya göre Fatih, 1461'de Trabzon seferinden dönerken dikmiş."],
	["Ünye İskelesi", 41.13138, 37.28735, "Denize doğru uzanan, fenerli uzun iskele. Gün batımı izlemek için en güzel yerlerden."],
	["Yalı Kilisesi", 41.13525, 37.2878, "19. yüzyılın ikinci yarısında yapıldı. 2015'te onarıldı, bugün kültür ve sanat merkezi."],
	["Yaşayan Kültürel Miras Müzesi", 41.13068, 37.28339, "19. yüzyıldan kalma bir Osmanlı evi. 2013'te onarıldı ve müze oldu."],
	["Saray Camii", 41.1314, 37.2856, "Kitabesine göre 1719-1720'de kesme taştan yapıldı. Bugün de ibadete açık."],
	["Çifte Hamam", 41.1294, 37.2858, "Moloz ve kesme taştan yapıldı, sıcaklık bölümlerini iki kubbe örter. Bugün kullanılmıyor."],
	["Eski Hamam", 41.1303, 37.2859, "16. yüzyıldan kaldığı düşünülüyor. Bugün de hamam olarak çalışıyor."],
	["Bakırcılar Sokağı", 41.1299, 37.2860, "Bir zamanlar çekiç sesleriyle dolan eski bakırcılar çarşısı."]]
var _kart := PanelContainer.new()
var _ad := Label.new()
var _yazi := Label.new()
var _t := 0.0
var _son := -1
var yaya := false
static func liste(la: float, lo: float) -> Array:
	var o := YER.map(func(y: Array) -> Dictionary: return {"ad": y[0], "ust": "%.1f km" % Vector2((y[2] - lo) * 84.0, (y[1] - la) * 110.6).length(), "la": y[1], "lo": y[2]})
	return o if o.any(func(y: Dictionary) -> bool: return y.ust.to_float() < 6.0) else []
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; _kart.mouse_filter = MOUSE_FILTER_IGNORE
	_kart.add_theme_stylebox_override("panel", Menu.kutu_stil(Color("#fffdf7"), 14)); add_child(_kart)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 4); _kart.add_child(v)
	_ad.add_theme_font_size_override("font_size", 24); _ad.add_theme_color_override("font_color", Arayuz.MAVI); v.add_child(_ad)
	_yazi.add_theme_font_size_override("font_size", 18); _yazi.add_theme_color_override("font_color", Color("#1d2a44")); _yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(_yazi)
	_kart.hide()
func guncelle(dt: float, la: float, lo: float, acik: bool) -> void:
	_t -= dt
	var en := 38.0; var s := -1
	for a in YER.size():
		var u := Vector2((YER[a][2] - lo) * 83900.0, (YER[a][1] - la) * 110574.0).length()
		if u < en: en = u; s = a
	if s >= 0 and s != _son and _t < 0.0 and acik:
		_son = s; _t = 9.0
		var g: Array = Kayit.al("gezilen", [])
		if not g.has(YER[s][0]): g.append(YER[s][0]); Kayit.yaz("gezilen", g)
		_ad.text = "%s   %d/%d" % [YER[s][0], g.size(), YER.size()]; _yazi.text = YER[s][3]
	_kart.visible = _t > 0.0 and acik
	var yat := size.x > size.y; var en2 := 300.0 if yat else minf(430.0, size.x - 40.0); _kart.size = Vector2(en2, 0)
	_kart.position = Vector2(size.x - en2 - 24.0, 158.0 if yaya else 236.0) if yat else Vector2((size.x - en2) / 2.0, size.y - 420.0 if yaya else 168.0)
