# Mahalle Turu

İstediğin mahallede, başkalarıyla birlikte canlı araba sürdüğün 3B oyun. Yer adı yazılır, sokaklar ve binalar OpenStreetMap'ten kurulur.

## Çalıştırma

`npm ci && npm start`, sonra `http://localhost:8080`. Test: `npm test`.

Tuşlar: ok tuşları veya WASD, boşluk drift, P el freni, H korna, C bakış, L far, N gece, Q/E sinyal, M ses.

## Canlı sunucu

`server.mjs` tek başına oyunu sunar, oyuncuları buluşturur (`/canli`) ve haritaları önbellekler (`/api/karo`, `/api/ara`). `Dockerfile` ile kapsayıcı çalıştıran herhangi bir barındırmaya konur. Ayarlar: `PORT`, `OYUNCU` (üst sınır), `ONBELLEK` (klasör), ters vekil arkasındaysa `PROXY_ARKASINDA=1`. Oyuncular bellekte tutulur; **tek kopya** çalıştır.

Aynı yeri seçenler en az 12 m arayla ayrı noktalarda doğar, 700 m içindekileri görür ve birbirine çarpmaz. Takma adları sunucu dağıtır.

## Mağaza uygulamaları

Android ve iOS projeleri Capacitor ile aynı koddan üretilir: `npm run build && npx cap sync`. GitHub Actions her gönderimde deneme APK'sı üretir ve iOS'u imzasız derler.

Yayından önce:

1. Sunucuyu yayına al, adresini `js/config.js` içindeki `SERVER`'a yaz. Yazılmazsa uygulamada canlı sürüş çalışmaz.
2. Uygulama kimliğine karar ver (`com.mahalleturu.app` geçicidir; ilk yüklemeden sonra **değiştirilemez**).
3. Kendi harita kaynağını kur. Ortak Overpass ve Nominatim sunucuları sık sık 504 döner ve yayındaki bir uygulamanın yükünü kaldırmaz.
4. `gizlilik.html` adresini iki mağazaya da gir, imzalama anahtarlarını ekle.
5. Google Play'de yeni kişisel hesaplar en az 12 kişiyle 14 gün kapalı test yapmak zorundadır. Aynı gün çıkmak için iki mağazada da onaydan sonra elle yayımlamayı seç.

## Sınırlar

Yokuşlar yaklaşık 30 m aralıklı açık yükseklik verisinden gelir ve yumuşatılır; kısa rampalar görünmez. Köprüler yer seviyesindedir, alt geçitler atlanır. Kat sayısı haritada yoksa tahmin edilir, cepheler temsilîdir. Binası eksik sokaklar tahminî binalarla doldurulur (`World.infill`). Haritada adı olmayan sokak aramada çıkmaz; ilçe açılıp haritadan dokunulur ya da koordinat / Google Haritalar bağlantısı yapıştırılır.

Tabelalarda işletme adı ve logo bilerek kullanılmaz; yalnızca tür yazar (Market, Eczane, Hastane).

Harita verisi © OpenStreetMap katkıda bulunanlar (ODbL). Yükseklik: AWS Terrain Tiles / Mapzen (SRTM, EU-DEM, ETOPO1; kaynak listesi: https://github.com/tilezen/joerd/blob/master/docs/attribution.md). `vendor/` içindeki three.js MIT lisanslıdır.
