class_name Ses
extends Node
# Motor, korna, yağmur, çarpma ve radyo. Anlaşmalı kanallar sunucudan gelir.
var kanallar := [{"ad": "Ünye Sakin", "p": ["sakin_1", "sakin_2"]}, {"ad": "Ünye Yol", "p": ["yol_1", "yol_2"]}, {"ad": "Ünye Gece", "p": ["gece_1", "gece_2"]}]
var secili := 0
var _c := {}
var _radyo := AudioStreamPlayer.new()
var _s := 0
var _nesil := 0
var _depo := {}
var d: Dunya
var yaya := false # yürürken motor ve radyo susar

func _init(pd: Dunya) -> void: d = pd
func _ready() -> void:
	for k: String in ["motor", "korna", "yagmur", "carp", "eds"]:
		var p := AudioStreamPlayer.new(); var w: AudioStreamWAV = load("res://ses/%s.wav" % k)
		if not k in ["carp", "eds"]: w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_end = int(w.get_length() * w.mix_rate)
		p.stream = w; p.volume_db = -60.0; add_child(p); _c[k] = p
	add_child(_radyo); _radyo.volume_db = -9.0; _radyo.finished.connect(func() -> void: _s += 1; _cal())
	var a := ConfigFile.new()
	if a.load("user://ayar.cfg") == OK: secili = a.get_value("radyo", "kanal", 0)
	_c.eds.volume_db = -8.0; _anlasmali()

func _anlasmali() -> void:
	var r := await d._indir(d.sunucu + "/api/radyo")
	var j: Variant = JSON.parse_string(r[0].get_string_from_utf8()) if r else null
	if j is Array:
		for k: Variant in j:
			if k is Dictionary and k.get("parcalar") is Array and k.parcalar.size(): kanallar.append({"ad": str(k.get("ad", "Radyo")).left(18), "sponsor": str(k.get("sponsor", "")), "url": k.parcalar})

func ad() -> String: return "Radyo kapalı" if secili < 0 or secili >= kanallar.size() else kanallar[secili].ad
func basla() -> void:
	for k: String in ["motor", "yagmur", "korna"]:
		if not _c[k].playing: _c[k].play()
	if not _radyo.playing: _s = randi() % 2; _cal()
func sonraki() -> String:
	secili = -1 if secili >= kanallar.size() - 1 else secili + 1
	var a := ConfigFile.new(); a.load("user://ayar.cfg"); a.set_value("radyo", "kanal", secili); a.save("user://ayar.cfg")
	_s = 0; _cal()
	return ad() + (" · sponsor: " + kanallar[secili].sponsor if secili >= 0 and kanallar[secili].get("sponsor", "") else "")
func _cal() -> void:
	_radyo.stop(); _nesil += 1
	if secili < 0 or secili >= kanallar.size(): return
	var k: Dictionary = kanallar[secili]
	var n := _nesil
	if k.has("p"): _radyo.stream = load("res://ses/%s.ogg" % k.p[_s % k.p.size()])
	else:
		var u: String = k.url[_s % k.url.size()]
		if not _depo.has(u):
			var r := await d._indir(u)
			if n != _nesil: return
			if r.is_empty(): return
			var m := AudioStreamMP3.new(); m.data = r[0]; _depo.clear(); _depo[u] = m
		_radyo.stream = _depo[u]
	_radyo.play()

func deklansor() -> void: _c.eds.play()
func guncelle(dt: float, ar: Araba, g: Dictionary, yagis: float) -> void:
	var v := absf(ar.hiz)
	var vites := 0
	for s: float in [6.0, 12.0, 19.0, 27.0]:
		if v > s: vites += 1
	var alt: float = [0.0, 6.0, 12.0, 19.0, 27.0][vites]
	var ust_: float = [6.0, 12.0, 19.0, 27.0, 42.0][vites]
	var dev := 0.85 + (v - alt) / (ust_ - alt) * (1.5 if vites == 0 else 0.95) + (0.35 if vites else 0.0)
	var k := minf(1.0, dt * 7.0)
	_c.motor.pitch_scale = lerpf(_c.motor.pitch_scale, 0.5 if ar.bos_depo and v < 0.5 else dev, k)
	_c.motor.volume_db = lerpf(_c.motor.volume_db, -60.0 if ar.bos_depo else (-15.0 if g.gaz > 0.0 else -22.0), k)
	_radyo.stream_paused = yaya
	if yaya: _c.motor.volume_db = -60.0
	_c.korna.volume_db = -11.0 if g.korna else -60.0
	_c.yagmur.volume_db = lerpf(_c.yagmur.volume_db, -60.0 if yagis < 0.05 else -24.0 + minf(yagis, 4.0) * 2.0, k * 0.3)
	if ar.carpma > 1.5 and not _c.carp.playing: _c.carp.volume_db = clampf(-22.0 + ar.carpma * 1.6, -22.0, -4.0); _c.carp.play()
