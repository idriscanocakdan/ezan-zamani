class_name Insan
extends Node3D
# Yürüyen insan: oyuncu, hikâye kişileri ve sokaktakiler. Ön yüz +z.
# Modeller ve hareket kayıtları Microsoft Rocketbox'tan (MIT); tools/karakter.gd, hareket.gd ve karakter_doku.py çevirir.
const ERKEK := ["e1", "e3", "e4", "e5", "e6", "e7", "e8"] # hikâye kişileri sokakta ikinci kez görünmez
const KADIN := ["k1", "k2", "k3", "k4", "k5", "k6"]
var _g: Node3D
var _s: Skeleton3D
var _a := AnimationPlayer.new()
var _k := {}
var _c := "e" # hareket takımı
var _faz := 0.0
var _konus := 0.0
var _kirp := 1.0
var _hiz := 0.0
var _agir := false
var _vites := 0 # 0 durur, 1 yürür, 2 hızlı yürür, 3 tempolu koşar, 4 ara, 5 depar
var _yaw := INF
var _yat := 0.0
var havada := false
var adim := 0 # atılan adım sayısı (ayak sesi için)
var _dur := ""
var konusuyor := false
var dinliyor := false
static var _mat := {}
static var _hrk: AnimationLibrary
# g: {tip, kadin, boy, agir}
func _init(g: Dictionary) -> void:
	var K: bool = g.get("kadin", false); var tip: String = g.get("tip", "deniz_k" if K else "deniz_e"); _c = "k" if K else "e"; _agir = g.get("agir", false)
	_g = (load("res://model/%s.glb" % tip) as PackedScene).instantiate(); add_child(_g); _g.scale = Vector3.ONE * float(g.get("boy", 1.0))
	_s = _g.find_children("*", "Skeleton3D", true, false)[0]
	for i in _s.get_bone_count(): _k[_s.get_bone_name(i).replace("Bip01 ", "").replace("Bip01_", "")] = i
	for m: MeshInstance3D in _g.find_children("*", "MeshInstance3D", true, false):
		m.custom_aabb = AABB(Vector3(-0.9, -0.1, -0.9), Vector3(1.8, 2.1, 1.8))
		for i in m.mesh.get_surface_count(): m.set_surface_override_material(i, _malzeme(tip, m.mesh.surface_get_material(i).resource_name))
	if _hrk == null: _hrk = load("res://model/hareket.res")
	_a.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; _a.deterministic = true
	_s.get_parent().add_child(_a); _a.root_node = _a.get_path_to(_s.get_parent()) if _a.is_inside_tree() else NodePath(".."); _a.add_animation_library("", _hrk)
	if Malzeme.m.has("ayak"): var go := MeshInstance3D.new(); go.mesh = Malzeme.m.ayak; go.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(go)
	_dur = ("dur_" + _c) + ["", "2"][randi() % 2]; _a.play(_dur); _a.seek(randf() * 8.0, true); _konus = randf() * 9.0
static func _malzeme(tip: String, ad: String) -> StandardMaterial3D:
	var an := tip + "_" + ad
	if _mat.has(an): return _mat[an]
	var q := StandardMaterial3D.new(); var sac := ad == "opacity"
	q.albedo_texture = load("res://model/%s_color.%s" % [an, "png" if sac else "jpg"]); q.roughness = 0.72 if ad == "head" else (0.95 if sac else 0.9); q.metallic_specular = 0.12 if ad == "head" else (0.06 if sac else 0.2)
	if sac: q.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; q.alpha_scissor_threshold = 0.38; q.cull_mode = BaseMaterial3D.CULL_DISABLED; q.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
	elif ResourceLoader.exists("res://model/%s_normal.jpg" % an): q.normal_enabled = true; q.normal_texture = load("res://model/%s_normal.jpg" % an)
	_mat[an] = q; return q
func _oyna(ad: String, hiz := 1.0) -> void:
	if _a.current_animation != ad: _a.play(ad, 0.35)
	_a.speed_scale = hiz
const ESIK := [0.15, 1.3, 2.1, 3.8, 5.0]
func _adimla() -> void: # hıza uyan kaydı aynı adımdan sürdürür; kayıt hep kendi temposuna yakın oynar
	var h: Dictionary = _hrk.get_meta("hiz"); var y: String = ("agir" if _agir else "yuru_" + _c) if _vites == 1 else ["", "", "hizli_", "kos_", "ara_", "depar_"][_vites] + _c
	if _a.current_animation != y:
		var yuruyor := _a.current_animation != "" and not (_a.current_animation.begins_with("dur") or _a.current_animation.begins_with("anlat") or _a.current_animation.begins_with("dinle"))
		var f := _a.current_animation_position / _a.current_animation_length if yuruyor else 0.0
		_a.play(y, 0.2); _a.seek(f * _a.current_animation_length)
	_a.speed_scale = clampf(_hiz / h[y], 0.6, 1.35)
func _egil(dt: float) -> void: # koşarken dönüşün içine yatar
	if not is_inside_tree() or dt <= 0.0: return
	var w := 0.0 if _yaw == INF else clampf(angle_difference(_yaw, global_rotation.y) / dt, -5.0, 5.0); _yaw = global_rotation.y
	_yat = lerpf(_yat, clampf(-w * _hiz * 0.016, -0.2, 0.2) if _hiz > 1.6 else 0.0, minf(1.0, dt * 6.0)); _g.rotation.z = _yat
func _ek(k: String, d: Vector3) -> void: # kemiğe kayıttan sonra küçük bir dönüş ekler
	if _k.has(k): var i: int = _k[k]; _s.set_bone_pose_rotation(i, _s.get_bone_pose_rotation(i) * Quaternion.from_euler(d))
func canlan(dt: float, hiz: float) -> void:
	_hiz = lerpf(_hiz, absf(hiz), minf(1.0, dt * 12.0)); _konus += dt
	while _vites < 5 and _hiz > ESIK[_vites] * 1.05: _vites += 1
	while _vites > 0 and _hiz < ESIK[_vites - 1] * 0.92: _vites -= 1
	if havada: # koşunun havadaki adımında asılı kalır
		var y := "kos_" + _c
		if _a.current_animation != y: _a.play(y, 0.12); _a.seek(0.0)
		_a.speed_scale = 0.22
	elif _vites > 0: _adimla()
	elif konusuyor: _oyna(("anlat_" + _c) if _dur.ends_with("2") else ("anlat_" + _c + "2"))
	elif dinliyor: _oyna("dinle_" + _c)
	else: _oyna(_dur)
	var once := _a.current_animation_position; _a.advance(dt)
	if _vites > 0 and not havada: # ayak, öne uzandıktan hemen sonra basar: turda iki adım
		var u := _a.current_animation_length; var x := floori(fposmod(once / u - 0.07, 1.0) * 2.0); var y := floori(fposmod(_a.current_animation_position / u - 0.07, 1.0) * 2.0)
		if x != y: adim += 1
	_egil(dt)
	if konusuyor: _ek("MJaw", Vector3(0, 0, -maxf(0.0, sin(_konus * 13.0) * 0.6 + sin(_konus * 8.3) * 0.5) * 0.16))
	_kirp -= dt
	if _kirp < -0.14: _kirp = randf_range(1.8, 5.0)
	var g := clampf(1.0 - absf(_kirp + 0.07) / 0.07, 0.0, 1.0)
	if g > 0.0: _ek("REyeBlinkTop", Vector3(0, 0, -g * 0.45)); _ek("LEyeBlinkTop", Vector3(0, 0, -g * 0.45))
static func rastgele(R: RandomNumberGenerator) -> Dictionary:
	var k := R.randf() < 0.46; var l := KADIN if k else ERKEK; var t: String = l[R.randi() % l.size()]
	return {"kadin": k, "tip": t, "boy": R.randf_range(0.95, 1.03), "agir": t in ["e1", "e7"]}
