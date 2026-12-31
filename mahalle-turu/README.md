# Mahalle Turu

İstediğin mahallede araba sürdüğün 3B tarayıcı oyunu. Yer adı yazılır, sokaklar ve binalar OpenStreetMap'ten indirilip kurulur.

- **Çalıştırma:** `npm start`, sonra `http://localhost:8080`. Derleme adımı yok; klasör olduğu gibi statik barındırmaya konabilir.
- **Test:** `npm test`
- **Tuşlar:** ok tuşları veya WASD, boşluk drift, P el freni, H korna, C bakış, L far, N gece, Q/E sinyal, M ses. Telefonda ekrandaki pedallar.
- **Harita servisleri:** arama için Nominatim, veri için Overpass'ın ortak sunucuları. Anahtar istemezler ama yoğun trafik için uygun değillerdir; oyun büyürse kendi sunucun gerekir.
- **Sınırlar:** zemin düzdür (yokuş yok), köprüler yer seviyesindedir, alt geçitler atlanır. Kat sayısı haritada yoksa tahmin edilir; cepheler temsilîdir.

Harita verisi © OpenStreetMap katkıda bulunanlar (ODbL). `vendor/` içindeki three.js MIT lisanslıdır.
