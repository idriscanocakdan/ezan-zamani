class_name Gunes
# Güneşin gerçek yeri: evrensel saat + şehrin koordinatı. Saat dilimi yalnızca ekranda göstermek için gerekir.
static func _temel(unix: float) -> Array:
	var d := unix / 86400.0 - 10957.5 # J2000'den bu yana gün
	var g := deg_to_rad(fposmod(357.529 + 0.98560028 * d, 360.0))
	var l := deg_to_rad(fposmod(280.459 + 0.98564736 * d + 1.915 * sin(g) + 0.020 * sin(2.0 * g), 360.0))
	var e := deg_to_rad(23.439 - 0.00000036 * d)
	return [asin(sin(e) * sin(l)), atan2(cos(e) * sin(l), cos(l)), fposmod(18.697374558 + 24.06570982441908 * d, 24.0)]

# x: yükseklik açısı, y: kuzeyden saat yönünde azimut (radyan)
static func yer(unix: float, la: float, lo: float) -> Vector2:
	var t := _temel(unix)
	var ha: float = deg_to_rad(t[2] * 15.0 + lo) - t[1]
	var f := deg_to_rad(la)
	var yuk := asin(sin(f) * sin(t[0]) + cos(f) * cos(t[0]) * cos(ha))
	return Vector2(yuk, fposmod(atan2(-sin(ha), tan(t[0]) * cos(f) - sin(f) * cos(ha)), TAU))

# Güneşe bakan birim vektör (x doğu, y yukarı, z güney).
static func yon(unix: float, la: float, lo: float) -> Vector3:
	var p := yer(unix, la, lo)
	return Vector3(sin(p.y) * cos(p.x), sin(p.x), -cos(p.y) * cos(p.x))

# O günün doğuş ve batışı (unix). Kutuplarda hiç doğmuyorsa [0, 0].
static func dogus_batis(unix: float, la: float, lo: float) -> Array:
	var gun := floorf((unix + lo * 240.0) / 86400.0) * 86400.0 - lo * 240.0
	var o := gun + 43200.0
	for k in 2:
		var t := _temel(o)
		var ha: float = wrapf(deg_to_rad(t[2] * 15.0 + lo) - t[1], -PI, PI)
		o -= ha / TAU * 86400.0
	var t2 := _temel(o)
	var f := deg_to_rad(la)
	var c: float = (sin(deg_to_rad(-0.833)) - sin(f) * sin(t2[0])) / (cos(f) * cos(t2[0]))
	if absf(c) > 1.0: return [0.0, 0.0]
	var h := acos(c) / TAU * 86400.0
	return [o - h, o + h]
