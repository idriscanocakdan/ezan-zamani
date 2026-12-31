# ezan-zamani

## Sevdiklerim defteri

`sevdiklerim/index.html`: sevdiklerinin nelerden hoşlandığını, özel günlerini, hediye
fikirlerini ve birlikte yapılacak gezileri tutan tek dosyalık uygulama. Derleme adımı yoktur.

- Claude'da yayınlandığında kayıtlar kişinin kendi özel alanında (`db`, `data/users/<id>`) durur.
- Dosya doğrudan tarayıcıda açılırsa kayıtlar yalnızca o tarayıcının `localStorage` alanında durur.
- "Takvim dosyası al", bir hafta öncesine hatırlatma koyan bir `.ics` dosyası üretir.
