class_name Canli
extends Node3D
# Canlı oyuncular. Sunucu herkese ayrı doğma noktası verir; kopunca oyun tek başına sürer.
var d: Dunya
var ws := WebSocketPeer.new()
var acik := false
var ben: Variant = null
var oyuncu := {} # kimlik -> {p, a, v, hayalet, ...}
var ad := ""
var _sure := 0.0
var _bekle := 1.0
var _yeniden := 0.0
signal yer(i: int)
signal mesaj(m: Dictionary)
signal koptu

func _init(pd: Dunya) -> void: d = pd
static func kimlik() -> String: # cihazda üretilen gizli anahtar, kişisel bilgi içermez
	var k: String = Kayit.al("kimlik", "")
	if k == "": k = Crypto.new().generate_random_bytes(16).hex_encode(); Kayit.yaz("kimlik", k)
	return k
func baglan() -> void:
	if d.sunucu == "": return
	ws = WebSocketPeer.new()
	ws.connect_to_url(d.sunucu.replace("http", "ws") + "/canli")
func yolla(m: Dictionary) -> void:
	if acik: ws.send_text(JSON.stringify(m))

func gir(renk: String, arac: int, adaylar: Array) -> int:
	temizle()
	var l := []
	for s: Array in adaylar: var q := d.c.ll(s[0]); l.append([snappedf(q.x, 1e-7), snappedf(q.y, 1e-7), snappedf(s[1], 0.001)])
	ben = {"t": "gir", "renk": renk, "arac": arac, "yer": l, "kimlik": kimlik(), "unvan": int(Kayit.al("unvan", 2))}
	if not acik: return 0
	yolla(ben)
	var son := [-1]
	yer.connect(func(i: int) -> void: son[0] = i, CONNECT_ONE_SHOT)
	for k in 90:
		if son[0] >= 0: return son[0]
		await get_tree().process_frame
	return 0
func gorunum(renk: String, arac: int) -> void:
	if ben: ben.renk = renk; ben.arac = arac
	yolla({"t": "gorunum", "renk": renk, "arac": arac, "unvan": int(Kayit.al("unvan", 2))})
func cik() -> void: ben = null; yolla({"t": "cik"}); temizle()
func temizle() -> void:
	for o: Dictionary in oyuncu.values(): o.dugum.queue_free()
	oyuncu.clear()

func _process(dt: float) -> void:
	ws.poll()
	var s := ws.get_ready_state()
	if s == WebSocketPeer.STATE_OPEN and not acik:
		acik = true; _bekle = 1.0
		if ben: yolla(ben)
	elif s == WebSocketPeer.STATE_CLOSED:
		if acik: acik = false; temizle(); koptu.emit()
		if d.sunucu == "": return
		_yeniden += dt
		if _yeniden > _bekle: _yeniden = 0.0; _bekle = minf(60.0, _bekle * 2.0); baglan()
	while ws.get_available_packet_count():
		var m: Variant = JSON.parse_string(ws.get_packet().get_string_from_utf8())
		if m is Dictionary: _al(m)

func _al(m: Dictionary) -> void:
	if m.t == "yer": ad = m.ad; yer.emit(int(m.i))
	elif m.t in ["is", "isd", "odul", "ara", "yakalandi", "varmadi", "sira", "yardim-geldi"]: mesaj.emit(m)
	elif m.t == "kim" and ben and oyuncu.has(int(m.id)): # arabasını değiştirdi
		var e: Dictionary = oyuncu[int(m.id)]; _yeni(m); var y: Dictionary = oyuncu[int(m.id)]
		for k: String in ["p", "a", "hp", "ha", "v", "hayalet", "hazir"]: y[k] = e[k]
		y.dugum.visible = e.hazir; e.dugum.queue_free()
	elif m.t == "kim" and ben and not oyuncu.has(int(m.id)) and oyuncu.size() < 40: _yeni(m)
	elif m.t == "d" and ben:
		var g := {}
		for l: Array in m.l:
			var o: Variant = oyuncu.get(int(l[0]))
			if o == null: continue
			g[int(l[0])] = true
			var q := d.c.xz(l[1], l[2])
			if not o.hazir or q.distance_to(o.p) > 30.0: o.p = q; o.a = l[3]; o.hazir = true; o.dugum.visible = true
			o.hp = q; o.ha = l[3]; o.v = l[4]; o.hayalet = int(l[5]) & 1 == 1; o.far = int(l[5]) & 2 == 2
			var r := int(l[5]) >> 2
			if r != o.rol:
				o.rol = r; o.tepe.visible = r & 2 == 2
				o.etiket.text = o.ad + ("\nPolis" if r & 2 else ("\nKargocu" if r & 1 else "")) + ("\nAranıyor" if r & 4 else "")
				o.etiket.outline_modulate = Color("#b3141c") if r & 4 else (Color("#8a5a00") if r & 1 else Color("#123a8c"))
		for k: int in oyuncu.keys():
			if not g.has(k): oyuncu[k].dugum.queue_free(); oyuncu.erase(k)

func _yeni(m: Dictionary) -> void:
	var n := Node3D.new(); add_child(n); n.visible = false
	var b := MeshInstance3D.new(); var tr: int = clampi(int(m.get("arac", 0)), 0, 4); b.mesh = Malzeme.m.govde[tr]
	var bo: StandardMaterial3D = Malzeme.m.boya.duplicate(); bo.albedo_color = Color(m.renk); b.material_override = bo; n.add_child(b)
	var c := MeshInstance3D.new(); c.mesh = Malzeme.m.parca[tr]; n.add_child(c)
	for w: Vector3 in [Vector3(-0.75, 0.31, 1.3), Vector3(0.75, 0.31, 1.3), Vector3(-0.75, 0.31, -1.28), Vector3(0.75, 0.31, -1.28)]:
		var t := MeshInstance3D.new(); t.mesh = Malzeme.m.teker; var o: float = ArabaModel.ARAC[tr].get("teker", 1.0); t.scale = Vector3.ONE * o; t.position = Vector3(w.x * ArabaModel.ARAC[tr].get("gen", 1.0), w.y * o, w.z); n.add_child(t)
	var l := Label3D.new(); l.text = (m.tac + "\n" if m.has("tac") else "") + m.ad; l.font = load("res://gorsel/Overpass.ttf"); l.font_size = 64; l.outline_size = 18; l.pixel_size = 0.0048
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.position.y = 2.0; l.outline_modulate = Color("#123a8c"); l.no_depth_test = false; n.add_child(l)
	var te := MeshInstance3D.new(); te.mesh = Malzeme.m.tepe; te.visible = false; n.add_child(te)
	oyuncu[int(m.id)] = {"ad": l.text, "dugum": n, "p": Vector2.ZERO, "a": 0.0, "hp": Vector2.ZERO, "ha": 0.0, "v": 0.0, "hayalet": true, "far": false, "hazir": false, "rol": 0, "etiket": l, "tepe": te}

func guncelle(dt: float, ar: Araba, farlar: bool) -> void:
	_sure += dt
	if _sure > 0.1 and acik and ben:
		_sure = 0.0
		var q := d.c.ll(ar.p)
		var k := [snappedf(q.x, 1e-7), snappedf(q.y, 1e-7), snappedf(ar.a, 0.001)]
		yolla({"t": "k", "k": k + [snappedf(ar.hiz, 0.01), (1 if ar.hayalet > 0.0 else 0) + (2 if farlar else 0)]}); ben.yer = [k]
	var w := minf(1.0, dt * 9.0)
	for o: Dictionary in oyuncu.values():
		if not o.hazir: continue
		o.hp += Vector2(sin(o.ha), cos(o.ha)) * o.v * dt
		o.p = (o.p as Vector2).lerp(o.hp, w); o.a = lerp_angle(o.a, o.ha, w)
		o.dugum.transform = Araba.zemine(d, o.p, o.a)
		for i in 2: o.dugum.get_child(i).transparency = 0.5 if o.hayalet else 0.0
func liste() -> Array: return oyuncu.values().filter(func(o: Dictionary) -> bool: return o.hazir)
