extends SceneTree
# Microsoft Rocketbox (MIT) hareket kayıtlarını godot/model/hareket.res dosyasına çevirir.
# godot --headless --path godot -s ../tools/hareket.gd -- <kayıt klasörü>...
# Oyundaki iskelette Bip01 kemiği yoktur (düğümdür): kalçanın iniş çıkışı ve dönüşü Pelvis kemiğine yazılır.
# Yürüyüş ve koşular sol ayak en öndeyken başlar; böylece biri ötekine aynı adımda geçer.
const KARE := 30.0
const HAREKET := {"m_walk_neutral_01": "yuru_e", "f_walk_neutral_01": "yuru_k", "m_walk_fast_01": "hizli_e", "f_walk_fast_01": "hizli_k", "m_walk_slow_01": "agir", "m_run_neutral": "kos_e", "f_run_neutral": "kos_k", "m_run_fast_01": "depar_e", "f_run_fast_01": "depar_k",
	"m_idle_neutral_01": "dur_e", "m_idle_neutral_02": "dur_e2", "f_idle_neutral_01": "dur_k", "f_idle_neutral_02": "dur_k2",
	"m_gestic_talk_neutral_01": "anlat_e", "m_gestic_talk_relaxed_01": "anlat_e2", "f_gestic_talk_neutral_01": "anlat_k", "f_gestic_talk_relaxed_01": "anlat_k2", "m_gestic_listen_neutral_01": "dinle_e", "f_gestic_listen_neutral_01": "dinle_k"}
const ADIM := ["yuru", "hizli", "agir", "kos", "depar"]
const KOK := Quaternion(0.5, 0.5, 0.5, -0.5) # karakter dosyasındaki Bip01 düğümünün dönüşü
var _lib := AnimationLibrary.new()
var _hz := {}
func _init() -> void:
	for f: String in HAREKET:
		for k in OS.get_cmdline_user_args():
			if FileAccess.file_exists("%s/%s.max.fbx" % [k, f]): _cevir("%s/%s.max.fbx" % [k, f], HAREKET[f]); break
		if not _lib.has_animation(HAREKET[f]): printerr("kayıt yok: ", f); quit(1); return
	for c: String in ["e", "k"]: _ara("ara_" + c, "kos_" + c, "depar_" + c)
	_lib.set_meta("hiz", _hz); ResourceSaver.save(_lib, "res://model/hareket.res", ResourceSaver.FLAG_COMPRESS); quit()
func _cevir(f: String, k: String) -> void:
	var d := FBXDocument.new(); var s := FBXState.new(); assert(d.append_from_file(f, s) == OK); var n := d.generate_scene(s)
	var p: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]; var q := p.get_animation(p.get_animation_list()[0]); var sk: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]
	var iz := {}; var kp := -1; var kr := -1; var yp := -1
	for t in q.get_track_count():
		var b := String(q.track_get_path(t)); var tur := q.track_get_type(t)
		if "MotionExtraction" in b:
			if tur == Animation.TYPE_POSITION_3D: yp = t
		elif b == "Skeleton3D:Bip01":
			if tur == Animation.TYPE_POSITION_3D: kp = t
			elif tur == Animation.TYPE_ROTATION_3D: kr = t
		elif b.begins_with("Skeleton3D:") and tur == Animation.TYPE_ROTATION_3D and not b.ends_with("Nub") and not "Footsteps" in b: iz[b.trim_prefix("Skeleton3D:")] = t
	var adimli := ADIM.any(func(x: String) -> bool: return k.begins_with(x)); var uz := q.length if adimli else minf(q.length, 14.0); var adet := int(round(uz * KARE))
	var boy := 0.92329 if f.get_file().begins_with("f_") else 0.895185 # dik durunca kalça yüksekliği
	var yer := func(t: float) -> Vector3: var v := q.position_track_interpolate(kp, t); return v - q.position_track_interpolate(yp, t) if yp >= 0 else v
	var ayak := func(t: float, ad: String) -> Vector3: # kemik zinciri boyunca yer
		var b := sk.find_bone(ad); var x := Transform3D.IDENTITY
		while b >= 0:
			var bn := sk.get_bone_name(b); var r := sk.get_bone_rest(b); var z := Transform3D(Basis(q.rotation_track_interpolate(iz[bn], t)) if iz.has(bn) else r.basis, r.origin)
			if bn == "Bip01": z = Transform3D(Basis(q.rotation_track_interpolate(kr, t)), yer.call(t))
			x = z * x; b = sk.get_bone_parent(b)
		return x.origin
	var bas := 0.0; var alt := INF; var ort := Vector3.ZERO; var en := -INF
	for i in adet:
		var t := uz * i / adet; var l: Vector3 = ayak.call(t, "Bip01 L Foot"); var r: Vector3 = ayak.call(t, "Bip01 R Foot"); ort += yer.call(t) / adet; alt = minf(alt, minf(l.y, r.y))
		if adimli and l.z - r.z > en: en = l.z - r.z; bas = t
	var o := Animation.new(); o.length = uz; o.loop_mode = Animation.LOOP_LINEAR
	var ekle := func(ad: String, tur: int, al: Callable) -> void:
		var i := o.add_track(tur); o.track_set_path(i, "Skeleton3D:" + ad)
		for z in adet + 1:
			var g := float(z) / adet * uz; var t := fposmod(bas + g, q.length) if adimli else g; var v: Variant = al.call(t)
			if not adimli and uz < q.length: # kırpılan kayıt başa yumuşak döner
				var h := clampf((g - (uz - 0.5)) / 0.5, 0.0, 1.0); var ilk: Variant = al.call(0.0); v = v.slerp(ilk, h) if v is Quaternion else v.lerp(ilk, h)
			if v is Quaternion: o.rotation_track_insert_key(i, g, v)
			else: o.position_track_insert_key(i, g, v)
	var ters := KOK.inverse()
	ekle.call("Bip01 Pelvis", Animation.TYPE_POSITION_3D, func(t: float) -> Vector3: var v: Vector3 = yer.call(t); return ters * Vector3(v.x - ort.x, v.y - boy, v.z - ort.z))
	for ad: String in iz:
		var tr: int = iz[ad]
		if ad == "Bip01 Pelvis": ekle.call(ad, Animation.TYPE_ROTATION_3D, func(t: float) -> Quaternion: return (ters * q.rotation_track_interpolate(kr, t) * q.rotation_track_interpolate(tr, t)).normalized())
		else: ekle.call(ad, Animation.TYPE_ROTATION_3D, func(t: float) -> Quaternion: return q.rotation_track_interpolate(tr, t))
	var yol := (q.position_track_interpolate(yp, q.length) - q.position_track_interpolate(yp, 0.0)).length() if yp >= 0 else 0.0
	if not adimli: o.optimize(0.004, 0.01, 3)
	_lib.add_animation(k, o); _hz[k] = snappedf(yol / q.length, 0.01); print(k, " süre %.2f hız %.2f başlangıç %.2f kalça %.3f ayak altı %.3f" % [uz, yol / q.length, bas, ort.y, alt]); n.free()
func _ara(ad: String, a: String, b: String) -> void: # iki koşunun ortası
	var A := _lib.get_animation(a); var B := _lib.get_animation(b); var o := Animation.new(); o.length = (A.length + B.length) / 2.0; o.loop_mode = Animation.LOOP_LINEAR
	for t in A.get_track_count():
		var u := B.find_track(A.track_get_path(t), A.track_get_type(t))
		if u < 0: continue
		var i := o.add_track(A.track_get_type(t)); o.track_set_path(i, A.track_get_path(t))
		for z in 21:
			var f := z / 20.0
			if A.track_get_type(t) == Animation.TYPE_POSITION_3D: o.position_track_insert_key(i, f * o.length, A.position_track_interpolate(t, f * A.length).lerp(B.position_track_interpolate(u, f * B.length), 0.5))
			else: o.rotation_track_insert_key(i, f * o.length, A.rotation_track_interpolate(t, f * A.length).slerp(B.rotation_track_interpolate(u, f * B.length), 0.5))
	_lib.add_animation(ad, o); _hz[ad] = (_hz[a] + _hz[b]) / 2.0
