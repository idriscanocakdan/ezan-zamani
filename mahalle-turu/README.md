# Mahalle Turu

İstediğin mahallede, başkalarıyla birlikte canlı araba sürdüğün 3B oyun. Türkiye haritasından yer seçilir ya da adı yazılır; oyun o noktada başlar.

## Çalıştırma

`npm ci && npm start`, sonra `http://localhost:8080`. Test: `npm test`.

Tuşlar: ok tuşları veya WASD, boşluk drift, P el freni, H korna, C bakış, L far, N gece, Q/E sinyal, M ses.

## Harita verisi

Türkiye'nin her yeri aynı kurallarla kurulur; elle hazırlanmış mahalle yoktur.

| Ne | Kaynak |
| --- | --- |
| Yollar, binalar, meydan, park, istasyon, kurumlar | Overture Maps (OpenStreetMap ve uydu görüntüsünden çıkarılmış binalar) |
| Ağaçların yeri ve boyu | Meta/WRI 1 m ağaç yüksekliği haritası; 17 m ve üstü büyük çınar olarak çizilir |
| Arazi örtüsü | Overture land cover (ESA WorldCover) |
| Yokuşlar | AWS Terrain Tiles |

`overture.mjs` veriyi S3'ten parça parça okur, `karo.mjs` 600 m'lik karoya çevirir. İlk istek 10-15 sn, aynı bölgedeki sonrakiler 1-2 sn sürer; karolar 30 gün önbellekte kalır. Türkiye dışında ve hata olursa Overpass kullanılır. `node tools/turkiye.mjs` il/ilçe haritasını ve yer listesini (`veri/`) yeniler.

## Yakıt ve gelir

Depo 12 km gider (`js/yakit.js`), istasyonda ücretsiz dolar, biterse çekici istasyona götürür. Ödüllü reklam ve sınırsız yakıt aboneliği için `gelir.reklam` ile `gelir.abone` bağlantı noktaları hazırdır, **henüz hiçbir reklam ağına ya da mağaza ödemesine bağlı değildir**; bağlanana kadar düğmeleri görünmez. Depo cihazda tutulur, aboneliğin sunucuda doğrulanması gerekir.

## Canlı sunucu

`server.mjs` tek başına oyunu sunar, oyuncuları buluşturur (`/canli`) ve haritaları önbellekler (`/api/karo`, `/api/ara`). `Dockerfile` ile kapsayıcı çalıştıran herhangi bir barındırmaya konur. Ayarlar: `PORT`, `OYUNCU` (üst sınır), `ONBELLEK` (klasör), ters vekil arkasındaysa `PROXY_ARKASINDA=1`. Oyuncular bellekte tutulur; **tek kopya** çalıştır.

Aynı yeri seçenler en az 12 m arayla ayrı noktalarda doğar, 700 m içindekileri görür ve birbirine çarpmaz. Takma adları sunucu dağıtır.

## Mağaza uygulamaları

Oyun Godot 4.8 ile yapılır (`godot/`). GitHub Actions her gönderimde deneme APK'sı üretir ve iOS'u imzasız derler. Sunucu adresi `godot/project.godot` içindeki `mahalle/sunucu` ayarıdır; boşsa oyun içindeki Ünye paketiyle tek kişilik açılır. Paket `python3 tools/paket.py http://localhost:8099 41.1262 37.2854 4` ile yenilenir.

Yayından önce:

1. Sunucuyu yayına al, adresini `js/config.js` içindeki `SERVER`'a yaz. Yazılmazsa uygulamada canlı sürüş çalışmaz.
2. Uygulama kimliği `com.idriscanocakdan.unye`; ilk yüklemeden sonra **değiştirilemez**.
3. Kalabalık ilçelerin karolarını önceden `/api/karo` ile ısıt; ilk oyuncu beklemesin.
4. `gizlilik.html` adresini iki mağazaya da gir, imzalama anahtarlarını ekle.
5. Google Play'de yeni kişisel hesaplar en az 12 kişiyle 14 gün kapalı test yapmak zorundadır. Aynı gün çıkmak için iki mağazada da onaydan sonra elle yayımlamayı seç.

### TestFlight

`testflight.txt` değişip gönderilince `.github/workflows/testflight.yml` oyunu Mac makinesinde derler, imzalar ve TestFlight'a yükler. App Store'a inceleme gönderimi yapmaz. GitHub > Settings > Secrets and variables > Actions altında dört gizli değer ister: `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`, `APPLE_TEAM_ID`. Sertifika gerekmez, imzayı Apple bulutta yapar (anahtar rolü Admin olmalı).

## Sınırlar

Yokuşlar yaklaşık 30 m aralıklı açık yükseklik verisinden gelir ve yumuşatılır; kısa rampalar görünmez. Köprüler yer seviyesindedir, alt geçitler atlanır. Kat sayısı haritada yoksa tahmin edilir, cepheler temsilîdir. Binası eksik sokaklar tahminî binalarla doldurulur (`World.infill`). Haritada adı olmayan sokak aramada çıkmaz; ilçe açılıp haritadan dokunulur ya da koordinat / Google Haritalar bağlantısı yapıştırılır.

Tabelalarda işletme adı ve logo bilerek kullanılmaz; yalnızca tür yazar (Market, Eczane, Hastane). Sahibi istemezse dükkân `godot/kod/unye.gd` içindeki `CIKAR` listesine eklenir; tabelası ve görevleri kalkar.

İnsan modelleri ve hareketleri: [Microsoft Rocketbox](https://github.com/microsoft/Microsoft-Rocketbox), MIT lisansı (`tools/karakter.gd`, `hareket.gd`, `karakter_doku.py`, `nine.py` çevirir). Spor araç: [Khronos Car Concept](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/CarConcept), Eric Chadwick / Darmstadt Graphics Group GmbH, CC BY 4.0, aslı Unity Fan (CC0); logoları atıldı, sadeleştirildi (`tools/spor.gd`). Hikâye: `HIKAYE.md` ve `godot/kod/hikaye_veri.gd`. Sokak eşyası, kapı ve kepenk modelleri: [Poly Haven](https://polyhaven.com), CC0 (`godot/model/esya`, `godot/gorsel/esya_*`, `detay.jpg`; telefona göre sadeleştirildi).

Harita verisi © OpenStreetMap katkıda bulunanlar, Overture Maps Foundation (ODbL). Ağaçlar: Meta ve World Resources Institute (CC BY 4.0). Arazi örtüsü: ESA WorldCover (CC BY 4.0). Yükseklik: AWS Terrain Tiles / Mapzen (SRTM, EU-DEM, ETOPO1; kaynak listesi: https://github.com/tilezen/joerd/blob/master/docs/attribution.md). `vendor/` içindeki three.js MIT lisanslıdır.

## Mağaza ve reklam kurulumu
- **Google Play ürünleri:** tek seferlik `arac_1`, `arac_2`, `arac_3`, `arac_4`; aylık abonelik `yakit_ay` (tek temel plan). Fiyatları Play Console belirler.
- **AdMob:** `godot/project.godot` içinde `mahalle/reklam_giris_*` (uygulama açılışı) ve `mahalle/reklam_odul_*` (ödüllü) birim kimlikleri, `admob/general/android/app_id` ve `admob/general/ios/app_id` uygulama kimlikleri. Boşken Google'ın deneme reklamları çıkar.
- Deneme paketinde satın alma ücretsiz açılır. App Store satın alması henüz bağlı değildir.
