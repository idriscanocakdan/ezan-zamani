class_name Kalite
extends Node
# Oyun telefonda kasarsa çözünürlük ve gölgeyi basamak basamak düşürür, bulduğu ayarı hatırlar.
const BASAMAK := [[1.0, 130.0, true], [0.88, 85.0, false], [0.77, 50.0, false], [0.68, 0.0, false]] # ölçek, gölge uzaklığı, kenar yumuşatma
const PENCERE := 3.0 # saniye
var gunes: DirectionalLight3D
var oynuyor: Callable
var no: int = clampi(Kayit.al("kalite2", 0), 0, BASAMAK.size() - 1)
var _kare := PackedFloat32Array()
var _t := 0.0
var _kotu := 0
var kilit: bool = Kayit.al("kalite_kilit", false)
func sonraki() -> void: # otomatik, yüksek, orta, düşük, en akıcı
	if not kilit: kilit = true; no = 0
	elif no < BASAMAK.size() - 1: no += 1
	else: kilit = false; no = 1
	Kayit.yaz("kalite2", no); Kayit.yaz("kalite_kilit", kilit); _uygula()
func _ready() -> void: Engine.max_fps = 60; _uygula()
func _process(_dt: float) -> void:
	var g := get_process_delta_time()
	if not oynuyor.call(): _kare.clear(); _t = 0.0; _kotu = 0; return
	_kare.append(g); _t += g
	if _t < PENCERE: return
	_kare.sort(); var orta := _kare[_kare.size() / 2] # ortanca: harita yüklenirken olan tek takılma sayılmaz
	_kare.clear(); _t = 0.0; _kotu = _kotu + 1 if orta > 1.0 / 40.0 else 0
	if not kilit and _kotu >= 2 and no < BASAMAK.size() - 1:
		no += 1; _kotu = 0; Kayit.yaz("kalite2", no); _uygula(); print("kalite ", no, " kare ", snappedf(orta * 1000.0, 0.1), " ms")
func _uygula() -> void:
	var b: Array = BASAMAK[no]; var v := get_viewport()
	v.mesh_lod_threshold = 1.0 + no; v.scaling_3d_scale = b[0]; v.msaa_3d = Viewport.MSAA_2X if b[2] else Viewport.MSAA_DISABLED
	gunes.shadow_enabled = b[1] > 0.0
	RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_HARD][no])
	Malzeme.huzme = 1.0 if no < 2 else 0.0; Malzeme.yansima = no < 2 # yansıma ve ışık huzmesi zayıf telefonda kapanır
	if Malzeme.m.has("islak") and not Malzeme.yansima: for ad: String in Malzeme.m.islak: Malzeme.m[ad].next_pass = null
	if b[1] > 0.0: gunes.directional_shadow_max_distance = b[1]
