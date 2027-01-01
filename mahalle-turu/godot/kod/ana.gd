extends Node3D
# Oyun akışı. Deneme için: godot -- --yer=41.1262,37.2854,Ünye --saat=12 --hava=yagmur --resim=/tmp/a.png
var bot: Oynayan # yalnız denemede
var dunya := Dunya.new()
var araba: Araba
var canli: Canli
var hava := Hava.new()
var ui := Arayuz.new()
var rota: Rota
var ses: Ses
var _adim := 0
var gorev := Gorev.new()
var trafik: Trafik
var menu := Menu.new()
var magaza := Magaza.new()
var reklam := Reklam.new()
var garaj := Garaj.new()
var sirala := Sirala.new()
var hayat := Hayat.new()
var tarih := Tarih.new()
var profil := Profil.new()
var yakitci := Yakitci.new()
var hikaye := Hikaye.new()
var yaya: Yaya
var kalabalik: Kalabalik
var giris := Giris.new()
var kediler: Kediler
var yayan := true
var araba_var: bool = Kayit.al("araba_var", false)
var kam_e := 0.24 # yürürken kamera eğimi
var _kay := 0.0
var _garaj_a := 0.0
var _yan := 0.0
var duraklat := Duraklat.new()
func ben() -> Vector2: return yaya.p if yayan else araba.p
func bena() -> float: return yaya.a if yayan else araba.a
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
	get_window().size_changed.connect(_olcek); _olcek()
	Malzeme.hazirla()
	dunya.sunucu = arg.get("sunucu", ProjectSettings.get_setting("mahalle/sunucu", "") if not OS.has_feature("editor") else "http://localhost:8099")
	araba = Araba.new(dunya); canli = Canli.new(dunya); rota = Rota.new(dunya); ses = Ses.new(dunya); trafik = Trafik.new(dunya); ui.trafik = trafik
	for n: Node in [dunya, hava, araba, canli, rota, ses, kam]: add_child(n)
	var k := CanvasLayer.new(); add_child(k); ui.d = dunya; ui.ar = araba; ui.canli = canli; ui.rota = rota; k.add_child(ui); ui.dugme.connect(_dugme)
	gorev.d = dunya; gorev.canli = canli; gorev.rota = rota; ui.gorev = gorev; k.add_child(gorev); gorev.soyle.connect(soyle); gorev.kapandi.connect(func() -> void: ui.show())
	trafik.uyari.connect(soyle); trafik.duzgun.connect(hayat.parketti)
	trafik.ihlal.connect(func(ne: String, c: int, agir: bool) -> void:
		if gorev.ceza(ne, c, agir): ui.flas = 0.4; ses.deklansor())
	Kayit.yaz("acilis", int(Kayit.al("acilis", 0)) + 1); reklam.magaza = magaza
	add_child(magaza); add_child(reklam); magaza.ileti.connect(soyle); ui.yakit = Kayit.al("yakit", 1.0)
	garaj.ar = araba; garaj.gorev = gorev; garaj.magaza = magaza; k.add_child(garaj); garaj.kapandi.connect(func() -> void: ui.show()); garaj.kur()
	garaj.degisti.connect(func() -> void: canli.gorunum("#" + araba.boya.albedo_color.to_html(false), araba.arac))
	hayat.d = dunya; hayat.gorev = gorev; hayat.rota = rota; hayat.reklam = reklam; k.add_child(tarih); k.add_child(hayat); hayat.kur_kat(k); hayat.soyle.connect(soyle); hayat.kapandi.connect(func() -> void: ui.show()); gorev.gunluk.connect(hayat.ac); gorev.yer_bul = hayat.yakin; gorev.profil.connect(profil.ac)
	canli.mesaj.connect(func(m: Dictionary) -> void:
		if m.t != "yardim-geldi": return
		if m.ne == "yakit": ui.yakit = 1.0; Kayit.yaz("yakit", 1.0)
		else: km = 0.0; Kayit.yaz("km", 0.0)
		soyle("%s yetişti, %s" % [m.kim, "depon doldu" if m.ne == "yakit" else "bakım tamam"]))
	yaya = Yaya.new(dunya); kalabalik = Kalabalik.new(dunya); add_child(yaya); add_child(kalabalik); kediler = Kediler.new(dunya); add_child(kediler); yaya.giydir(Kayit.al("oyuncu", 0) == 1); ui.hik = hikaye; hikaye.d = dunya; araba.visible = araba_var
	k.add_child(hikaye); hikaye.soyle.connect(soyle); hikaye.odul.connect(hayat.kazan); hikaye.araba_verildi.connect(_araba_al)
	hikaye.konusma_basladi.connect(func() -> void: ui.sifirla(); ui.hide()); hikaye.konusma_bitti.connect(func() -> void: ui.show())
	hikaye.ortam.connect(_ortam)
	hikaye.yol_iste.connect(func(p: Vector2, ad: String) -> void:
		if gorev.rol != "" or p == Vector2.INF: return
		_arabaya = yayan and araba_var and not hikaye.bitti() and hikaye.su_an().get("araba", false)
		rota.kur(ben(), dunya.c.ll(araba.p if _arabaya else p), "Araban" if _arabaya else ad, false))
	sirala.canli = canli; k.add_child(sirala); sirala.kapandi.connect(func() -> void: ui.show())
	sirala.degisti.connect(func() -> void: canli.gorunum("#" + araba.boya.albedo_color.to_html(false), araba.arac))
	yakitci.magaza = magaza; yakitci.reklam = reklam; yakitci.canli = canli; k.add_child(yakitci); yakitci.kapandi.connect(func() -> void: ui.show()); yakitci.secildi.connect(_yakit)
	k.add_child(profil); profil.bitti.connect(func() -> void:
		yaya.giydir(profil.oyuncu == 1)
		canli.gorunum("#" + araba.boya.albedo_color.to_html(false), araba.arac)
		if dunya.c: ui.show())
	var kalite := Kalite.new(); kalite.gunes = hava.gunes; kalite.oynuyor = func() -> bool: return ui.visible and dunya.c != null and not dunya._kuran and (not arg.has("resim") or arg.has("kdene"))
	if arg.has("kalite"): kalite.no = arg.kalite.to_int()
	add_child(kalite)
	duraklat.hikaye = hikaye; duraklat.magaza = magaza; duraklat.reklam = reklam; duraklat.kalite = kalite; Duraklat.ses_uygula()
	hikaye.gorev_bitti.connect(func(n: int) -> void:
		if reklam.odul_var(): ui.katla = n; ui.katla_t = 15.0)
	k.add_child(duraklat); duraklat.kapandi.connect(func() -> void: ui.show()); duraklat.secildi.connect(_duraktan)
	menu.d = dunya; k.add_child(menu); menu.hide(); menu.basla.connect(git)
	menu.hedef.connect(func(a: float, b: float, s: String) -> void: ui.show(); rota.kur(ben(), Vector2(a, b), s))
	menu.kapandi.connect(func() -> void: ui.visible = dunya.c != null)
	rota.vardi.connect(func() -> void:
		if gorev.rol == "hayat": hayat.vardi()
		elif not gorev.isteydi: soyle("Hedefe vardın")); rota.hata.connect(func(t: String) -> void: gorev.birak(); soyle(t))
	kam.current = true; kam.far = 900; kam.near = 0.15
	if dunya.sunucu and arg.has("canli"): canli.baglan() # oyun tek kişilik
	if not arg.has("yer") and not arg.has("resim") or arg.has("menu") or arg.has("giris"):
		ui.hide()
		k.add_child(giris); k.move_child(menu, -1); await reklam.giris()
		var son: Variant = Kayit.al("konum", null)
		var eski: bool = son is Array and not arg.has("menu")
		if eski and Kayit.al("tanitim", false) and not arg.has("giris"): git(son[0], son[1], "Ünye"); return
		if arg.has("menu"): menu.ac(false); _menu_dene(); return
		giris.basla.connect(_basla.bind(son if eski else null))
		giris.sokak.connect(func() -> void: menu.ac(false)); giris.kaynak.connect(func() -> void: menu.kaynak_ac(giris)); giris.hazir(eski)
		if arg.has("giris"): await get_tree().create_timer(2.0).timeout; get_viewport().get_texture().get_image().save_png(arg.resim); print("resim giris"); get_tree().quit()
		return
	var y: PackedStringArray = arg.get("yer", "41.1262,37.2854,Ünye").split(",")
	git(y[0].to_float(), y[1].to_float(), y[2] if y.size() > 2 else "")

func _basla(son: Variant) -> void:
	if son is Array: git(son[0], son[1], "Ünye"); return
	_profil_yaz(); git(Giris.BAS[0], Giris.BAS[1], Giris.BAS[2])
func _giristen() -> void:
	giris.bekle()
	if not Profil.secildi(): _profil_yaz()
func _profil_yaz() -> void:
	profil.oyuncu = giris.oyuncu; profil._tamam()
func git(la: float, lo: float, ad: String) -> void:
	if giris.visible and giris.is_inside_tree(): _giristen()
	nokta = Vector2(la, lo); ui.show(); gorev.birak(); rota.iptal(); ui.yukleniyor = true; ui.yer = ad if dunya.sunucu else "Ünye"; canli.cik()
	dunya.sifirla(Cografya.new(la, lo))
	_hava_al()
	var p := dunya.c.xz(la, lo)
	var t0 := Time.get_ticks_msec()
	if not await dunya.iste(Dunya.hucre(p)): print("HATA karo inmedi"); _olmadi("Harita indirilemedi. Bağlantını kontrol edip yeniden dene."); return
	print("karo hazir ms ", Time.get_ticks_msec() - t0)
	var l := dunya.yerler(p)
	if l.is_empty(): l = dunya.yerler(p, 600.0)
	if l.is_empty(): print("HATA yol yok"); _olmadi("Burada sürülecek yol yok. Başka bir yer seç."); return
	var i := await canli.gir("#" + araba.boya.albedo_color.to_html(false), araba.arac, l)
	trafik.sifirla(); araba.koy(l[i][0], l[i][1]); araba.hayalet = 0.0; kam_a = araba.a; kalabalik.temizle(); kediler.temizle()
	yayan = true; ui.yaya = true; yaya.visible = true; yaya.koy(Yaya.kenar(dunya, p), araba.a); araba.iceriden(false)
	if ad == Giris.BAS[2]: # meydanın ortası, yüzü tarihi çınara dönük
		var m := hikaye._acik(p); var cn := dunya.c.xz(Unye.CINAR[0], Unye.CINAR[1]) - m; yaya.koy(m, atan2(cn.x, cn.y)); kam_a = yaya.a
	if arg.has("arabada"): araba_var = true; araba.visible = true; _bin()
	hava.guncelle(0, la, lo, araba.position, true)
	farlar = hava.gece > 0.3
	if giris.visible and giris.is_inside_tree() and not Kayit.al("tanitim", false): # şehir hazır; açılış takılmadan oynar
		var a := Acilis.new(); a.kadin = int(Kayit.al("oyuncu", 0)) == 1; menu.add_sibling(a); await a.bitti; Kayit.yaz("tanitim", true)
	giris.kapat(); ui.yukleniyor = false; ses.basla(); ui.kanal = ses.ad();
	if not arg.has("hikayesiz"): hikaye.nerede = ben(); hikaye.baslat()
	if arg.has("resim"): _resimler()

func _olcek() -> void: # dik ekranda düğmeler küçülmesin
	var w := get_window(); var t := Vector2i(720, 1280) if w.size.y > w.size.x else Vector2i(1280, 720)
	if w.content_scale_size != t: w.content_scale_size = t
	if OS.get_name() in ["Android", "iOS"]: # çentik ve yuvarlak köşe payı
		var g := DisplayServer.get_display_safe_area(); var e := DisplayServer.screen_get_size(); var o := ui.get_viewport_rect().size.x / maxf(1.0, w.size.x) if ui.is_inside_tree() else 1.0
		ui.offset_left = maxi(0, g.position.x) * o; ui.offset_right = -maxi(0, e.x - g.end.x) * o; ui.offset_top = maxi(0, g.position.y) * o if w.size.y > w.size.x else 0.0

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
	if ad == "eylem":
		if hikaye.eylem(): hikaye.konus()
		elif ui.eylem == "Bin": _bin()
	if ad == "in":
		if absf(araba.hiz) > 1.2: soyle("Önce dur, sonra in")
		else: _in()
	if ad == "dolmus": _dolmus()
	if ad == "getir": _getir()
	if ad == "bakis": kam_tur = (kam_tur + 1) % KAM.size()
	if ad == "menu": ui.sifirla(); ui.hide(); duraklat.araba_var = araba_var; duraklat.ac()
	if ad == "kurtar": _yola_don()
	if ad == "birak" and gorev.rol: ad = "gorev"
	if ad == "katla" and ui.katla_t > 0.0:
		var n := ui.katla; ui.katla_t = 0.0
		if await reklam.odullu(): hayat.kazan(n); soyle("+%d kredi daha" % n)
		else: soyle("Şu an reklam yok. Birazdan yeniden dene.")
	if ad == "far": farlar = not farlar
	if ad == "radyo": soyle("Radyo: " + ses.sonraki()); ui.kanal = ses.ad()
	if ad == "nereye":
		if rota.hedef != Vector2.INF:
			if gorev.rol in ["kargo", "hayat", "alis"]: gorev.birak()
			hikaye_sus = 25.0; rota.iptal(); return
		menu.konum = dunya.c.ll(ben()); ui.hide(); menu.ac(true)
	if ad == "gorev":
		if gorev.rol in ["kargo", "hayat", "alis"]: rota.iptal()
		if gorev.rol: gorev.birak(); soyle("İş bırakıldı"); return
		ui.hide(); gorev.ac(dunya.c.ll(araba.p))
	if ad == "garaj": ui.hide(); _garaj_a = araba.a + 0.6; garaj.ac()
	if ad == "yakit": ui.hide(); yakitci.ac(ui.yakit, BAKIM - km)

var _sk_p := Vector2.INF
var _sk_t := 0.0
func _yola_don() -> void: # sıkışan arabayı yol tarifinin az ilerisine, tarif yoksa en yakın yola koy
	var q := Vector2.INF; var e := Vector2.ZERO
	for i in range(rota._i, rota.yol.size() - 1):
		var z := rota.yol[i + 1]
		if z.distance_to(araba.p) > 9.0 and z.distance_to(araba.p) < 60.0 and _acik_yer(z): q = z; e = (rota.yol[mini(i + 2, rota.yol.size() - 1)] - rota.yol[i]).normalized(); break
	if q == Vector2.INF:
		for r: float in [90.0, 400.0]:
			for l: Array in dunya.yerler(araba.p, r):
				if q == Vector2.INF and l[0].distance_to(araba.p) > 6.0 and _acik_yer(l[0]): q = l[0]; e = Vector2(sin(l[1]), cos(l[1]))
	if q == Vector2.INF: return
	araba.koy(q, atan2(e.x, e.y)); trafik.sifirla(); kam_a = araba.a; _sk_t = 0.0; ui.sikis = false
func _acik_yer(q: Vector2) -> bool: return dunya.karo(q) != null and dunya.yakin("duvarlar", q, 1.6).all(func(s: Dictionary) -> bool: return Geometry2D.get_closest_point_to_segment(q, s.a, s.b).distance_to(q) > 1.5)
func _duraktan(ne: String) -> void:
	if ne == "bastan":
		Kayit.yaz("hikaye", null); Kayit.yaz("araba_var", false); Kayit.yaz("kalici", []); Kayit.yaz("konum", null); get_tree().reload_current_scene()
	elif ne == "gizlilik": reklam.ayar_ac()
	elif ne == "geriyukle": soyle("Satın alımların mağazadan yenileniyor")
	elif ne == "gorev" and yayan: soyle("İşler arabayla yapılır. Önce arabana bin.")
	elif ne == "gorev" and not hikaye.bitti() and hikaye.sure > 0.0: soyle("Önce süreli görevi bitir")
	else: _dugme(ne)
func _notification(n: int) -> void: # Android geri tuşu
	if n != NOTIFICATION_WM_GO_BACK_REQUEST or ui.yukleniyor: return
	if duraklat.visible: duraklat.kapat()
	elif ui.visible: _dugme("menu")
func _yakit(ne: String) -> void:
	if ne == "kosul": ui.hide(); duraklat.ac(); duraklat._metin("Gizlilik ve koşullar", FileAccess.get_file_as_string("res://veri/gizlilik.txt"))
	if ne == "yonet": magaza.yonet()
	if ne == "gizlilik": reklam.ayar_ac()
	if ne == "yardim": canli.yolla({"t": "yardim", "ne": "bakim" if km >= BAKIM and ui.yakit > 0.2 else "yakit"}); soyle("Yardım çağrın gitti. Dur ve bekle, yakındaki çekici ya da tamirci gelir.")
	if ne == "istasyon": _yol_goster(dunya.istasyon(araba.p), "Benzin istasyonu", "Yakında istasyon görünmüyor. Ana yolda biraz ilerle.")
	if ne == "reklam":
		if await reklam.odullu(): ui.yakit = 1.0; soyle("Depo doldu")
		elif ui.yakit < 0.09: ui.yakit = 0.09; soyle("Şu an reklam yok. Yedek bidonla 1 kilometre gidebilirsin.") # kimse yolda kalmasın
		else: soyle("Şu an reklam yok. Birazdan yeniden dene.")
	if ne == "cekici" and magaza.abone():
		var s := dunya.istasyon(araba.p)
		var y := dunya.yol(s, 60.0) if s != Vector2.INF else {"d": INF}
		if y.d < INF: araba.koy(y.q, atan2(y.s.b.x - y.s.a.x, y.s.b.y - y.s.a.y)); trafik.sifirla(); kam_a = araba.a; soyle("Çekici seni istasyona bıraktı, depo doldu")
		else: soyle("Yakında istasyon yok, çekici bidonla doldurdu")
		ui.yakit = 1.0
	Kayit.yaz("yakit", ui.yakit)

var _gid := 0.0
const BAKIM := 100.0 # km
var km: float = Kayit.al("km", 0.0) # son bakımdan beri
func _bakim(m: float) -> void:
	var e := km; km += m / 1000.0
	if floori(e * 2.0) != floori(km * 2.0): Kayit.yaz("km", km)
	araba.bakimsiz = km >= BAKIM
	if not araba.bakimsiz: return
	var s := dunya.sanayi(araba.p)
	if s == Vector2.INF: s = dunya.istasyon(araba.p) # çevrede sanayi yoksa istasyondaki tamirci bakar
	if e < BAKIM:
		soyle("Bakım zamanı geldi, sanayiye uğra. O zamana kadar araban yavaş hızlanır.")
		if rota.hedef == Vector2.INF and not gorev.rol: _yol_goster(s, "Sanayi", "")
	if s != Vector2.INF and absf(araba.hiz) < 0.5 and (s.distance_to(araba.p) < 30.0 or dunya.yol(s, 90.0).get("q", Vector2.INF).distance_to(araba.p) < 18.0):
		km = 0.0; Kayit.yaz("km", 0.0); soyle("Bakım tamam. Araban yeni gibi.")
func _yol_goster(p: Vector2, pad: String, yok: String) -> void:
	if p == Vector2.INF:
		if yok: soyle(yok)
	else: rota.kur(araba.p, dunya.c.ll(p), pad)

func _araba_al() -> void:
	araba_var = true; Kayit.yaz("araba_var", true); _araba_yakina(); ui.yakit = maxf(ui.yakit, 0.5)
var hikaye_sus := 0.0 # oyuncu tarifi kapatınca bir süre yeniden açma
var _ort := [-1.0, ""]
func _ortam(saat: float, hv: String) -> void: # görevin kendi saati ve havası; görev bitince gerçek zamana döner
	if arg.has("saat") or arg.has("hava") and hv == "" or _ort == [saat, hv]: return
	_ort = [saat, hv]; hava.saat_kay = 0.0
	if saat >= 0.0: hava.saat_kay = (saat - fposmod(hava.simdi() + 10800.0, 86400.0) / 3600.0) * 3600.0
	hava.ayarla({"bulut": 0.3, "yagis": 0.0, "sis": 0.0, "kar": false}); hava.ayarla({"yagmur": {"bulut": 0.95, "yagis": 1.4}, "sis": {"bulut": 0.7, "sis": 0.55}}.get(hv, {}))
func _araba_yakina() -> void: # en yakın boş yol noktasına park et
	var l := dunya.yerler(yaya.p, 120.0).filter(func(s: Array) -> bool: return s[0].distance_to(yaya.p) > 4.0)
	if l: araba.koy(l[0][0], l[0][1]); araba.hayalet = 0.0
	araba.visible = true
func _getir() -> void:
	if araba.p.distance_to(yaya.p) < 25.0: soyle("Araban hemen yanında"); return
	var u := mini(10, gorev.kredi); _araba_yakina(); gorev._kazan(-u); soyle("Cemal arabanı getirdi" + (". -%d kredi" % u if u else ", \"bu seferlik benden\" dedi"))
var _arabaya := false # görev araba istiyor: yol önce arabaya
func _bin() -> void:
	yayan = false; yaya.visible = false; ui.sifirla(); ui.yaya = false; kam_a = araba.a; trafik.sifirla(); rota.yaya = false; araba.hayalet = 0.0
	if _arabaya: hikaye.yol_iste.emit(hikaye.hedef(), "Görev")
	else: _rota_yenile()
func _in() -> void:
	var sol := Vector2(cos(araba.a), -sin(araba.a)); var q := araba.p
	var bos := func(z: Vector2, r: float) -> bool: return Yaya.gecer(dunya, z) and dunya.yakin("duvarlar", z, r + 0.1).all(func(e: Dictionary) -> bool: return Geometry2D.get_closest_point_to_segment(z, e.a, e.b).distance_to(z) > r)
	for r: float in [1.3, 0.36]: # önce geniş taraf, sonra dar
		for s: float in [1.55, -1.55]:
			for o: float in [0.2, 1.6, -1.6, 2.6, -2.6]:
				var z := araba.p + sol * s + Vector2(sin(araba.a), cos(araba.a)) * o
				if q == araba.p and bos.call(z, r): q = z
	if q == araba.p: soyle("Burada kapı açılmıyor, biraz ilerle"); return
	yayan = true; yaya.visible = true; yaya.koy(q, araba.a); araba.hiz = 0.0; araba._v = Vector2.ZERO; araba.iceriden(false); araba.isik(false, false); ui.sifirla(); ui.yaya = true; rota.yaya = true; kam_a = araba.a; _rota_yenile()
func _rota_yenile() -> void: if rota.hedef != Vector2.INF: rota.kur(ben(), rota.hedef, rota.ad, not rota.sessiz)
func _komsu_hazir(q: Vector2) -> bool:
	for a in [-1, 0, 1]:
		for b in [-1, 0, 1]:
			var k := Dunya.hucre(q + Vector2(a, b) * 140.0)
			if dunya.karolar.has(k) and dunya.karolar[k] == null: return false
	return true
func _dolmus() -> void: # hedefe yakın bir yol kenarına bırakır
	var h := dunya.c.xz(rota.hedef.x, rota.hedef.y) if rota.hedef != Vector2.INF else hikaye.hedef()
	if h == Vector2.INF: return
	var u := mini(5, gorev.kredi); ui.sifirla(); ui.yukleniyor = true
	if not await dunya.iste(Dunya.hucre(h)): ui.yukleniyor = false; soyle("Dolmuş gelmedi, yeniden dene"); return
	var l := dunya.yerler(h, 130.0).filter(func(s: Array) -> bool: return s[0].distance_to(h) > 45.0)
	yaya.koy(hikaye._acik(Yaya.kenar(dunya, l[0][0] if l else h)), bena()); dunya.guncelle(yaya.p); kalabalik.temizle(); gorev._kazan(-u); ui.yukleniyor = false; _rota_yenile()
	soyle("Dolmuş: %d kredi" % u if u else "Şoför: \"Bu sefer benden olsun uşağum.\"")
var _bak_t := 0.0
var _kam_h := 0.0 # kameranın kendi dönüş hızı
var _piv := Vector3.INF # kameranın izlediği, oyuncuyu hafif gecikmeyle takip eden nokta
var _kk := 1.0 # duvara yaklaşınca kısalan kol
var _bk_a := 0.0 # sürerken yana bakış
func _bak() -> Vector2: # ekran sürükleme, radyan
	var b: Vector2 = ui.bak * 0.0042; ui.bak = Vector2.ZERO; return Vector2(-b.x if Arayuz.ters else b.x, b.y)
func _kol(k: float, dt: float) -> float: _kk = lerpf(_kk, k, minf(1.0, dt * (22.0 if k < _kk else 3.0))); return _kk
func _yuru(dt: float) -> void:
	var v := ui.yon() if ui.visible and not menu.visible else Vector2.ZERO
	var bk := _bak(); kam_a -= bk.x; kam_e = clampf(kam_e + bk.y * 0.7, -0.15, 1.1)
	_bak_t = 1.2 if bk != Vector2.ZERO else _bak_t - dt
	# ileri giderken kamera ağırdan arkaya geçer; yana adımda dönmez, oyuncu bakarken hiç karışmaz
	var hd_ := -v.x * 0.75 * clampf(v.y + 0.25, 0.0, 1.0) if _bak_t <= 0.0 else 0.0
	_kam_h = lerpf(_kam_h, hd_, minf(1.0, dt * 5.0)); kam_a += _kam_h * dt
	yaya.kalabalik = kalabalik
	if arg.has("zip"): ui.zipla = true; print("ZIP ", snappedf(yaya.h, 0.01), " ", snappedf(yaya.hiz, 0.1)) # deneme
	if ui.zipla or (Input.is_key_pressed(KEY_SPACE) and yaya.h <= 0.0): yaya.zipladi = 0.15; ui.zipla = false
	var f := Vector2(sin(kam_a), cos(kam_a)); var sag := Vector2(-f.y, f.x)
	if arg.has("sur"): v = Vector2(0, 1)
	yaya.adim(dt, bot.yuru(dt) if bot else f * v.y + sag * v.x, ui.kos or (bot != null and not (not hikaye.bitti() and hikaye.su_an().has("denge"))) or Input.is_key_pressed(KEY_SHIFT) or arg.has("kos"), araba)
	if yaya.indi: ses.ayak(5.0)
	if yaya.insan.adim != _adim: _adim = yaya.insan.adim; ses.ayak(yaya.hiz)
	ui.eylem = hikaye.eylem()
	if ui.eylem == "" and araba_var and araba.p.distance_to(yaya.p) < 3.6: ui.eylem = "Bin"
	var hd := dunya.c.xz(rota.hedef.x, rota.hedef.y) if rota.hedef != Vector2.INF else hikaye.hedef()
	ui.dolmus = "Dolmuşa bin" if hd != Vector2.INF and hd.distance_to(yaya.p) > 450.0 and hikaye.sure <= 0.0 else ""
func _yaya_kamera(dt: float) -> void:
	var y := yaya.position.y; kam.fov = lerpf(kam.fov, 68.0 if size_dik() else 58.0, minf(1.0, dt * 6.0)); kam.near = 0.1
	if not hikaye.konusma.is_empty() and hikaye.kisi_yeri() != Vector3.INF and hikaye.kisi_yeri().distance_to(yaya.position) < 6.0: # konuşma: omuz üstünden
		var k := hikaye.kisi_yeri(); var u := (k - yaya.position); u.y = 0; u = u.normalized(); var s := Vector3(-u.z, 0, u.x); yaya.a = lerp_angle(yaya.a, atan2(u.x, u.z), minf(1.0, dt * 5.0)); yaya.poz(); yaya.insan.dinliyor = true; yaya.insan.konusuyor = hikaye.konusma[hikaye._kn][0] == "deniz" and hikaye._harf < hikaye.konusma[hikaye._kn][1].length() + 12; yaya.insan.canlan(dt, 0.0)
		kam.position = yaya.position - u * 0.75 + s * 0.78 + Vector3(0, 1.66, 0); kam.look_at(k + Vector3(0, 1.40, 0) + s * 0.16); kam.fov = 52.0 if size_dik() else 36.0; return
	yaya.insan.dinliyor = false; yaya.insan.konusuyor = false
	if _piv == Vector3.INF or _piv.distance_to(yaya.position) > 4.0: _piv = yaya.position; _kk = 1.0
	_piv = _piv.lerp(yaya.position, minf(1.0, dt * 6.5)); y = _piv.y; var pv := Vector2(_piv.x, _piv.z)
	var f := Vector2(sin(kam_a), cos(kam_a)); var uz := 4.3 * cos(kam_e); var k := 1.0
	for s: Dictionary in dunya.yakin("duvarlar", yaya.p - f * uz / 2.0, uz / 2.0 + 0.5):
		var x: Variant = Geometry2D.segment_intersects_segment(yaya.p, yaya.p - f * (uz + 0.3), s.a, s.b)
		if x != null: k = minf(k, yaya.p.distance_to(x) / (uz + 0.3) - 0.08)
	k = _kol(k, dt)
	var q := pv - f * uz * maxf(k, 0.16)
	var ky := maxf(y + 1.45 + 4.3 * sin(kam_e) * maxf(k, 0.3), Yaya.zemin(dunya, q) + 0.35)
	for s: Dictionary in dunya.yakin("duvarlar", q, 2.0): # tente altında alçal
		if Geometry2D.get_closest_point_to_segment(q, s.a, s.b).distance_to(q) < 2.0: ky = minf(ky, Yaya.zemin(dunya, q) + 1.75); break
	kam.position = Vector3(q.x, ky, q.y); kam.look_at(Vector3(pv.x, y + 1.42, pv.y) + Vector3(f.x, 0, f.y) * 0.5)
	var kenarda: bool = hikaye.mini.visible or (not hikaye.bitti() and hikaye.su_an().get("t", "") == "foto" and hikaye.hedef() != Vector2.INF and hikaye.hedef().distance_to(yaya.p) < 26.0)
	_yan = lerpf(_yan, 0.95 * k if kenarda else 0.0, minf(1.0, dt * 4.0)); kam.position += kam.basis.x * _yan # çerçevenin ortası açık kalsın

func soyle(s: String) -> void: ui.ileti = s; ui.ileti_t = 5.0
func _olmadi(s: String) -> void:
	_bitir(); ui.hide(); giris.hide(); menu.ac(false); menu.geri.hide(); menu.not_.text = s
func _menu_dene() -> void:
	while not menu.harita.hazir: await get_tree().process_frame
	if arg.menu: menu.kutu.text = arg.menu; menu._yazildi(arg.menu)
	await get_tree().create_timer(arg.get("bekle", "3").to_float()).timeout
	get_viewport().get_texture().get_image().save_png(arg.resim); print("resim menu ", menu.liste.get_children().map(func(b: Button) -> String: return b.text), " ", menu.not_.text); get_tree().quit()

func _process(dt: float) -> void:
	dt = minf(dt, 0.05); _t += dt; _tik += dt; ui.ileti_t -= dt; ui.katla_t -= dt; ui.queue_redraw()
	Karo.dilim = 45000 if ui.yukleniyor else (18000 if dunya.eksik(ben(), 70.0) else 6000)
	if bot and not bot.hazir(): return
	if ui.yukleniyor: return
	var g := ui.oku()
	if arg.has("sur"): g.gaz = 1.0; g.yon = arg.sur.to_float()
	if _fg: g = _fg.duplicate()
	if bot:
		bot.her(dt)
		if not yayan: g = bot.sur(dt)
	g.tutus = 0.7 if hava.durum.yagis > 0.1 else 1.0
	if yayan: g = {"gaz": 0.0, "fren": 0.0, "yon": 0.0, "el": true, "drift": false, "korna": false, "tutus": 1.0}; _yuru(dt)
	rota.yaya = yayan; ses.yaya = yayan; ui.benp = ben(); ui.bena = bena(); ui.araba_var = araba_var
	hikaye.arabada = not yayan; hikaye.bakis = kam_a; hikaye.guncelle(dt, ben(), ui.visible and not menu.visible and gorev.rol == "")
	if not bot: kalabalik.guncelle(dt, ben(), hava.gece, araba, not yayan); kediler.guncelle(dt, ben())
	hikaye_sus -= dt
	if hikaye_sus <= 0.0 and rota.hedef == Vector2.INF and hikaye.hedef() != Vector2.INF and not (yayan and araba_var and hikaye.su_an().get("araba", false)) and gorev.rol == "" and hikaye.hedef().distance_to(ben()) > (14.0 if yayan else 60.0) and ui.visible and not rota.hesap and _t - _kay > 2.0: _kay = _t; rota.kur(ben(), dunya.c.ll(hikaye.hedef()), "Görev", false)
	var once := araba.p
	araba.bos_depo = ui.yakit <= 0.0
	if not yayan: araba.adim(dt, g, [])
	if _sk_p.distance_to(araba.p) > 2.5 or yayan: _sk_p = araba.p; _sk_t = 0.0; ui.sikis = false
	elif (g.gaz > 0.0 or g.fren > 0.0) and ui.yakit > 0.0: _sk_t += dt; ui.sikis = _sk_t > 3.5
	var e := ui.yakit; var gidilen := once.distance_to(araba.p)
	ui.yakit = maxf(0.0, ui.yakit - gidilen / 12000.0)
	if floori(e * 20.0) != floori(ui.yakit * 20.0): Kayit.yaz("yakit", ui.yakit)
	if not yayan and e > 0.2 and ui.yakit <= 0.2:
		soyle("Yakıt azalıyor, istasyona git")
		if rota.hedef == Vector2.INF and not gorev.rol: _yol_goster(dunya.istasyon(araba.p), "Benzin istasyonu", "")
	if not yayan and ui.yakit <= 0.0 and absf(araba.hiz) < 0.5 and ui.visible and not menu.visible: ui.hide(); yakitci.ac(0.0, BAKIM - km)
	_bakim(gidilen); _gid += gidilen / 1000.0
	if _gid > 0.1: hayat.say("km", _gid); _gid = 0.0
	hayat.konum = ben(); hayat.bos_ekran = ui.visible; hayat.guncelle(dt, ben(), yaya.hiz if yayan else araba.hiz, Time.get_unix_time_from_system() + 10800.0, ui.visible and not menu.visible and araba_var and not yayan and hikaye.sure <= 0.0 and not (not hikaye.bitti() and hikaye.su_an().t in ["takip", "yaris"]))
	var ist := dunya.istasyon(araba.p)
	if not yayan and ist != Vector2.INF and ist.distance_to(araba.p) < 25.0 and absf(araba.hiz) < 1.5:
		if ui.yakit < 1.0 and ui.yakit + dt * 0.22 >= 1.0: hayat.say("yakit"); soyle("Depo doldu"); Kayit.yaz("yakit", 1.0)
		ui.yakit = minf(1.0, ui.yakit + dt * 0.22)
	araba.isik((g.fren > 0.0 or g.el) and not yayan, farlar and not yayan)
	ses.guncelle(dt, araba, g, hava.durum.yagis if not hava.durum.kar else 0.0)
	gorev.konum = dunya.c.ll(ben()); ui.flas -= dt; araba.tepe.visible = gorev.rol == "polis" or (Profil.su_an() == "ambulans" and gorev.rol in ["kargo", "alis"])
	if not yayan: trafik.guncelle(dt, araba, hava.simdi())
	Malzeme.m.trafik_m.set_shader_parameter("saat", fposmod(hava.simdi(), 40.0))
	if ui.visible and not menu.visible and not yayan: trafik.park(dt, araba, g.el)
	canli.guncelle(dt, araba, farlar); rota.guncelle(dt, ben(), bena())
	var ykn := dunya.c.ll(ben()); tarih.yaya = yayan; tarih.guncelle(dt, ykn.x, ykn.y, ui.visible and not menu.visible)
	hava.guncelle(dt, nokta.x, nokta.y, kam.position); _lambalar(dt)
	if _tik > 0.25:
		_tik = 0.0; if not arg.has("hik"): dunya.guncelle(ben(), Vector2.ZERO if yayan else araba._v)
		if fmod(_t, 5.0) < 0.3 and not arg.has("resim"): Kayit.yaz("konum", [ykn.x, ykn.y])
		var y := dunya.yol(ben(), 22.0, true)
		trafik.yol_siniri(dunya.yol(araba.p, 16.0))
		ui.sokak = y.yol.ad if y.d < INF else "İsimsiz yol"
		if ui.sokak in ["", "İsimsiz yol"] and dunya.c.xz(41.1302, 37.2849).distance_to(ben()) < 75.0: ui.sokak = "Kadılar Yokuşu"
		if ui.sokak in ["", "İsimsiz yol"] and dunya.c.xz(41.1311, 37.2863).distance_to(ben()) < 60.0: ui.sokak = "Cumhuriyet Meydanı"
		var s := Time.get_datetime_dict_from_unix_time(int(hava.simdi()) + 10800) # Türkiye: UTC+3
		ui.saat = "%02d:%02d" % [s.hour, s.minute]
	_kamera(dt)
	if arg.has("yakin"): # deneme: arabaya yandan ya da arkadan yakın bak (açı derece)
		var ya := araba.a + deg_to_rad(arg.yakin.to_float()); var yo := araba.position + Vector3(sin(ya), 0.16, cos(ya)) * 5.0; kam.fov = 50; kam.look_at_from_position(yo, araba.position + Vector3(0, 0.6, 0)); ui.hide()
	if arg.has("kus"): # deneme: hedefe yukarıdan bak (x,z metre kayması, yükseklik)
		var q: PackedStringArray = arg.kus.split(",")
		var h := dunya.c.xz(nokta.x, nokta.y)
		kam.position = Vector3(h.x + q[0].to_float(), dunya.y(h) + q[2].to_float(), h.y + q[1].to_float()); kam.look_at(Vector3(h.x, dunya.y(h) + 3.0, h.y)); ui.hide()

var _lm := []
var _lt := 0.0
func _lambalar(dt: float) -> void: # gece en yakın iki sokak lambası gerçekten aydınlatır
	if _lm.is_empty():
		for i in 2: var o := OmniLight3D.new(); o.omni_range = 14.0; o.omni_attenuation = 1.1; o.light_color = Color(1.0, 0.74, 0.45); o.light_specular = 0.2; o.light_energy = 0.0; add_child(o); o.hide(); _lm.append([o, Vector3.INF])
	_lt -= dt
	if _lt < 0.0:
		_lt = 0.3; var l := []
		if hava.gece > 0.2 and Malzeme.yansima: # zayıf telefonda kapalı
			var m := Vector3(ben().x, kam.position.y, ben().y)
			for k: Vector2i in dunya.karolar:
				if dunya.karolar[k] and (Vector2(k) * 600.0 - ben()).length() < 480.0: l.append_array(dunya.karolar[k].lamba.filter(func(z: Vector3) -> bool: return z.distance_squared_to(m) < 900.0))
			l.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(m) < b.distance_squared_to(m))
		l = l.slice(0, 2)
		for z: Array in _lm:
			if z[1] in l: l.erase(z[1])
			else: z[1] = Vector3.INF
		for z: Array in _lm:
			if z[1] == Vector3.INF and l: z[1] = l.pop_front()
	for z: Array in _lm: # yeni lambaya geçerken önce söner, sonra yanar
		var o: OmniLight3D = z[0]; var ay: bool = z[1] != Vector3.INF and o.position.distance_to(z[1]) < 0.1
		o.light_energy = move_toward(o.light_energy, 3.4 * hava.gece if ay else 0.0, dt * 9.0); o.visible = o.light_energy > 0.01
		if not ay and not o.visible and z[1] != Vector3.INF: o.position = z[1]
var _kyh := Vector2(-999, 0)
func _kamera(dt: float) -> void:
	if garaj.visible: # araba solda dursun, kamera çevresinde dönsün
		_garaj_a += dt * 0.35
		var g := Vector2(sin(_garaj_a), cos(_garaj_a)); var gy := dunya.y(araba.p)
		kam.fov = 62.0 if size_dik() else 50.0; var o := araba.p + g * (8.5 if size_dik() else 5.6); var yan := Vector2(g.y, -g.x) * (0.0 if size_dik() else 1.35)
		kam.position = Vector3(o.x, maxf(gy + 1.9, dunya.y(o) + 1.0), o.y); kam.look_at(Vector3(araba.p.x + yan.x, gy + (-0.9 if size_dik() else 0.7), araba.p.y + yan.y)); return
	if yayan: _yaya_kamera(dt); return
	var bk := _bak(); _piv = Vector3.INF
	if bk.x != 0.0: _bk_a = clampf(_bk_a - bk.x, -2.6, 2.6); _bak_t = 1.4
	else: _bak_t -= dt; _bk_a = lerpf(_bk_a, 0.0, minf(1.0, dt * 3.5)) if _bak_t <= 0.0 else _bk_a
	kam.near = 0.15; var c: Array = KAM[kam_tur]; araba.iceriden(kam_tur == 2)
	var f := Vector2(sin(araba.a), cos(araba.a))
	var y0 := dunya.y(araba.p)
	kam.fov = (66.0 if size_dik() else 56.0) + minf(12.0, absf(araba.hiz) * 0.35)
	if kam_tur == 2:
		var t := araba.govde.global_transform; kam.near = 0.05; kam.fov = 78.0 if size_dik() else 64.0
		var tb := Araba.zemine(dunya, araba.p, araba.a).basis.orthonormalized().slerp(t.basis.orthonormalized(), 0.4) # baş gövdeden az sallanır
		kam.global_transform = Transform3D(tb * Basis(Vector3.UP, PI - araba._dir * 0.35 + _bk_a) * Basis(Vector3.RIGHT, -0.10), t * Araba.GOZ); return
	kam_a = lerp_angle(kam_a, araba.a + araba._sap * 0.20, minf(1.0, dt * 5.0)) # dönüşün içine bakar, geride kalmaz
	var ka := kam_a + _bk_a; var kf := Vector2(sin(ka), cos(ka))
	var uz: float = c[0] + absf(araba.hiz) * 0.05
	var k := 1.0
	if c[1] < 20.0:
		var b := araba.p - kf * uz
		for s: Dictionary in dunya.yakin("duvarlar", (araba.p + b) / 2.0, uz / 2.0 + 1.0):
			var x: Variant = Geometry2D.segment_intersects_segment(araba.p, b, s.a, s.b)
			if x != null: k = minf(k, araba.p.distance_to(x) / uz - 0.06)
		k = _kol(maxf(k, 0.3), dt)
	var q := araba.p - kf * uz * k
	var eg := dunya.egim(araba.p).dot(f); var ky := maxf(y0 - eg * uz * k * 0.8 + c[1], dunya.y(q) + 1.1); var hy: float = y0 + c[2] + eg * 2.4
	if absf(_kyh.x - ky) > 5.0: _kyh = Vector2(ky, hy)
	_kyh = _kyh.lerp(Vector2(ky, hy), minf(1.0, dt * 7.0)) # yol pürüzü kameraya geçmesin
	kam.position = Vector3(q.x, _kyh.x, q.y)
	var h := araba.p + kf * 3.0
	kam.look_at(Vector3(h.x, _kyh.y, h.y))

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
	if arg.has("durdur"):
		process_mode = PROCESS_MODE_ALWAYS; _dugme("menu")
		if arg.durdur == "ayar": duraklat._ayar()
	if arg.has("garaj"): _dugme("garaj"); garaj._bak_arac = arg.garaj.to_int(); garaj._bak_renk = arg.get("renk", "0").to_int(); garaj._ciz(); _garaj_a = araba.a + arg.get("don", "0.7").to_float()
	if arg.has("sira"): await get_tree().create_timer(1.5).timeout; _dugme("sira")
	if arg.has("yakit"): _dugme("yakit")
	if arg.has("panel"): ui.hide(); gorev.ac(dunya.c.ll(araba.p))
	if arg.has("meslek"):
		if arg.meslek == "kargo": await gorev.ac(dunya.c.ll(araba.p)); gorev.kargo(gorev._oneri[0])
		else: gorev._polis()
	if arg.has("suclu"): trafik.ihlal.emit("Deneme", 60, true)
	if arg.has("kam"): kam_tur = arg.kam.to_int()
	await get_tree().create_timer(arg.get("bekle", "3").to_float()).timeout
	if arg.has("sok"): print("sokak ", Yerel.sokak(dunya, arg.sok, araba.p)); print("isler ", Yerel.isler(dunya, araba.p)); print("rota ", rota.kalan, " ", rota.yol.size(), " ", rota.donus)
	if arg.has("hayat"): ui.hide(); hayat.ac()
	if arg.has("profil"): ui.hide(); profil.oyuncu = arg.profil.to_int(); profil.meslek = arg.get("is", "taksici"); profil.ac()
	if arg.has("idene"):
		Kayit.yaz("meslek", arg.idene); hayat.konum = araba.p; await gorev.ac(dunya.c.ll(araba.p)); print("yak öneri ", gorev._oneri)
		gorev._alis(gorev._oneri[0]); await get_tree().create_timer(1.0).timeout; print("yak alış ", gorev.satir(), " kalan ", rota.kalan)
		araba.p = dunya.yol(gorev.is_.ugra[0][0], 90.0).q; await get_tree().create_timer(2.0).timeout
		for _n in 5:
			if gorev.rol != "alis": break
			araba.p = dunya.yol(gorev.is_.ugra[0][0], 90.0).q; await get_tree().create_timer(2.0).timeout
		print("yak yolda ", gorev.rol, " ", gorev.satir(), " | ", ui.ileti, " kalan ", rota.kalan)
		araba.p = dunya.yol(dunya.c.xz(gorev.is_.la, gorev.is_.lo), 90.0).q; await get_tree().create_timer(2.0).timeout; print("yak bitti rol=", gorev.rol, " ", ui.ileti, " kredi ", gorev.kredi)
	if arg.has("sor"): ui.hide(); hayat.sor(arg.sor)
	if arg.has("denet"): # bütün görev hedefleri basılabilir ve yürünebilir mi
		var par: PackedStringArray = arg.denet.split(","); var hk := hikaye; hk.set_process(false)
		for g in range(par[0].to_int(), mini(par[1].to_int(), HikayeVeri.GOREV.size())):
			hk.no = g; print("denet . ", g)
			for ad: Dictionary in HikayeVeri.GOREV[g].adim:
				if not ad.has("y") or ad.t in ["takip"]: continue
				hk.adim = HikayeVeri.GOREV[g].adim.find(ad); hk._rakip_sil(); hk._ham = ad.y if ad.t in ["topla", "yaris", "gizli"] else [ad.y]
				for v: Array in hk._ham:
					var q := dunya.c.xz(v[-2], v[-1]); yaya.koy(q, 0.0); dunya.guncelle(q); await dunya.iste(Dunya.hucre(q))
					while not _komsu_hazir(q): await get_tree().process_frame
				hk.nerede = dunya.c.xz(hk._ham[0][-2], hk._ham[0][-1]); hk.hedefler = []; hk._coz()
				for i in hk.hedefler.size():
					var q: Vector2 = hk.hedefler[i][0]; var ham := dunya.c.xz(hk._ham[i][-2], hk._ham[i][-1]); var l := dunya.yerler(q, 130.0).filter(func(s: Array) -> bool: return s[0].distance_to(q) > 35.0)
					var b := Yaya.kenar(dunya, l[0][0]) if l else q; var r := await Patika.bul(dunya, b, q)
					if not Yaya.gecer(dunya, q) or q.distance_to(ham) > 45.0 or not r.tam or not Yaya.gecer(dunya, b): print("denet %d.%d %s hedef %s kayma %d m basılır %s yürünür %s başlangıç %s" % [g, hk.adim, ad.t, dunya.c.ll(q), q.distance_to(ham), Yaya.gecer(dunya, q), r.tam, Yaya.gecer(dunya, b)])
		if arg.has("nokta"):
			var nk: PackedFloat64Array = arg.nokta.split_floats(","); var q := dunya.c.xz(nk[0], nk[1]); var hh := dunya.c.xz(nk[2], nk[3])
			for z: Vector2 in [hh, q]: yaya.koy(z, 0.0); dunya.guncelle(z); await dunya.iste(Dunya.hucre(z)); await get_tree().create_timer(1.0).timeout
			while not _komsu_hazir(q) or not _komsu_hazir(hh): await get_tree().process_frame
			for z: Array in [[q, hh], [hh, q]]: var w := await Patika.bul(dunya, z[0], z[1]); print("denet nokta ", Yaya.gecer(dunya, z[0]), " ", w.say, " ", w.tam, " ", Array(w.yol).map(func(v: Vector2) -> Vector2: return dunya.c.ll(v)))
		if arg.has("izgara"):
			var nk: PackedFloat64Array = arg.izgara.split_floats(","); var o := dunya.c.xz(nk[0], nk[1]); yaya.koy(o, 0.0); dunya.guncelle(o); await dunya.iste(Dunya.hucre(o))
			while not _komsu_hazir(o): await get_tree().process_frame
			var g := {Vector2i.ZERO: true}; var sr := [Vector2i.ZERO]
			while sr:
				var c: Vector2i = sr.pop_back()
				for y: Vector2i in Patika.YON:
					var k := c + y
					if absi(k.x) > 75 or absi(k.y) > 45 or g.has(k) or not Patika._gecit(dunya, o + Vector2(c) * 2.0, o + Vector2(k) * 2.0): continue
					g[k] = true; sr.append(k)
			for y in range(-45, 46): print("iz ", "".join(range(-75, 76).map(func(x: int) -> String: return "+" if x == 0 and y == 0 else "." if g.has(Vector2i(x, y)) else "#" if not Yaya.gecer(dunya, o + Vector2(x, y) * 2.0) else "y" if dunya.yakin("yollar_i", o + Vector2(x, y) * 2.0, 3.0) else "?")))
		print("iş denet bitti")
	if arg.has("hdene"):
		for id: String in Hayat.ISLER: print("yak ", id, " ", hayat.acik_mi(id), " ", hayat._yerler(id, 3).map(func(m: Array) -> String: return "%s %d m %s" % [m[1], m[3], m[2]]))
		var hi := "ogle"; var hy: Array = hayat._yerler(hi, 1)[0]; hayat._git(hi, hy); await rota.get_tree().create_timer(1.0).timeout
		print("yak satır ", gorev.satir(), " rota ", rota.kalan); araba.p = dunya.yol(hy[0], 90.0).q; await get_tree().create_timer(2.0).timeout
		print("yak varış ", ui.ileti, " rol=", gorev.rol, " kredi ", gorev.kredi, " puan ", hayat.puan, " gün ", hayat.gun)
		gorev._teslim(100, 25); print("yak katla ", hayat._kat.visible, " ", hayat._kat_d.text, " sv ", hayat.seviye(hayat.puan)); await hayat._katla(); print("yak son kredi ", gorev.kredi, " gün ", hayat.gun, " ", ui.ileti)
		print("yak seviye ", [0, 199, 200, 599, 600, 1200].map(func(q: int) -> int: return Hayat.seviye(q)))
	if arg.has("cikar"): print("yak haritadaki eczane=", dunya.karolar.values().filter(func(k: Variant) -> bool: return k != null).map(func(k: Karo) -> int: return k.mekan.filter(func(m: Array) -> bool: return m[1] == "Eczane").size()))
	if arg.has("rotadene"):
		var top := 0; var bos := 0; var uz := 0; var t0 := Time.get_ticks_msec()
		for k: Karo in dunya.karolar.values():
			if not k: continue
			for m: Array in k.mekan:
				if top >= 300: break
				top += 1; var r := Yerel.rota(dunya, araba.p, m[0])
				if r.is_empty(): bos += 1
				elif dunya.c.xz(r.yol[-1][0], r.yol[-1][1]).distance_to(m[0]) > 90.0: uz += 1
		print("yak rota denemesi: ", top, " yer, yolsuz ", bos, ", yol 90 m'den uzakta bitiyor ", uz, ", ms/rota ", (Time.get_ticks_msec() - t0) / maxi(top, 1))
	if arg.has("park"):
		var ot := dunya.otopark(araba.p); print("yak otopark ", ot, " uzaklık ", ot[0].distance_to(araba.p)); araba.hiz = 0.0; araba.p = ot[0]
		for _n in 4: trafik.park(1.0, araba, true)
		print("yak düzgün: ", ui.ileti, " kredi ", gorev.kredi); trafik.park(1.0, araba, false)
		for _n in 4: trafik.park(1.0, araba, true)
		print("yak ikinci kez kredi ", gorev.kredi); trafik.park(1.0, araba, false)
		for k: Karo in dunya.karolar.values():
			if not k: continue
			for yo: Dictionary in k.yollar:
				if yo.tur in ["primary", "secondary"]: araba.p = yo.p[yo.p.size() / 2]
		for _n in 3: trafik.park(1.0, araba, true)
		print("yak uyarı: ", ui.ileti)
		for _n in 20: trafik.park(1.0, araba, true)
		print("yak ceza: ", ui.ileti, " kredi ", gorev.kredi)
		for id: String in ["ilac", "ekmek", "cay"]:
			var iy: Array = hayat._yerler(id, 1); if iy.is_empty(): continue
			hayat._git(id, iy[0]); await get_tree().create_timer(0.5).timeout; araba.p = dunya.yol(iy[0][0], 90.0).q; await get_tree().create_timer(1.5).timeout
			print("yak ", id, " ", iy[0][1], " -> ", ui.ileti, " komşu açık ", hayat._kom.visible, " ", hayat._kom_y.text, " kredi ", gorev.kredi)
			if hayat._kom.visible: hayat._komsuya(); await get_tree().create_timer(0.5).timeout; araba.p = dunya.yol(hayat._son_yer, 90.0).q; await get_tree().create_timer(1.5).timeout; print("yak komşu sonrası ", ui.ileti, " kredi ", gorev.kredi, " ", hayat._kom.visible)
	if arg.has("hik"): # deneme: hikâyenin bir adımı, kişinin yanında
		var q: PackedStringArray = arg.hik.split(","); hikaye.no = q[0].to_int(); hikaye.adim = q[1].to_int(); hikaye.nerede = ben(); hikaye.konusma = []; hikaye._ac(); hikaye._bas_t = 0.0
		if dunya.karo(hikaye.hedef()) == null: await _dolmus()
		hikaye._coz(); var h := hikaye.hedef(); var yk := Yaya.kenar(dunya, h + Vector2(q[2].to_float(), q[3].to_float())); yaya.koy(yk, atan2(h.x - yk.x, h.y - yk.y)); kam_a = yaya.a + arg.get("don", "0").to_float(); hikaye.nerede = yk; hikaye.guncelle(0.01, yk, false)
		if arg.has("konus"): yaya.koy(h + (yk - h).normalized() * 1.7, yaya.a); hikaye.nerede = yaya.p; hikaye.konus(); hikaye._kn = arg.konus.to_int(); hikaye._harf = 99.0
		dunya.set_process(false)
		for _n in 40: if kalabalik.l.size() < 14: kalabalik._dogur(yaya.p, _n < 30)
		print("yak kalabalık ", kalabalik.l.size(), " yol ", dunya.yakin("yollar_i", yaya.p, 75.0).size())
		for o: Dictionary in kalabalik.l: o.n._hiz = o.v; o.n.canlan(randf(), o.v)
	if arg.has("model"): araba.giydir(arg.model.to_int(), Color(arg.get("renk", "#b01217"))) # deneme
	if arg.has("kumanda"): # deneme: sağa basınca ne oluyor?
		var ek := func() -> float: return kam.unproject_position(Vector3(ben().x, kam.position.y - 0.5, ben().y)).x - get_viewport().get_visible_rect().size.x / 2.0
		for y: Array in [["düz sağ", Vector2(1, 0)], ["ileri sağ", Vector2(0.7, -0.7)], ["sol", Vector2(-1, 0)]]:
			kam_a = 0.3; _bak_t = 0.0; ui.joy = Vector2.ZERO; await get_tree().create_timer(0.6).timeout
			var k0 := kam_a; var p0 := ben(); ui.joy = y[1]; await get_tree().create_timer(0.35).timeout; var e1: float = ek.call(); await get_tree().create_timer(0.65).timeout
			print("KUM yürü ", y[0], ": ekranda ", roundi(e1), " px, gidilen sağa ", snappedf((ben() - p0).dot(Vector2(-cos(k0), sin(k0))), 0.1), " m, kamera ", snappedf(rad_to_deg(k0 - kam_a), 0.1), " derece sağa")
		ui.joy = Vector2.ZERO; araba_var = true; var yl := dunya.yol(ben(), 300.0); araba.koy(yl.q, atan2(yl.s.b.x - yl.s.a.x, yl.s.b.y - yl.s.a.y)); _bin(); var ay := araba.a
		for y: Array in [["sağ", 1.0], ["az sağ", 0.4], ["sol", -1.0]]:
			araba.koy(yl.q, ay); araba._v = Vector2(sin(araba.a), cos(araba.a)) * 10.0; kam_a = araba.a; await get_tree().create_timer(0.3).timeout
			var a0 := araba.a; var t0 := Time.get_ticks_msec(); var sap := 0.0
			while Time.get_ticks_msec() - t0 < 900: ui.deneme_yon = y[1]; await get_tree().process_frame; sap = maxf(sap, absf(angle_difference(kam_a, araba.a)))
			print("KUM sür ", y[0], ": araba ", snappedf(rad_to_deg(a0 - araba.a), 0.1), " derece sağa, kamera en çok ", snappedf(rad_to_deg(sap), 0.1), " derece geride, vites ", araba.vites + 1); ui.deneme_yon = 0.0
	if arg.has("fizik"): await _fizik_dene(); print("iş fizik")
	if arg.has("kedi"): # deneme: kediye yakından bak
		for k in 3:
			var ke := Kediler.yap(k); var kq := ben() + Vector2(0.55 * k, 0.9); ke.position = Vector3(kq.x, Yaya.zemin(dunya, kq), kq.y); ke.rotation.y = 0.6 - 0.5 * k; add_child(ke)
		var sy := Yigin.new(); Unye.semaver(sy, Vector3.ZERO, Vector3.RIGHT, Vector3.BACK); var sm := MeshInstance3D.new(); sm.mesh = ArrayMesh.new(); sy.ekle(sm.mesh, Malzeme.m.bakir); var sq := ben() + Vector2(0.85, 1.35); sm.position = Vector3(sq.x, Yaya.zemin(dunya, sq), sq.y); add_child(sm)
		var ks := Camera3D.new(); add_child(ks); var km := ben() + Vector2(0.55, 0.9); ks.fov = 45; ks.look_at_from_position(Vector3(km.x, Yaya.zemin(dunya, km) + 0.45, km.y + 1.5), Vector3(km.x, Yaya.zemin(dunya, km) + 0.2, km.y)); ks.current = true; ui.hide()
	if arg.has("oyna"):
		if hikaye.hedef() != Vector2.INF and hikaye.hedef().distance_to(ben()) > 150.0: await _dolmus()
		if araba_var and yayan: _araba_yakina()
		bot = Oynayan.new(self); bot.dur = hikaye.no + arg.oyna.to_int()
	while arg.has("oyna"): await get_tree().create_timer(60.0).timeout
	if arg.has("bolum"): # hikâyeyi baştan sona oynat: her hedefe ışınlan, konuş
		var say := 0; var eski := ""
		while not hikaye.bitti() and say < 30000:
			say += 1; await get_tree().process_frame
			hikaye.oto = true
			if hikaye.mini.visible: continue
			if not hikaye.konusma.is_empty(): hikaye._harf = 999.0; hikaye.gec(); continue
			if hikaye.hedefler.is_empty(): continue
			var h := hikaye.hedef(); var s: Dictionary = hikaye.su_an()
			if "%d.%d" % [hikaye.no, hikaye.adim] != eski: eski = "%d.%d" % [hikaye.no, hikaye.adim]; print("yak ", eski, " ", hikaye.satir(), " kredi ", gorev.kredi, " araba ", araba_var)
			if dunya.karo(h) == null: await _dolmus(); continue
			if s.t == "takip": hikaye._rs += 5.0
			if s.t in ["takip", "yaris"] and not yayan: araba.koy((h if s.t == "yaris" else h + Vector2(25, 0)), 0.0); await get_tree().create_timer(0.02).timeout
			if s.t in ["takip", "yaris"]:
				if say % 60 == 0: print("yak rakip ", hikaye._rakip != null, " ", hikaye._rs, "/", hikaye._rb, " risk ", hikaye._risk, " hedefe ", h.distance_to(ben()), " ", hikaye.satir(), " ", ui.ileti, " ui ", ui.visible, " rol ", gorev.rol, " yayan ", yayan)
				if not yayan: continue
			if not hikaye._kesin:
				hikaye._coz()
				if not s.t in ["takip", "yaris"] and not s.has("sirali"): continue
			if s.t == "foto": kam_a = atan2(h.x - ben().x, h.y - ben().y)
			if s.t == "gizli": hikaye._gor = -1.0
			if s.get("araba", false):
				if yayan: yaya.koy(araba.p + Vector2(cos(araba.a), -sin(araba.a)) * 1.6, 0.0); await get_tree().process_frame; print("yak düğme ", ui.eylem); _bin()
				if s.t in ["takip", "yaris"]: continue
				araba.koy(h, 0.0); continue
			if not yayan: _in(); print("yak indi ", yayan, " ", yaya.p.distance_to(araba.p)); continue
			yaya.koy(h + Vector2(0.8, 0), 0.0)
			if not Yaya.gecer(dunya, h): print("HATA hedef kapalı yerde ", eski, " ", h)
			if hikaye.eylem(): hikaye.konus()
		print("yak kalıcı ", Kayit.al("kalici", []))
		print("yak bölüm bitti ", hikaye.bitti(), " kredi ", gorev.kredi, " kare ", say)
	if arg.has("bakim"):
		km = BAKIM; _bakim(0.0); var bs := dunya.sanayi(araba.p); print("yak bakim: sanayi ", bs, " istasyon ", dunya.istasyon(araba.p), " bakımsız ", araba.bakimsiz)
		if bs == Vector2.INF: bs = dunya.istasyon(araba.p)
		araba.p = dunya.yol(bs, 90.0).q; _bakim(0.0); print("yak bakim sonrası km ", km, " ", ui.ileti)
	if arg.has("abone"): magaza.hak = {"yakit_ay": true}
	if arg.has("cekici"): ui.yakit = 0.0; await get_tree().create_timer(0.3).timeout; print("yakıt ekranı ", yakitci.visible); var e := araba.p; yakitci._sec("cekici"); print("çekici ", e.distance_to(araba.p), " m, yakıt ", ui.yakit, " istasyona ", dunya.istasyon(araba.p).distance_to(araba.p))
	if DisplayServer.get_name() == "headless": print("iş ", gorev.rol, " kredi ", gorev.kredi, " aranma ", gorev.aranma, " ileti ", ui.ileti, " yer ", araba.p, " canli ", canli.liste().size()); get_tree().quit(); return
	RenderingServer.render_loop_enabled = true
	if arg.has("meslek") or arg.has("suclu"): print("iş ", gorev.rol, " kredi ", gorev.kredi, " satır ", gorev.satir(), " ileti ", ui.ileti)
	for k in arg.get("kare", "5").to_int(): await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(arg.resim)
	print("resim ", araba.p, " ", ui.sokak, " canli=", canli.liste().size(), " fps=", Engine.get_frames_per_second(), " ucgen=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " cagri=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	get_tree().quit()

var _fg := {}
func _sn(n: float, g: Dictionary) -> void: # deneme: g kumandasıyla n saniye sür
	_fg = {"gaz": 0.0, "fren": 0.0, "yon": 0.0, "el": false, "drift": false, "korna": false}; _fg.merge(g, true)
	for _i in roundi(n * 30.0): await get_tree().process_frame
func _fizik_dene() -> void:
	araba_var = true; var iy := {}; var en := 0.0
	for s: Dictionary in dunya.yakin("yollar_i", ben(), 420.0):
		var l: float = s.a.distance_to(s.b) + (40.0 if s.yol.tur in ["primary", "secondary"] else 0.0)
		if not s.yol.yaya and l > en: en = l; iy = s
	var b: Vector2 = iy.a; var ay := atan2(iy.b.x - iy.a.x, iy.b.y - iy.a.y); araba.koy(b, ay); _bin(); ui.yakit = 1.0
	var yaz := func(ad: String) -> void: print("FZK ", ad, " | hız ", snappedf(araba.hiz * 3.6, 0.1), " km/s, yer ", araba.p.snappedf(0.1), ", yol ", snappedf(araba.p.distance_to(b), 0.1), " m, yan yatma ", snappedf(rad_to_deg(araba.basis.get_euler().z), 0.1), ", öne ", snappedf(rad_to_deg(araba.basis.get_euler().x), 0.1), ", yükseklik ", snappedf(araba.position.y - dunya.y(araba.p), 0.01), ", vites ", araba.vites, " devir ", snappedf(araba.devir, 0.01), " teker ", araba.fizik.get_wheel_contact_count(), " çarpma ", snappedf(araba.carpma, 0.1))
	print("FZK yol ", iy.yol.ad, " ", iy.a.distance_to(iy.b), " eğim ", dunya.egim(b))
	await _sn(1.0, {}); yaz.call("dur")
	for i in 6: await _sn(1.0, {"gaz": 1.0}); yaz.call("gaz %d" % (i + 1))
	b = araba.p; await _sn(1.0, {"fren": 1.0}); yaz.call("fren 1"); await _sn(1.0, {"fren": 1.0}); yaz.call("fren 2"); await _sn(2.0, {"fren": 1.0}); yaz.call("geri")
	for y: Array in [["sağ 30", 8.3, 1.0, false], ["sağ 60", 16.6, 1.0, false], ["sol 60", 16.6, -1.0, false], ["el freni sağ 50", 14.0, 1.0, true], ["az sağ 90", 25.0, 0.3, false]]:
		araba.koy(iy.a.lerp(iy.b, 0.5), ay); araba._v = Vector2(sin(ay), cos(ay)) * y[1]; await _sn(0.1, {}); var a0 := araba.a; var ek := 0.0
		for i in 3: await _sn(0.3, {"gaz": 0.4, "yon": y[2], "drift": y[3]}); ek = maxf(ek, absf(Vector2(sin(araba.a), cos(araba.a)).angle_to(araba._v)))
		yaz.call(y[0] + " dönüş " + str(snappedf(rad_to_deg(angle_difference(araba.a, a0)), 0.1)) + " kayma açısı " + str(snappedf(rad_to_deg(ek), 0.1)))
	for d: Dictionary in dunya.yakin("duvarlar", ben(), 200.0): # duvara dik çarp
		var m: Vector2 = (d.a + d.b) / 2.0; var n: Vector2 = (d.b - d.a).orthogonal().normalized(); var q := m + n * 9.0
		if d.a.distance_to(d.b) < 8.0 or not d.has("bina") or not Yaya.gecer(dunya, q) or not Yaya.gecer(dunya, m + n * 4.0) or dunya.yakin("duvarlar", m + n * 5.5, 4.0).size() > 1: continue
		b = q; araba.koy(q, atan2(-n.x, -n.y)); araba._v = -n * 14.0; var c := 0.0
		for _i in 45: await _sn(0.034, {"gaz": 1.0}); c = maxf(c, araba.carpma)
		yaz.call("duvar 50, en büyük darbe " + str(snappedf(c, 0.1)) + " duvara " + str(snappedf(Geometry2D.get_closest_point_to_segment(araba.p, d.a, d.b).distance_to(araba.p), 0.1))); break
	for d: Dictionary in dunya.yakin("bordur", ben(), 150.0):
		var o: Vector2 = (d.r[1] + d.r[2]) / 2.0; var ic: Vector2 = (d.r[0] + d.r[3]) / 2.0
		if ic.distance_to(o) < 2.0: continue
		var n := (o - ic).normalized(); b = ic - n * 6.0; araba.koy(b, atan2(n.x, n.y)); araba._v = n * 6.0; var h := 0.0
		for _i in 30: await _sn(0.034, {}); h = maxf(h, araba.position.y - dunya.y(araba.p))
		yaz.call("kaldırım, en çok yükselme " + str(snappedf(h, 0.01))); break
