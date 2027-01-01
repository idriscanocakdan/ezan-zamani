class_name Cografya
# Enlem/boylam <-> metre. Tarayıcı sürümü ve sunucuyla birebir aynı hesap: herkes aynı karoyu görür.
const KARO := 600.0
const KZ := 110574.0
var enlem: float
var boylam: float
var kx: float

func _init(la: float, lo: float) -> void:
	enlem = roundf(la * 10.0) / 10.0
	boylam = roundf(lo * 10.0) / 10.0
	kx = 111320.0 * cos(deg_to_rad(enlem))

func xz(la: float, lo: float) -> Vector2:
	return Vector2((lo - boylam) * kx, -(la - enlem) * KZ)

func ll(p: Vector2) -> Vector2:
	return Vector2(enlem - p.y / KZ, boylam + p.x / kx)

func kutu(i: int, j: int) -> String:
	var h := KARO / 2.0
	var a := [enlem - (j * KARO + h) / KZ, boylam + (i * KARO - h) / kx, enlem - (j * KARO - h) / KZ, boylam + (i * KARO + h) / kx]
	return "%.6f,%.6f,%.6f,%.6f" % a
