class_name Reklam
extends Node
# Reklam yalnızca yükleme ekranında ve oyuncu isteyince çıkar, sürerken asla.
signal bitti(odul: bool)
func odullu() -> bool: # izlenirse true
	if Magaza.deneme(): return true
	return false
func giris() -> void: pass
