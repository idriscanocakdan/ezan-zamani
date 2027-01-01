extends SceneTree
# Microsoft Rocketbox (MIT) karakterlerini ve hareketlerini oyun biçimine çevirir.
# godot --headless --path godot -s ../tools/karakter.gd -- <fbx klasörü> <hareket klasörü>
const KISI := {"Male_Adult_02": "deniz_e", "Female_Adult_07": "deniz_k", "Female_Adult_06": "hacer", "Male_Adult_05": "temel", "Construction_Male_02": "cemal", "Business_Male_04": "rifat", "Male_Adult_20": "dursun", "Female_Adult_14": "fadime",
	"Male_Adult_03": "e1", "Male_Adult_07": "e2", "Male_Adult_08": "e3", "Male_Adult_13": "e4", "Male_Adult_14": "e5", "Female_Adult_05": "k1", "Female_Adult_09": "k2", "Female_Adult_15": "k3", "Female_Adult_02": "k4", "Male_Adult_11": "e6", "Business_Male_07": "e7", "Male_Adult_06": "e8", "Female_Adult_01": "k6", "Female_Adult_96": "k5"} # 96: 06 numaranın aynısı, yüzü yaşlandırılmamış
const HAREKET := {"m_walk_neutral_01": "yuru_e", "f_walk_neutral_01": "yuru_k", "m_walk_slow_01": "agir", "m_run_neutral_01": "kos_e", "f_run_neutral_01": "kos_k", "m_idle_neutral_01": "dur_e", "m_idle_neutral_02": "dur_e2", "f_idle_neutral_01": "dur_k", "f_idle_neutral_02": "dur_k2",
	"m_gestic_talk_neutral_01": "anlat_e", "m_gestic_talk_relaxed_01": "anlat_e2", "f_gestic_talk_neutral_01": "anlat_k", "f_gestic_talk_relaxed_01": "anlat_k2", "m_gestic_listen_neutral_01": "dinle_e", "f_gestic_listen_neutral_01": "dinle_k"}
func _ac(f: String) -> Node:
	var d := FBXDocument.new(); var s := FBXState.new(); assert(d.append_from_file(f, s) == OK); return d.generate_scene(s)
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for ad: String in KISI:
		var n := _ac("%s/%s__%s.fbx" % [a[0], ad, ad]); var sk: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]; var y := ""
		for c in n.find_children("*", "AnimationPlayer", true, false): c.free()
		for c in sk.get_children():
			if c is MeshInstance3D and "hipoly" in c.name:
				var g: ArrayMesh = c.mesh.duplicate(); var q := ArrayMesh.new()
				for i in g.get_surface_count():
					var d := g.surface_get_arrays(i); d[Mesh.ARRAY_COLOR] = null; q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, d, [], {}, g.surface_get_format(i) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
					var m := StandardMaterial3D.new(); m.resource_name = g.surface_get_material(i).resource_name.split("_", true, 1)[1]; q.surface_set_material(i, m); y += " %s:%d" % [m.resource_name, d[Mesh.ARRAY_INDEX].size() / 3]
				c.mesh = q; c.name = "beden"
			else: sk.remove_child(c); c.free()
		sk.position = Vector3.ZERO
		var gd := GLTFDocument.new(); var st := GLTFState.new(); gd.append_from_scene(n, st); gd.write_to_filesystem(st, "res://model/%s.glb" % KISI[ad]); print(KISI[ad], y, " kalca ", sk.get_bone_rest(0).origin.y); n.free()
	var lib := AnimationLibrary.new(); var hz := {}
	for f: String in HAREKET:
		var n := _ac("%s/%s.max.fbx" % [a[1], f]); var p: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]; var q: Animation = p.get_animation(p.get_animation_list()[0]); var k: String = HAREKET[f]; var o := Animation.new()
		var uz := minf(q.length, 14.0); o.length = uz; o.loop_mode = Animation.LOOP_LINEAR; var yol := 0.0
		for t in q.get_track_count():
			var b := String(q.track_get_path(t)); var tur := q.track_get_type(t)
			if "MotionExtraction" in b:
				if tur == Animation.TYPE_POSITION_3D: yol = (q.position_track_interpolate(t, q.length) - q.position_track_interpolate(t, 0.0)).length()
				continue
			if not b.begins_with("Skeleton3D:") or b.ends_with("Nub") or "Footsteps" in b: continue
			if tur == Animation.TYPE_POSITION_3D and not b.ends_with(":Bip01"): continue
			if tur == Animation.TYPE_SCALE_3D: continue
			var i := o.add_track(tur); o.track_set_path(i, b); var adet := maxi(2, int(ceil(uz * 20.0)) + 1)
			for z in adet:
				var s := minf(uz, z / 20.0); var har := clampf((s - (uz - 0.5)) / 0.5, 0.0, 1.0) if uz < q.length else 0.0 # kırpılan kayıt başa yumuşak döner
				if tur == Animation.TYPE_POSITION_3D: o.position_track_insert_key(i, s, q.position_track_interpolate(t, s).lerp(q.position_track_interpolate(t, 0.0), har))
				else: o.rotation_track_insert_key(i, s, q.rotation_track_interpolate(t, s).slerp(q.rotation_track_interpolate(t, 0.0), har))
		o.optimize(0.004, 0.01, 3); lib.add_animation(k, o); hz[k] = snappedf(yol / q.length, 0.01); print(k, " süre %.2f hız %.2f iz %d" % [uz, yol / q.length, o.get_track_count()]); n.free()
	lib.set_meta("hiz", hz); ResourceSaver.save(lib, "res://model/hareket.res", ResourceSaver.FLAG_COMPRESS); quit()
