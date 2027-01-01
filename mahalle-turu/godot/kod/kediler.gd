class_name Kediler
extends Node3D
# Kaldırım kenarında oturan sokak kedileri. Yakındayken tüyleri görünür, başını oyuncuya çevirir.
const SAYI := 4
const DON := [["#73290d", "#db752b", 1.0], ["#2b2a29", "#8d867b", 1.0], ["#141312", "#1d1b1a", 0.0], ["#c9a878", "#ecdfc8", 0.35]] # sarman, tekir, kara, krem
var d: Dunya
var l := []
var _t := 0.0
var _R := RandomNumberGenerator.new()
static var _m := []
func _init(pd: Dunya) -> void: d = pd
func temizle() -> void:
	for o: Node3D in l: o.queue_free()
	l.clear()
static func yap(no: int) -> Node3D:
	if _m.is_empty():
		for q: Array in DON:
			var s := ShaderMaterial.new(); s.shader = load("res://golgelendirici/kurk.gdshader"); s.set_shader_parameter("koyu", Color(q[0])); s.set_shader_parameter("acik", Color(q[1])); s.set_shader_parameter("cizgi", q[2]); _m.append(s)
	var n := Node3D.new()
	for q: Array in [["kedi", 0.0, 13.0], ["kedi_uzak", 13.0, 75.0]]:
		var i := MeshInstance3D.new(); i.mesh = load("res://model/%s.res" % q[0]); i.material_override = _m[no % _m.size()]
		i.visibility_range_begin = q[1]; i.visibility_range_end = q[2]; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(i)
	var g := MeshInstance3D.new(); g.mesh = Malzeme.m.ayak; g.scale = Vector3(0.42, 1.0, 0.5); g.visibility_range_end = 40.0; n.add_child(g)
	return n
func guncelle(dt: float, p: Vector2) -> void:
	_t -= dt
	for o: Node3D in l:
		var v := p - Vector2(o.position.x, o.position.z)
		if v.length() < 5.0: o.rotation.y = lerp_angle(o.rotation.y, atan2(v.x, v.y), minf(1.0, dt * 1.5))
	if _t > 0.0: return
	_t = 0.5
	for o: Node3D in l.duplicate():
		if Vector2(o.position.x, o.position.z).distance_to(p) > 80.0: l.erase(o); o.queue_free()
	if l.size() < SAYI: dogur(p)
func dogur(p: Vector2, en_az := 12.0) -> bool:
	var s := d.yakin("yollar_i", p, 60.0); if s.is_empty(): return false
	var e: Dictionary = s[_R.randi() % s.size()]; var u: Vector2 = (e.b - e.a).normalized(); var yan := 1.0 if _R.randf() < 0.5 else -1.0
	var z: Vector2 = e.a.lerp(e.b, _R.randf()) + Vector2(-u.y, u.x) * yan * (e.yol.en / 2.0 + 1.7)
	if z.distance_to(p) < en_az or z.distance_to(p) > 60.0 or not Yaya.gecer(d, z): return false
	for o: Node3D in l: if Vector2(o.position.x, o.position.z).distance_to(z) < 12.0: return false
	var n := yap(_R.randi()); n.position = Vector3(z.x, Yaya.zemin(d, z), z.y); n.rotation.y = atan2(u.y * yan, -u.x * yan) + _R.randf_range(-0.9, 0.9); n.scale = Vector3.ONE * _R.randf_range(1.0, 1.15); add_child(n); l.append(n)
	return true
