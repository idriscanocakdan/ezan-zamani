extends SceneTree
# Khronos "Car Concept" modelini (CC BY 4.0; aslı Unity Fan, CC0) telefona uygun tek gövdeye çevirir. Logolu ve görünmeyen parçalar atılır, doku kullanılmaz.
# godot --headless --path godot -s ../tools/spor.gd -- <CarConcept.glb>
const AT := ["Wipers", "Engine", "Cage", "Pedal", "Axles", "License", "Emblem", "HoodInterior", "HoodUnder", "RearHatch", "Floormats", "BrakePad", "SteeringDash"]
const OLCEK := 0.93
func _seyrelt(y: Yigin, oran: float) -> ArrayMesh: # kaynak normaller korunarak sadeleşir
	var g := ArrayMesh.new(); y.ekle(g, null); var st := SurfaceTool.new(); st.create_from(g, 0); st.index()
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays()); im.generate_lods(60.0, 0.0, [])
	var a := im.get_surface_arrays(0); var tam: int = a[Mesh.ARRAY_INDEX].size(); var sec: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for l in im.get_surface_lod_count(0):
		var q := im.get_surface_lod_indices(0, l); print("   lod ", q.size() / 3, " hata ", im.get_surface_lod_size(0, l))
		if q.size() >= tam * oran: sec = q
	var esk := {}; var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
	for i in sec:
		if not esk.has(i): esk[i] = v.size(); v.append(a[Mesh.ARRAY_VERTEX][i]); n.append(a[Mesh.ARRAY_NORMAL][i]); c.append(a[Mesh.ARRAY_COLOR][i])
		ix.append(esk[i])
	var d := []; d.resize(Mesh.ARRAY_MAX); d[Mesh.ARRAY_VERTEX] = v; d[Mesh.ARRAY_NORMAL] = n; d[Mesh.ARRAY_COLOR] = c; d[Mesh.ARRAY_INDEX] = ix
	var o := ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, d); print("  ", tam / 3, " -> ", ix.size() / 3); return o
func _topla(y: Yigin, g: Mesh, i: int, t: Transform3D, col: Color) -> void:
	var a := g.surface_get_arrays(i); var V: PackedVector3Array = a[0]; var N: PackedVector3Array = a[1]; var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var b := t.basis.inverse().transposed(); var ters := t.basis.determinant() < 0.0
	for k in range(0, I.size(), 3):
		for j: int in ([I[k], I[k + 2], I[k + 1]] if ters else [I[k], I[k + 1], I[k + 2]]): y.v.append(t * V[j]); y.n.append((b * N[j]).normalized()); y.c.append(col); y.u.append(Vector2.ZERO)
func _initialize() -> void:
	var d := GLTFDocument.new(); var s := GLTFState.new(); assert(d.append_from_file(OS.get_cmdline_user_args()[0], s) == OK); var k := d.generate_scene(s); root.add_child(k); await process_frame
	var R := {"Glass": Color("#0c1216"), "Brakelight": Color("#8c0c12"), "Signallight": Color("#b5650f"), "Headlight": Color("#e8eef2"), "Rim1": Color("#2a2d30"), "Rim2": Color("#b4b9bd"), "Disc": Color("#8b8f92"), "Hardware": Color("#8f9498"), "Mirror": Color("#9fb4c2"), "Tireside": Color("#17181a"), "Tiretread": Color("#141517"), "Interior 3 Carmine": Color("#5d1a1b")}
	var B := Yigin.new(); var P := Yigin.new(); var C := Yigin.new(); var T := {}; var kut := AABB()
	for m: MeshInstance3D in k.find_children("*", "MeshInstance3D", true, false):
		if AT.any(func(x: String) -> bool: return x in m.name): continue
		var t := m.global_transform; var teker := ""
		var u: Node = m
		while u: # tekerlek parçaları ayrı
			if String(u.name).begins_with("Wheel"): teker = String(u.name).substr(0, 11) if "Front" in u.name else String(u.name).substr(0, 10); break
			u = u.get_parent()
		for i in m.mesh.get_surface_count():
			var mt := m.mesh.surface_get_material(i); var ad: String = mt.resource_name if mt else ""; var col: Color = R.get(ad, Color("#15171a"))
			if teker != "": 
				if not T.has(teker): T[teker] = Yigin.new()
				_topla(T[teker], m.mesh, i, t, col)
			else: _topla(B if ad.begins_with("Paint 1") else (C if ad == "Glass" else P), m.mesh, i, t, Color.WHITE if ad.begins_with("Paint 1") else col)
	var mn := Vector3.ONE * 99; var mx := -mn
	for y: Yigin in [B, P, C]:
		for q in y.v: mn = mn.min(q); mx = mx.max(q)
	print("kutu ", mn, mx)
	for ad: String in T:
		var a := Vector3.ONE * 99; var b := -a
		for q: Vector3 in T[ad].v: a = a.min(q); b = b.max(q)
		print(ad, " ", T[ad].v.size() / 3, " merkez ", (a + b) / 2.0, " boy ", b - a)
	if OS.get_cmdline_user_args().size() > 1: _kaydet(B, P, C, T)
	quit()
func _kaydet(B: Yigin, P: Yigin, C: Yigin, T: Dictionary) -> void:
	# yere otur, ortala, ölçekle
	var tz := []; var tx := 0.0; var alt := 99.0; var ust := 0.0
	for ad: String in T:
		var a := Vector3.ONE * 99; var b := -a
		for q: Vector3 in T[ad].v: a = a.min(q); b = b.max(q)
		T[ad].set_meta("o", (a + b) / 2.0); alt = minf(alt, a.y); tx = absf((a.x + b.x) / 2.0); ust = (b.y - a.y) / 2.0
		tz.append((a.z + b.z) / 2.0)
	var z0: float = (tz.max() + tz.min()) / 2.0; var don := func(q: Vector3) -> Vector3: return Vector3(q.x, q.y - alt, q.z - z0) * OLCEK
	for y: Yigin in [B, P, C]:
		for i in y.v.size(): y.v[i] = don.call(y.v[i])
	for r: String in ["#e8eef2", "#8c0c12"]: # farların ve stopların yeri
		var a := Vector3.ONE * 99; var b := -a
		for i in P.v.size():
			if P.c[i].is_equal_approx(Color(r)) and P.v[i].x > 0.0: a = a.min(P.v[i]); b = b.max(P.v[i])
		print("ışık ", a, b)
	var g := _seyrelt(B, 0.2); var g2 := ArrayMesh.new()
	for z: Yigin in [P, C]: g2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _seyrelt(z, 0.2).surface_get_arrays(0))
	g2 = ArabaModel.lodlu(g2); ArabaModel.temas().ekle(g2, null)
	var sol: String = T.keys().filter(func(x: String) -> bool: return T[x].get_meta("o").x > 0.0 and "Rear" in x)[0]; var w: Yigin = T[sol]
	for i in w.v.size(): w.v[i] = (w.v[i] - w.get_meta("o")) * OLCEK
	var tk := _seyrelt(w, 0.16)
	var f := ResourceSaver.FLAG_COMPRESS; DirAccess.make_dir_recursive_absolute("res://model/arac")
	ResourceSaver.save(ArabaModel.lodlu(g), "res://model/arac/spor_govde.res", f); ResourceSaver.save(g2, "res://model/arac/spor_parca.res", f); ResourceSaver.save(ArabaModel.lodlu(tk), "res://model/arac/spor_teker.res", f)
	print("teker x ", tx * OLCEK, " yarıçap ", ust * OLCEK, " z ", (tz.max() - z0) * OLCEK, " kutu ", g.get_aabb())
