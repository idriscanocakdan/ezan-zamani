class_name Rota
extends MeshInstance3D
# Hedefe giden yol: yola çizilen mavi şerit, sıradaki dönüş ve kalan mesafe.
var d: Dunya
var yol := PackedVector2Array()
var boy := PackedFloat32Array()
var donus := []
var hedef := Vector2.INF # enlem, boylam
var ad := ""
var kalan := 0.0
var siradaki := {} # {m, yon, ad}
var hesap := false
var yaya := false # yürürken U dönüşü uyarısı yok
var patika := false # yaya yolu: duvarların çevresinden
var sessiz := false # hikâye hedefi: varışı hikâye söyler
var _i := 0
var _disari := 0.0
var _son := Vector2.INF
signal vardi
signal hata(s: String)

func _init(pd: Dunya) -> void: d = pd; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _ready() -> void:
	var s := ShaderMaterial.new(); s.shader = Shader.new()
	s.shader.code = "shader_type spatial; render_mode unshaded, skip_vertex_transform, shadows_disabled, cull_disabled; void vertex(){ VERTEX=(MODELVIEW_MATRIX*vec4(VERTEX,1.0)).xyz*0.9925; } void fragment(){ float o=fract(UV.y/7.0 - TIME*0.5 + abs(UV.x-0.5)*0.5); ALBEDO=mix(vec3(0.02,0.19,0.85),vec3(0.55,0.75,1.0),step(0.82,o)); ALPHA=0.78*smoothstep(0.0,0.08,UV.x)*smoothstep(1.0,0.92,UV.x); }"
	material_override = s
func iptal() -> void: sessiz = false; yol.clear(); donus = []; hedef = Vector2.INF; siradaki = {}; mesh = null; hesap = false

func kur(p: Vector2, h: Vector2, pad: String, ses := true) -> void:
	sessiz = not ses; hedef = h; ad = pad; hesap = true; _disari = 0.0
	var b := d.c.ll(p)
	patika = false; var yh := d.c.xz(h.x, h.y)
	if yaya and p.distance_to(yh) < 230.0 and d.karo(yh) != null:
		var w := await Patika.bul(d, p, yh, get_tree())
		if hedef != h or not yaya: return
		if w.yol.size() > 1:
			patika = true; hesap = false; donus = []; _i = 0; _son = Vector2.INF; yol = w.yol; boy.clear(); var bt := 0.0
			for i in yol.size(): bt += yol[i].distance_to(yol[i - 1]) if i else 0.0; boy.append(bt)
			return
	var r := [] if d.sunucu == "" else await d._indir(d.sunucu + "/api/rota?noktalar=%.6f,%.6f,%.6f,%.6f" % [b.x, b.y, h.x, h.y])
	if hedef != h: return
	hesap = false
	var j: Variant = JSON.parse_string(r[0].get_string_from_utf8()) if r else (Yerel.rota(d, p, d.c.xz(h.x, h.y)) if d.sunucu == "" else null)
	if not j is Dictionary or not j.has("yol"):
		iptal()
		if not sessiz: hata.emit("Hedef 30 km'den uzak. Haritadan yeni yer seç." if j is Dictionary and j.get("hata") == "uzak" else "Oraya arabayla yol bulunamadı"); return
	yol.clear(); boy.clear(); donus = j.donus; _i = 0; _son = Vector2.INF
	var t := 0.0
	for q: Array in j.yol:
		var n := d.c.xz(q[0], q[1])
		if yol.size(): t += yol[-1].distance_to(n)
		yol.append(n); boy.append(t)

func guncelle(dt: float, p: Vector2, a := 0.0) -> void:
	if yol.size() < 2: return
	var en := INF
	var ei := _i
	for k in range(maxi(0, _i - 3), mini(yol.size() - 1, _i + 40)):
		var u := p.distance_to(Geometry2D.get_closest_point_to_segment(p, yol[k], yol[k + 1]))
		if u < en - 0.01: en = u; ei = k
	_i = ei
	var gid := boy[_i] + yol[_i].distance_to(Geometry2D.get_closest_point_to_segment(p, yol[_i], yol[_i + 1]))
	kalan = boy[-1] - gid
	if kalan < (3.0 if patika else 12.0 if yaya or sessiz else 22.0) and en < 25.0:
		var sz := sessiz; iptal()
		if not sz: vardi.emit()
		return
	siradaki = {"m": kalan, "yon": "var", "ad": ad}
	for q: Dictionary in donus:
		if q.m > gid + 4.0: siradaki = {"m": q.m - gid, "yon": q.yon, "ad": q.ad}; break
	var yn := (yol[_i + 1] - yol[_i]).normalized()
	if not yaya and yn.dot(Vector2(sin(a), cos(a))) < -0.6 and siradaki.m > 15.0: siradaki = {"m": 0.0, "yon": "u", "ad": "Geri dön"}
	_disari = _disari + dt if en > (9.0 if patika else 38.0) else 0.0
	if yaya and not patika and not hesap and kalan < 210.0 and p.distance_to(d.c.xz(hedef.x, hedef.y)) < 210.0: kur(p, hedef, ad, not sessiz); return
	if _disari > 3.0 and not hesap: kur(p, hedef, ad, not sessiz); return
	if _son.distance_to(p) > 25.0: _son = p; _ciz(p)

func _ciz(p: Vector2) -> void:
	var Y := Yigin.new()
	var s := 0.0
	var eski := []
	for k in range(_i, yol.size() - 1):
		if yol[k].distance_to(p) > 260.0 and k > _i: break
		var l := yol[k].distance_to(yol[k + 1])
		if l < 0.1: continue
		var e := (yol[k + 1] - yol[k]) / l
		var n := Vector2(-e.y, e.x) * 0.75
		var c := maxi(1, ceili(l / 5.0))
		for a in range(0 if eski.is_empty() else 1, c + 1):
			var q := yol[k] + e * (l * a / c)
			if d.karo(q) == null: eski = []; continue
			var z := [q - n, q + n, s + l * a / c]
			if eski:
				Y.dort(_v(eski[0]), _v(eski[1]), _v(z[1]), _v(z[0]), Vector3.UP, Color.WHITE, Vector2(0, eski[2]), Vector2(1, eski[2]), Vector2(1, z[2]), Vector2(0, z[2]))
			eski = z
		s += l
	var me := ArrayMesh.new(); Y.ekle(me, null); mesh = me
func _v(q: Vector2) -> Vector3: return Vector3(q.x, d.y(q) + 0.05, q.y)
