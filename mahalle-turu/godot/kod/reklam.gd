class_name Reklam
extends Node
# Reklam yalnızca oyun açılırken yükleme ekranında ve oyuncu isteyince çıkar, sürerken asla.
# Birim kimlikleri proje ayarlarında durur; deneme derlemesinde Google'ın herkese açık deneme reklamları kullanılır.
const DENEME := {"Android": {"giris": "ca-app-pub-3940256099942544/9257395921", "odul": "ca-app-pub-3940256099942544/5224354917"},
	"iOS": {"giris": "ca-app-pub-3940256099942544/5575463023", "odul": "ca-app-pub-3940256099942544/1712485313"}}
var magaza: Magaza
var _izin := false
var _odul_reklam: RewardedAd
var _giris_reklam: AppOpenAd
var _odul_yukle: RewardedAdLoader
var _giris_yukle: AppOpenAdLoader
var _kazandi := false
var _soran := false
signal _kapandi
signal _hazir

static func var_mi() -> bool: return OS.get_name() in ["Android", "iOS"] and Engine.has_singleton("PoingGodotAdMob")
func _birim(tur: String) -> String:
	var s: String = ProjectSettings.get_setting("mahalle/reklam_%s_%s" % [tur, OS.get_name().to_lower()], "")
	return DENEME[OS.get_name()][tur] if OS.is_debug_build() else s # yayında kimlik yoksa reklam hiç istenmez
func _istek() -> AdRequest:
	var r := AdRequest.new(); r.extras["npa"] = "1"; return r # kişiselleştirilmemiş reklam iste

func _ready() -> void:
	if not var_mi(): return
	var b := UserMessagingPlatform.consent_information
	b.update(ConsentRequestParameters.new(), func() -> void:
		if b.get_consent_status() == ConsentInformation.ConsentStatus.REQUIRED and b.get_is_consent_form_available(): _form()
		else: _basla(), func(_h: FormError) -> void: _basla())
func _form() -> void:
	_soran = true
	UserMessagingPlatform.load_consent_form(func(f: ConsentForm) -> void:
		f.show(func(_h: FormError) -> void: _soran = false; _basla()), func(_h: FormError) -> void: _soran = false; _basla())
func _basla() -> void:
	var s := UserMessagingPlatform.consent_information.get_consent_status()
	_izin = s in [ConsentInformation.ConsentStatus.NOT_REQUIRED, ConsentInformation.ConsentStatus.OBTAINED]
	if not _izin: _hazir.emit(); return
	var c := RequestConfiguration.new(); c.max_ad_content_rating = RequestConfiguration.MAX_AD_CONTENT_RATING_PG; MobileAds.set_request_configuration(c)
	var d := OnInitializationCompleteListener.new(); d.on_initialization_complete = func(_s: InitializationStatus) -> void: _odul_iste(); _giris_iste()
	MobileAds.initialize(d)

func _odul_iste() -> void:
	if _odul_reklam or _birim("odul") == "": return
	var g := RewardedAdLoadCallback.new()
	g.on_ad_loaded = func(r: RewardedAd) -> void: _odul_reklam = r
	g.on_ad_failed_to_load = func(_h: LoadAdError) -> void: pass
	_odul_yukle = RewardedAdLoader.new(); _odul_yukle.load(_birim("odul"), _istek(), g)
func _giris_iste() -> void:
	if not _giris_olur() or _birim("giris") == "": _hazir.emit(); return
	var g := AppOpenAdLoadCallback.new()
	g.on_ad_loaded = func(r: AppOpenAd) -> void: _giris_reklam = r; _hazir.emit()
	g.on_ad_failed_to_load = func(_h: LoadAdError) -> void: _hazir.emit()
	_giris_yukle = AppOpenAdLoader.new(); _giris_yukle.load(_birim("giris"), _istek(), g)
func _giris_olur() -> bool: return int(Kayit.al("acilis", 0)) > 1 and not magaza.odedi()

func _dinle() -> FullScreenContentCallback:
	var t := FullScreenContentCallback.new()
	t.on_ad_dismissed_full_screen_content = func() -> void: _kapandi.emit()
	t.on_ad_failed_to_show_full_screen_content = func(_h: AdError) -> void: _kapandi.emit()
	return t
func _goster(r: Object, oynat: Callable) -> void:
	r.full_screen_content_callback = _dinle(); AudioServer.set_bus_mute(0, true); oynat.call()
	await _kapandi
	AudioServer.set_bus_mute(0, false); r.destroy()

func odul_var() -> bool: return _odul_reklam != null if var_mi() else Magaza.deneme()
# İzlenirse true. Reklam yoksa beklemeden false döner, yenisi arkada yüklenir.
func odullu() -> bool:
	if not var_mi(): return Magaza.deneme()
	if not _odul_reklam:
		if _izin: _odul_iste()
		return false
	var r := _odul_reklam; _odul_reklam = null; _kazandi = false
	var o := OnUserEarnedRewardListener.new(); o.on_user_earned_reward = func(_x: RewardedItem) -> void: _kazandi = true
	await _goster(r, func() -> void: r.show(o))
	await get_tree().create_timer(0.3).timeout # ödül bildirimi kapanıştan hemen sonra gelebilir
	_odul_iste(); return _kazandi
# Açılışta yükleme ekranı dururken çağrılır. İlk açılışta ve satın almış oyuncuda reklam yok.
func giris() -> void:
	if not var_mi(): return
	var son := Time.get_ticks_msec() + 5000
	while not _giris_reklam and _giris_olur() and (_soran or Time.get_ticks_msec() < son): await get_tree().process_frame
	while _soran: await get_tree().process_frame
	if not _giris_reklam: return
	var r := _giris_reklam; _giris_reklam = null
	await _goster(r, func() -> void: r.show())
func ayar_gerekli() -> bool: return var_mi() and UserMessagingPlatform.consent_information.get_privacy_options_requirement_status() == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED
func ayar_ac() -> void: UserMessagingPlatform.show_privacy_options_form()
