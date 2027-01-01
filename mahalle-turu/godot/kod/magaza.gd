class_name Magaza
extends Node
# Gerçek parayla alınanlar. Fiyatı ve satışı Google Play yönetir; oyun yalnızca hakkı okur. App Store bağlantısı henüz yok.
# Hız ya da kazanç avantajı satılmaz: arabaların hepsi aynı sürülür.
const ABONE := ["yakit_ay"] # aylık yol yardımı: çekici ve dolum ücretsiz
const TEK := ["arac_1", "arac_2", "arac_3", "arac_4"]
var hak := {}
var fiyat := {}
var hazir := false
var _b: BillingClient
var _plan := {}
var _gelen := []
var _adim := -1
signal degisti
signal ileti(s: String)

func _ready() -> void:
	hak = Kayit.al("hak", {})
	if deneme() or not Engine.has_singleton("GodotGooglePlayBilling"): return
	_b = BillingClient.new(); add_child(_b)
	_b.connected.connect(func() -> void:
		hazir = true; _b.query_product_details(PackedStringArray(TEK), BillingClient.ProductType.INAPP); _b.query_product_details(PackedStringArray(ABONE), BillingClient.ProductType.SUBS); yenile())
	_b.disconnected.connect(func() -> void: hazir = false; _adim = -1)
	_b.query_product_details_response.connect(_urunler)
	_b.query_purchases_response.connect(_alinanlar)
	_b.on_purchase_updated.connect(_alindi)
	_b.start_connection()
func _notification(n: int) -> void:
	if n == NOTIFICATION_APPLICATION_RESUMED and _b: # iptal, iade ve bekleyen ödemeler burada yakalanır
		if hazir: yenile()
		else: _b.start_connection()
func yenile() -> void: # yanıt türünü söylemediği için iki sorgu sırayla yapılır
	if _adim >= 0: return
	_adim = 0; _gelen = []; _b.query_purchases(BillingClient.ProductType.INAPP)

func _urunler(r: Dictionary) -> void:
	if r.response_code != BillingClient.BillingResponseCode.OK: return
	for u: Dictionary in r.get("product_details", []):
		var tek: Variant = u.get("one_time_purchase_offer_details_list")
		if tek: fiyat[u.product_id] = tek[0].formatted_price
		for o: Dictionary in (u.subscription_offer_details if u.get("subscription_offer_details") else []):
			if not o.get("offer_id"): _plan[u.product_id] = o.base_plan_id; fiyat[u.product_id] = o.pricing_phases[-1].formatted_price
	degisti.emit()
func _alinanlar(r: Dictionary) -> void:
	if r.response_code != BillingClient.BillingResponseCode.OK: _adim = -1; return
	_gelen.append_array(r.get("purchases", []))
	if _adim == 0: _adim = 1; _b.query_purchases(BillingClient.ProductType.SUBS); return
	_adim = -1
	var y := {} # iki liste de geldi: hakları mağazadaki gerçek duruma eşitle
	for p: Dictionary in _gelen:
		_onayla(p)
		if _gecerli(p):
			for u: String in p.product_ids: y[u] = true
	if y != hak: hak = y; Kayit.yaz("hak", hak); degisti.emit()
func _alindi(r: Dictionary) -> void:
	if r.response_code == BillingClient.BillingResponseCode.USER_CANCELED: return
	if r.response_code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED: yenile(); return
	if r.response_code != BillingClient.BillingResponseCode.OK: ileti.emit("Satın alma tamamlanmadı. Ücret alınmadı."); return
	for p: Dictionary in r.get("purchases", []):
		if not _gecerli(p): ileti.emit("Ödemen bekliyor. Onaylanınca kendiliğinden açılır."); continue
		_onayla(p)
		for u: String in p.product_ids: _ver(u)
		ileti.emit("Satın alma tamam")
func _gecerli(p: Dictionary) -> bool: return p.purchase_state == BillingClient.PurchaseState.PURCHASED and not p.get("is_suspended", false)
func _onayla(p: Dictionary) -> void: # Google, onaylanmayan satın almayı üç gün sonra iade eder
	if _gecerli(p) and not p.is_acknowledged: _b.acknowledge_purchase(p.purchase_token)

static func deneme() -> bool: return OS.is_debug_build() or OS.has_feature("web")
func var_mi(u: String) -> bool: return hak.get(u, false)
func abone() -> bool: return ABONE.any(var_mi)
func odedi() -> bool: return hak.values().any(func(v: Variant) -> bool: return v == true)
func yazi(u: String) -> String: return fiyat.get(u, "Denemede ücretsiz" if deneme() else "Yakında")
func al(u: String) -> void:
	if var_mi(u): return
	if deneme(): _ver(u); ileti.emit("Deneme sürümü: para alınmadı"); return
	if not hazir or not fiyat.has(u): ileti.emit("Mağazaya bağlanılamadı. Birazdan yeniden dene."); return
	var r := _b.purchase_subscription(u, _plan[u]) if u in ABONE else _b.purchase(u)
	if r.get("response_code", -1) != BillingClient.BillingResponseCode.OK: ileti.emit("Mağaza açılamadı. Birazdan yeniden dene.")
func yonet() -> void:
	if _b: _b.open_subscriptions_page()
	else: ileti.emit("Abonelik telefonunun mağazasından yönetilir.")
func _ver(u: String) -> void: hak[u] = true; Kayit.yaz("hak", hak); degisti.emit()
