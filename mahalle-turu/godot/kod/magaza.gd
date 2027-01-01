class_name Magaza
extends Node
# Gerçek parayla alınanlar. Fiyatı ve satışı Google Play ile App Store yönetir; oyun yalnızca hakkı okur.
# Hız ya da kazanç avantajı satılmaz: arabaların hepsi aynı sürülür.
const ABONE := ["yakit_hafta", "yakit_ay", "yakit_yil"]
var hak := {}
var fiyat := {}
var hazir := false
signal degisti
signal ileti(s: String)

func _ready() -> void: hak = Kayit.al("hak", {})
static func deneme() -> bool: return OS.is_debug_build() or OS.has_feature("web")
func var_mi(u: String) -> bool: return hak.get(u, false)
func sinirsiz() -> bool: return ABONE.any(var_mi)
func yazi(u: String) -> String: return fiyat.get(u, "Denemede ücretsiz" if deneme() else "Yakında")
func al(u: String) -> void:
	if var_mi(u): return
	if deneme(): _ver(u); ileti.emit("Deneme sürümü: para alınmadı"); return
	ileti.emit("Mağazaya bağlanılamadı. Birazdan yeniden dene.")
func _ver(u: String) -> void: hak[u] = true; Kayit.yaz("hak", hak); degisti.emit()
