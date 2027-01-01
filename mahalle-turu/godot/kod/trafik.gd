class_name Trafik
extends RefCounted
# Kurallar: kırmızı ışık, hız kamerası (EDS) ve yolun hız sınırı.
var d: Dunya
var limit := 50
var eds_m := -1.0 # öndeki kameraya metre
var eds_limit := 50
var _son := Vector2.INF
var _sus := 0.0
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
func _gecti(z: Dictionary, p: Vector2, f: Vector2) -> bool:
	return (_son - z.p).dot(z.yon) < 0.0 and (p - z.p).dot(z.yon) >= 0.0 and f.dot(z.yon) > 0.4 and absf((p - z.p).cross(z.yon)) < z.en / 2.0 + 1.5
func _sinir(_p: Vector2, l: int) -> int: return l
func yol_siniri(y: Dictionary) -> void: limit = Karo.limit(y.yol.tur) if y.d < INF else 50
