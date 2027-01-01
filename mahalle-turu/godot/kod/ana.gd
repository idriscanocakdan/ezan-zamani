extends Node3D
# Oyun akışı. Deneme için: godot -- --yer=41.1262,37.2854,Ünye --saat=12 --hava=yagmur --resim=/tmp/a.png
var dunya := Dunya.new()
var araba: Araba
var canli: Canli
var hava := Hava.new()
var ui := Arayuz.new()
var rota: Rota
var ses: Ses
var gorev := Gorev.new()
var trafik: Trafik
var menu := Menu.new()
var kam := Camera3D.new()
var kam_a := 0.0
var kam_tur := 0
var farlar := false
var nokta := Vector2(41.1262, 37.2854)
var arg := {}
var _t := 0.0
var _tik := 0.0
const KAM := [[6.2, 2.3, 1.05], [10.5, 4.6, 1.0], [0.0, 0.0, 0.0], [5.0, 32.0, 0.0]]

func _ready() -> void:
	for s in OS.get_cmdline_user_args():
		var q := s.trim_prefix("--").split("=", true, 1); arg[q[0]] = q[1] if q.size() > 1 else ""
	Malzeme.hazirla()
	dunya.sunucu = arg.get("sunucu", ProjectSettings.get_setting("mahalle/sunucu", "http://localhost:8099"))
	araba = Araba.new(dunya); canli = Canli.new(dunya); rota = Rota.new(dunya); ses = Ses.new(dunya); trafik = Trafik.new(dunya); ui.trafik = trafik
	for n: Node in [dunya, hava, araba, canli, rota, ses, kam]: add_child(n)
	var k := CanvasLayer.new(); add_child(k); ui.d = dunya; ui.ar = araba; ui.canli = canli; ui.rota = rota; k.add_child(ui); ui.dugme.connect(_dugme)
	gorev.d = dunya; gorev.canli = canli; gorev.rota = rota; ui.gorev = gorev; k.add_child(gorev); gorev.soyle.connect(soyle); gorev.kapandi.connect(func() -> void: ui.show())
	trafik.ihlal.connect(func(ne: String, c: int, agir: bool) -> void:
		if gorev.ceza(ne, c, agir): ui.flas = 0.4; ses.deklansor())
	menu.d = dunya; k.add_child(menu); menu.hide(); menu.basla.connect(git)
	menu.hedef.connect(func(a: float, b: float, s: String) -> void: ui.show(); rota.kur(araba.p, Vector2(a, b), s))
	menu.kapandi.connect(func() -> void: ui.show())
	rota.vardi.connect(func() -> void:
		if gorev.rol != "kargo": soyle("Hedefe vardın")); rota.hata.connect(soyle)
	kam.current = true; kam.far = 900; kam.near = 0.15
	canli.baglan()
	if not arg.has("yer") and not arg.has("resim") or arg.has("menu"):
		ui.hide(); menu.ac(false)
		if arg.has("menu"): _menu_dene()
		return
	var y: PackedStringArray = arg.get("yer", "41.1262,37.2854,Ünye").split(",")
	git(y[0].to_float(), y[1].to_float(), y[2] if y.size() > 2 else "")

func git(la: float, lo: float, ad: String) -> void:
	nokta = Vector2(la, lo); ui.show(); gorev.birak(); rota.iptal(); ui.yukleniyor = true; ui.yer = ad; canli.cik()
	dunya.sifirla(Cografya.new(la, lo))
	_hava_al()
	var p := dunya.c.xz(la, lo)
	var t0 := Time.get_ticks_msec()
	if not await dunya.iste(Dunya.hucre(p)): print("HATA karo inmedi"); _olmadi("Harita indirilemedi. Bağlantını kontrol edip yeniden dene."); return
	print("karo hazir ms ", Time.get_ticks_msec() - t0)
	var l := dunya.yerler(p)
	if l.is_empty(): l = dunya.yerler(p, 600.0)
	if l.is_empty(): print("HATA yol yok"); _olmadi("Burada sürülecek yol yok. Başka bir yer seç."); return
	var i := await canli.gir("#" + araba.boya.albedo_color.to_html(false), l)
	trafik.sifirla(); araba.koy(l[i][0], l[i][1]); kam_a = araba.a
	hava.guncelle(0, la, lo, araba.position, true)
	farlar = hava.gece > 0.3
	ui.yukleniyor = false; ses.basla(); ui.kanal = ses.ad()
	if arg.has("resim"): _resimler()

func _hava_al() -> void:
	if arg.has("saat"):
		var gun := floorf(Time.get_unix_time_from_system() / 86400.0) * 86400.0
		hava.saat_kay = gun + (arg.saat.to_float() - 3.0) * 3600.0 - Time.get_unix_time_from_system()
	if arg.has("hava"):
		hava.ayarla({"yagmur": {"bulut": 0.95, "yagis": 2.0, "kar": false}, "kar": {"bulut": 0.95, "yagis": 1.5, "kar": true}, "sis": {"bulut": 0.7, "sis": 0.9}, "acik": {"bulut": 0.15}}.get(arg.hava, {})); return
	var n := nokta
	var r := await dunya._indir(dunya.sunucu + "/api/hava?lat=%.2f&lon=%.2f" % [n.x, n.y])
	if n != nokta or r.is_empty(): return
	var j: Variant = JSON.parse_string(r[0].get_string_from_utf8())
	if j is Dictionary: hava.ayarla(j); ui.hava = str(j.get("ad", "")) + (" %d°" % roundi(j.sicaklik) if j.get("sicaklik") != null else "")

func _dugme(ad: String) -> void:
	if ad == "bakis": kam_tur = (kam_tur + 1) % KAM.size()
	if ad == "far": farlar = not farlar
	if ad == "radyo": soyle("Radyo: " + ses.sonraki()); ui.kanal = ses.ad()
	if ad == "nereye":
		if rota.hedef != Vector2.INF:
			if gorev.rol == "kargo": gorev.birak()
			rota.iptal(); return
		menu.konum = dunya.c.ll(araba.p); ui.hide(); menu.ac(true)
	if ad == "gorev":
		if gorev.rol == "kargo": rota.iptal()
		if gorev.rol: gorev.birak(); soyle("İş bırakıldı"); return
		ui.hide(); gorev.ac(dunya.c.ll(araba.p))
	if ad == "yer": ui.hide(); menu.ac(false)

func soyle(s: String) -> void: ui.ileti = s; ui.ileti_t = 5.0
func _olmadi(s: String) -> void:
	_bitir(); ui.hide(); menu.ac(false); menu.geri.hide(); menu.not_.text = s
func _menu_dene() -> void:
	while not menu.harita.hazir: await get_tree().process_frame
	if arg.menu: menu.kutu.text = arg.menu; menu._yazildi(arg.menu)
	await get_tree().create_timer(arg.get("bekle", "3").to_float()).timeout
	get_viewport().get_texture().get_image().save_png(arg.resim); print("resim menu ", menu.liste.get_children().map(func(b: Button) -> String: return b.text), " ", menu.not_.text); get_tree().quit()

func _process(dt: float) -> void:
	dt = minf(dt, 0.05); _t += dt; _tik += dt; ui.ileti_t -= dt; ui.queue_redraw()
	if ui.yukleniyor: return
	var g := ui.oku()
	if arg.has("sur"): g.gaz = 1.0
	g.tutus = 0.7 if hava.durum.yagis > 0.1 else 1.0
	var once := araba.p
	araba.bos_depo = ui.yakit <= 0.0
	araba.adim(dt, g, canli.liste())
	ui.yakit = maxf(0.0, ui.yakit - once.distance_to(araba.p) / 12000.0)
	var ist := dunya.istasyon(araba.p)
	if ist != Vector2.INF and ist.distance_to(araba.p) < 25.0 and absf(araba.hiz) < 1.5: ui.yakit = minf(1.0, ui.yakit + dt * 0.22)
	araba.isik(g.fren > 0.0 or g.el, farlar)
	ses.guncelle(dt, araba, g, hava.durum.yagis if not hava.durum.kar else 0.0)
	gorev.konum = dunya.c.ll(araba.p); ui.flas -= dt; araba.tepe.visible = gorev.rol == "polis"
	trafik.guncelle(dt, araba, hava.simdi()); Malzeme.m.trafik_m.set_shader_parameter("saat", fposmod(hava.simdi(), 40.0))
	canli.guncelle(dt, araba, farlar); rota.guncelle(dt, araba.p, araba.a)
	hava.guncelle(dt, nokta.x, nokta.y, kam.position)
	if _tik > 0.25:
		_tik = 0.0; dunya.guncelle(araba.p)
		var y := dunya.yol(araba.p, 16.0, true)
		trafik.yol_siniri(dunya.yol(araba.p, 16.0))
		ui.sokak = y.yol.ad if y.d < INF else "İsimsiz yol"
		var s := Time.get_datetime_dict_from_unix_time(int(hava.simdi()) + 10800) # Türkiye: UTC+3
		ui.saat = "%02d:%02d" % [s.hour, s.minute]
	_kamera(dt)
	if arg.has("kus"): # deneme: hedefe yukarıdan bak (x,z metre kayması, yükseklik)
		var q: PackedStringArray = arg.kus.split(",")
		var h := dunya.c.xz(nokta.x, nokta.y)
		kam.position = Vector3(h.x + q[0].to_float(), dunya.y(h) + q[2].to_float(), h.y + q[1].to_float()); kam.look_at(Vector3(h.x, dunya.y(h) + 3.0, h.y)); ui.hide()

func _kamera(dt: float) -> void:
	var c: Array = KAM[kam_tur]
	var f := Vector2(sin(araba.a), cos(araba.a))
	var y0 := dunya.y(araba.p)
	kam.fov = (66.0 if size_dik() else 56.0) + minf(12.0, absf(araba.hiz) * 0.35)
	if kam_tur == 2:
		var q := araba.p + f * 0.35
		kam.position = Vector3(q.x, y0 + 1.42, q.y); var h := araba.p + f * 20.0; kam.look_at(Vector3(h.x, y0 + 0.9 + 20.0 * dunya.egim(araba.p).dot(f), h.y)); return
	kam_a = lerp_angle(kam_a, araba.a, minf(1.0, dt * 4.2))
	var kf := Vector2(sin(kam_a), cos(kam_a))
	var uz: float = c[0] + absf(araba.hiz) * 0.05
	var k := 1.0
	if c[1] < 20.0:
		var b := araba.p - kf * uz
		for s: Dictionary in dunya.yakin("duvarlar", (araba.p + b) / 2.0, uz / 2.0 + 1.0):
			var x: Variant = Geometry2D.segment_intersects_segment(araba.p, b, s.a, s.b)
			if x != null: k = minf(k, araba.p.distance_to(x) / uz - 0.06)
		k = maxf(k, 0.3)
	var q := araba.p - kf * uz * k
	kam.position = Vector3(q.x, maxf(y0 - dunya.egim(araba.p).dot(f) * uz * k * 0.8 + c[1], dunya.y(q) + 1.1), q.y)
	var h := araba.p + kf * 3.0
	kam.look_at(Vector3(h.x, y0 + c[2] + dunya.egim(araba.p).dot(f) * 2.4, h.y))

func size_dik() -> bool: var s := get_viewport().get_visible_rect().size; return s.y > s.x

func _bitir() -> void:
	if arg.has("resim"): get_tree().quit()
func _resimler() -> void:
	RenderingServer.render_loop_enabled = false # deneme: beklerken çizme, hızlansın
	if arg.has("hayaletsiz"): araba.hayalet = 0.0
	if arg.has("dene"): # isik | eds: ilkinin önüne koy ve üstünden geç
		var l := []
		for k: Variant in dunya.karolar.values():
			if k != null: l.append_array(k.isik if arg.dene == "isik" else k.eds)
		print(arg.dene, " sayısı ", l.size())
		if l.is_empty(): get_tree().quit(); return
		l.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.p.distance_to(araba.p) < y.p.distance_to(araba.p))
		var z: Dictionary = l[0]
		var sag := Vector2(-z.yon.y, z.yon.x)
		araba.koy(z.p - z.yon * 26.0 + sag * z.en * 0.22, atan2(z.yon.x, z.yon.y)); kam_a = araba.a
		if arg.has("hiz"):
			if arg.dene == "isik": while not Trafik.kirmizi(z, hava.simdi() + 1.0): await get_tree().process_frame
			trafik.ihlal.connect(func(n: String, c: int, ag: bool) -> void: print("İHLAL ", n, " ", c, " ", ag, " kredi=", gorev.kredi))
			araba._v = z.yon * arg.hiz.to_float() / 3.6
	if arg.has("meslek") or arg.has("suclu"): await get_tree().create_timer(2.0).timeout
	if arg.has("git"): # x,z,açı: yerel metre
		var q: PackedStringArray = arg.git.split(","); araba.koy(Vector2(q[0].to_float(), q[1].to_float()), deg_to_rad(q[2].to_float())); kam_a = araba.a
	if arg.has("hedef"):
		var h: PackedStringArray = arg.hedef.split(","); await rota.kur(araba.p, Vector2(h[0].to_float(), h[1].to_float()), h[2]); print("rota ", rota.yol.size(), " ", rota.siradaki)
	if arg.has("panel"): ui.hide(); gorev.ac(dunya.c.ll(araba.p))
	if arg.has("meslek"):
		if arg.meslek == "kargo": await gorev.ac(dunya.c.ll(araba.p)); gorev.kargo(gorev._oneri[0])
		else: gorev._polis()
	if arg.has("suclu"): trafik.ihlal.emit("Deneme", 60, true)
	if arg.has("kam"): kam_tur = arg.kam.to_int()
	await get_tree().create_timer(arg.get("bekle", "3").to_float()).timeout
	if DisplayServer.get_name() == "headless": print("iş ", gorev.rol, " kredi ", gorev.kredi, " aranma ", gorev.aranma, " ileti ", ui.ileti, " yer ", araba.p, " canli ", canli.liste().size()); get_tree().quit(); return
	RenderingServer.render_loop_enabled = true
	if arg.has("meslek") or arg.has("suclu"): print("iş ", gorev.rol, " kredi ", gorev.kredi, " satır ", gorev.satir(), " ileti ", ui.ileti)
	for k in 5: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(arg.resim)
	print("resim ", araba.p, " ", ui.sokak, " canli=", canli.liste().size(), " fps=", Engine.get_frames_per_second(), " ucgen=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " cagri=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	get_tree().quit()
