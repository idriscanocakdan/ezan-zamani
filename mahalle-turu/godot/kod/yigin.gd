class_name Yigin
# Üçgen biriktirici. Godot'da ön yüz saat yönündedir; yön verilen normale göre düzeltilir.
var v := PackedVector3Array()
var n := PackedVector3Array()
var u := PackedVector2Array()
var u2 := PackedVector2Array()
var c := PackedColorArray()
var iki := false

func ucgen(a: Vector3, b: Vector3, d: Vector3, nr: Vector3, col := Color.WHITE, ua := Vector2.ZERO, ub := Vector2.ZERO, ud := Vector2.ZERO, w := Vector2.ZERO) -> void:
	if (b - a).cross(d - a).dot(nr) > 0.0:
		var t := b; b = d; d = t
		var tu := ub; ub = ud; ud = tu
	v.append(a); v.append(b); v.append(d)
	n.append(nr); n.append(nr); n.append(nr)
	c.append(col); c.append(col); c.append(col)
	u.append(ua); u.append(ub); u.append(ud)
	if iki: u2.append(w); u2.append(w); u2.append(w)

func dort(a: Vector3, b: Vector3, d: Vector3, e: Vector3, nr: Vector3, col := Color.WHITE, ua := Vector2.ZERO, ub := Vector2.ZERO, ud := Vector2.ZERO, ue := Vector2.ZERO, w := Vector2.ZERO) -> void:
	ucgen(a, b, d, nr, col, ua, ub, ud, w)
	ucgen(a, d, e, nr, col, ua, ud, ue, w)

# Eksenleri x (sağ) ve z (ileri) olan kutu; alt yüz çizilmez.
func kutu(m: Vector3, x: Vector3, z: Vector3, e: Vector3, col: Color, alt := false) -> void:
	var a := x * e.x * 0.5
	var b := Vector3.UP * e.y * 0.5
	var d := z * e.z * 0.5
	dort(m - a + b - d, m + a + b - d, m + a + b + d, m - a + b + d, Vector3.UP, col)
	if alt: dort(m - a - b - d, m + a - b - d, m + a - b + d, m - a - b + d, Vector3.DOWN, col)
	for s: float in [-1.0, 1.0]:
		dort(m + a * s - b - d, m + a * s + b - d, m + a * s + b + d, m + a * s - b + d, x * s, col)
		dort(m + d * s - b - a, m + d * s + b - a, m + d * s + b + a, m + d * s - b + a, z * s, col)

func ekle(mesh: ArrayMesh, mat: Material) -> void:
	if v.is_empty(): return
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_TEX_UV] = u
	if iki: a[Mesh.ARRAY_TEX_UV2] = u2
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	if mat: mesh.surface_set_material(mesh.get_surface_count() - 1, mat)

func tangentli(mesh: ArrayMesh, mat: Material) -> void:
	if v.is_empty(): return
	var t := PackedFloat32Array(); t.resize(v.size() * 4)
	for i in v.size():
		var q := Vector3.UP.cross(n[i])
		q = q.normalized() if q.length_squared() > 0.01 else Vector3.RIGHT
		t[i * 4] = q.x; t[i * 4 + 1] = q.y; t[i * 4 + 2] = q.z; t[i * 4 + 3] = 1.0
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_TANGENT] = t
	if iki: a[Mesh.ARRAY_TEX_UV2] = u2
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	mesh.surface_set_material(mesh.get_surface_count() - 1, mat)
