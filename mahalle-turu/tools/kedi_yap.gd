extends SceneTree
func _init() -> void:
	for q: Array in [["kedi", 11], ["kedi_uzak", 1]]:
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("%s/%s.json" % [OS.get_environment("S"), q[0]]))
		var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var u := PackedVector2Array(); var ix := PackedInt32Array()
		for s in int(q[1]):
			var o := v.size()
			for i in (j.v.size() if s == 0 else int(j.k)):
				v.append(Vector3(j.v[i][0], j.v[i][1], j.v[i][2])); n.append(Vector3(j.n[i][0], j.n[i][1], j.n[i][2])); c.append(Color(j.c[i][0], j.c[i][1], j.c[i][2])); u.append(Vector2(s / 10.0, 0))
			for i in (j.f.size() if s == 0 else int(j.kf)): for t: float in j.f[i]: ix.append(o + int(t))
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_TEX_UV2] = u; a[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); print(q[0], " ", ix.size() / 3, " ", ResourceSaver.save(m, "res://model/%s.res" % q[0], ResourceSaver.FLAG_COMPRESS))
	quit()
