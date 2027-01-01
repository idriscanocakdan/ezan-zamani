class_name Trafik
extends RefCounted
# Kurallar: kırmızı ışık, hız kamerası (EDS) ve yolun hız sınırı.
var d: Dunya
var limit := 50
var eds_m := -1.0 # öndeki kameraya metre
var eds_limit := 50
var _son := Vector2.INF
var _sus := 0.0
var _park := 0.0
var _kesti := false # bu park için ceza yazıldı ya da ödül verildi
signal uyari(s: String)
signal duzgun(yer: Vector2)
signal ihlal(ne: String, ceza: int, agir: bool)

func _init(pd: Dunya) -> void: d = pd
static func kirmizi(z: Dictionary, unix: float) -> bool: return fposmod(unix + z.ofs * 40.0 + (20.0 if z.grup else 0.0), 40.0) >= 20.0
static func eds_ceza(kmh: float, sinir: int) -> int: # yüzde 10 pay
	var o := kmh / sinir
	return 0 if o <= 1.1 else (25 if o <= 1.3 else (50 if o <= 1.5 else 100))

func sifirla() -> void: _son = Vector2.INF
func guncelle(dt: float, ar: Araba, unix: float) -> void:
	_sus -= dt
	var p := ar.p
	var f := Vector2(sin(ar.a), cos(ar.a)) * (1.0 if ar.hiz >= 0.0 else -1.0)
	var kmh := absf(ar.hiz) * 3.6
	eds_m = -1.0
	if _son == Vector2.INF or _son.distance_to(p) > 30.0: _son = p; return
	for k: Variant in d.karolar.values():
		if k == null or (k.merkez() as Vector2).distance_to(p) > 800.0: continue
		for z: Dictionary in k.isik:
			if _gecti(z, p, f) and kirmizi(z, unix) and kmh > 5.0 and _sus <= 0.0: _sus = 4.0; ihlal.emit("Kırmızı ışık", 60, true)
		for z: Dictionary in k.eds:
			var u := (z.p - p) as Vector2
			var on := u.dot(z.yon)
			if f.dot(z.yon) > 0.5 and on > 0.0 and on < 260.0 and absf(u.cross(z.yon)) < 12.0 + on * 0.25 and (eds_m < 0.0 or on < eds_m): eds_m = on; eds_limit = _sinir(z.p, z.limit)
			if _gecti(z, p, f):
				var c := eds_ceza(kmh, _sinir(z.p, z.limit))
				if c and _sus <= 0.0: _sus = 4.0; ihlal.emit("EDS: %d km/sa, sınır %d" % [roundi(kmh), _sinir(z.p, z.limit)], c, c >= 100)
	_son = p
# El freni çekilip bırakılan araba: otoparkta ödül, işlek caddede önce uyarı, 15 saniye sonra ceza.
func park(dt: float, ar: Araba, el: bool) -> void:
	if not el or absf(ar.hiz) > 0.3: _park = 0.0; _kesti = false; return
	var once := _park; _park += dt
	if _kesti or floori(once) == floori(_park): return
	var o := d.otopark(ar.p)
	if o[1]:
		if _park >= 2.0: _kesti = true; duzgun.emit(o[0])
		return
	var y := d.yol(ar.p, 12.0)
	if y.d == INF or y.d > y.yol.en / 2.0 + 0.5 or not y.yol.tur in ["trunk", "primary", "secondary", "tertiary"]: return
	if once < 2.0 and _park >= 2.0: uyari.emit("Burada park yasak." + (" Otopark %s ileride." % Arayuz._uz(o[0].distance_to(ar.p)) if o[0].distance_to(ar.p) < 1500.0 else " 15 saniye içinde çek."))
	elif _park >= 15.0: _kesti = true; ihlal.emit("Yasak yere park", 20, false)
func _gecti(z: Dictionary, p: Vector2, f: Vector2) -> bool:
	return (_son - z.p).dot(z.yon) < 0.0 and (p - z.p).dot(z.yon) >= 0.0 and f.dot(z.yon) > 0.4 and absf((p - z.p).cross(z.yon)) < z.en / 2.0 + 1.5
func _sinir(_p: Vector2, l: int) -> int: return l
func yol_siniri(y: Dictionary) -> void: limit = Karo.limit(y.yol.tur) if y.d < INF else 50
