class_name Kayit
# Cihazdaki oyuncu kaydı. Gerçek para karşılığı haklar mağazadan doğrulanır, burada yalnızca önbelleği durur.
const YOL := "user://kayit.cfg"
static func al(ad: String, varsayilan: Variant) -> Variant:
	var a := ConfigFile.new()
	return a.get_value("oyuncu", ad, varsayilan) if a.load(YOL) == OK and a.has_section_key("oyuncu", ad) else varsayilan
static func yaz(ad: String, deger: Variant) -> void:
	var a := ConfigFile.new(); a.load(YOL); a.set_value("oyuncu", ad, deger); a.save(YOL)
