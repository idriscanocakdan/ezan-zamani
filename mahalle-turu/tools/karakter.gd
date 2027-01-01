extends SceneTree
# Microsoft Rocketbox (MIT) karakterlerini oyun biçimine çevirir.
# godot --headless --path godot -s ../tools/karakter.gd -- <fbx klasörü>   (hareketler: tools/hareket.gd)
const KISI := {"Male_Adult_02": "deniz_e", "Female_Adult_07": "deniz_k", "Female_Adult_06": "hacer", "Male_Adult_05": "temel", "Construction_Male_02": "cemal", "Business_Male_04": "rifat", "Male_Adult_20": "dursun", "Female_Adult_14": "fadime",
	"Male_Adult_03": "e1", "Male_Adult_07": "e2", "Male_Adult_08": "e3", "Male_Adult_13": "e4", "Male_Adult_14": "e5", "Female_Adult_05": "k1", "Female_Adult_09": "k2", "Female_Adult_15": "k3", "Female_Adult_02": "k4", "Male_Adult_11": "e6", "Business_Male_07": "e7", "Male_Adult_06": "e8", "Female_Adult_01": "k6", "Female_Adult_96": "k5"} # 96: 06 numaranın aynısı, yüzü yaşlandırılmamış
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
	quit()
