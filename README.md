# ezan-zamani

## Instagram → Play Store test grubu → otomatik mail

Instagram'da **yoruma** ya da **DM'e** mail adresi yazan herkesi otomatik olarak:

1. bulur (`ali@gmail.com`, `ali (at) gmail.com`, `ali @ gmail . com`, `gmail.con` gibi yazımlar dahil),
2. Play Console kapalı test kanalına bağlı **Google Grubu** üzerinden test grubuna alır,
3. kişiye test linklerini içeren **davet maili** gönderir,
4. isterseniz mail içeren yorumu **gizler** (adres herkese açık kalmasın), yoruma ya da DM'e "mailini gönderdim" diye cevap verir,
5. her şeyi gizli bir **Google Sheet**'e yazar. Aynı kişiye ikinci kez mail gitmez.

Otomasyon GitHub Actions üzerinde **15 dakikada bir** kendiliğinden çalışır, sunucu gerekmez.

```
Instagram (yorum + DM) ──► mail bul ──► Google Grubu ──► Play kapalı test
                                    └─► Gmail ile davet maili
                                    └─► Google Sheet'e kayıt
```

> ⚠️ **Önemli kısıt:** Play Console'daki "e-posta listesi" yöntemine mail ekleyen bir API **yok**.
> Otomasyon ancak test kanalına bir **Google Grubu** bağlanırsa mümkün. Grup üyesi olan herkes testçi sayılır.

### Grup modunu seç

| Mod | Ne yapar | Ne gerekir |
|---|---|---|
| `join_link` (**önerilen**, normal Gmail hesabıyla çalışır) | Grup "herkes katılabilir" ayarında olur; mailde katılma linki gider, kişi tek tıkla katılır. | Ücretsiz Google Grubu |
| `directory` | Kişiyi gruba **otomatik üye yapar**, hiçbir şey yapması gerekmez. | Google Workspace hesabı + Admin SDK yetkisi |

Normal `@gmail.com` gruplarına API ile üye eklenemiyor (Google buna izin vermiyor). Bu yüzden Workspace yoksa `join_link` kullan.

---

## Kurulum (bir kez, ~30 dk)

### 1) Google Grubu + Play Console
1. https://groups.google.com → **Grup oluştur** (ör. `ezan-zamani-test@googlegroups.com`).
   - *Kimler gruba katılabilir:* **Web'deki herkes katılabilir**
   - *Kimler üyeleri görebilir:* **Grup yöneticileri** (testçilerin mailleri birbirine görünmesin)
2. Play Console → uygulaman → **Test et → Kapalı test** → kanal → **Test kullanıcıları** → *Google Grupları* kısmına grubun mailini ekle → Kaydet.
3. Aynı sayfadaki **"Test kullanıcıları nasıl katılır" / katılım linki** = `https://play.google.com/apps/testing/<paket.adı>`. Paket adını not al.

### 2) Instagram API token'ı
1. Instagram hesabın **Profesyonel** (İçerik üreticisi veya İşletme) olmalı.
2. https://developers.facebook.com/apps → **Uygulama oluştur** → kullanım alanı: *Instagram'da mesajlaşmayı ve içeriği yönet*.
3. **Instagram API → API setup with Instagram login** → *Add account* ile hesabını bağla → **Generate token**.
   İzinler: `instagram_business_basic`, `instagram_business_manage_comments`, `instagram_business_manage_messages`.
4. Instagram uygulamasında: **Ayarlar → Mesajlar ve hikaye yanıtları → Bağlı araçlar → Mesajlara erişime izin ver** (yoksa DM'ler okunamaz).
5. Token 60 gün geçerli. 50 günde bir yenile:
   ```bash
   IG_ACCESS_TOKEN=eski_token python -m tester_automation.main --refresh-token
   ```
   Çıkan yeni token'ı GitHub secret'ına yapıştır.

> Not: Yorumlar her durumda okunur. DM'ler gelmezse Meta uygulamanın **Live** modda olması ve
> `instagram_business_manage_messages` için *Advanced Access* (uygulama incelemesi) isteyebilir.
> Sadece "Message Requests" (istek) klasöründeki DM'ler API'de görünmeyebilir. Mesajı kabul edince görünür.

### 3) Gmail uygulama şifresi (mail gönderimi)
1. Google hesabında 2 adımlı doğrulama açık olmalı.
2. https://myaccount.google.com/apppasswords → yeni şifre oluştur (ör. "tester bot") → 16 haneli şifreyi al.
3. Gmail günde en fazla ~500 mail gönderir; bu iş için fazlasıyla yeter.

### 4) Google Sheet (kayıt defteri)
1. https://console.cloud.google.com → yeni proje → **Google Sheets API**'yi etkinleştir.
2. **IAM → Hizmet hesapları → Oluştur** → *Anahtarlar → JSON anahtar ekle* → dosya iner.
3. Boş bir Google Sheet aç → **Paylaş** → hizmet hesabının mailini (`...@...iam.gserviceaccount.com`) **Düzenleyen** olarak ekle.
4. Sheet linkindeki `/d/<SHEET_ID>/edit` kısmı senin `SHEET_ID`'n.
   Bot ilk çalışmada `Testers` ve `Kaynaklar` sekmelerini kendisi oluşturur.

*(Sadece `directory` modu için:)* Aynı hizmet hesabına Workspace Admin'de **domain-wide delegation** ver,
kapsam `https://www.googleapis.com/auth/admin.directory.group.member`, Cloud'da **Admin SDK API**'yi aç.

### 5) GitHub'a ayarları gir
Repo → **Settings → Secrets and variables → Actions**

**Secrets** (gizli):

| Ad | Değer |
|---|---|
| `IG_ACCESS_TOKEN` | Instagram token'ı |
| `SMTP_USER` | Gönderen Gmail adresi |
| `SMTP_PASSWORD` | 16 haneli uygulama şifresi |
| `GOOGLE_SERVICE_ACCOUNT_JSON` | İnen JSON dosyasının **tüm içeriği** |
| `SHEET_ID` | Sheet id |

**Variables** (açık ayarlar):

| Ad | Örnek | Açıklama |
|---|---|---|
| `PLAY_PACKAGE_NAME` | `com.idriscan.ezanzamani` | **zorunlu** |
| `APP_NAME` | `Ezan Zamanı` | Mailde geçer |
| `GROUP_MODE` | `join_link` | veya `directory` |
| `GOOGLE_GROUP_JOIN_URL` | `https://groups.google.com/g/ezan-zamani-test` | join_link için zorunlu |
| `GOOGLE_GROUP_EMAIL` / `GOOGLE_ADMIN_EMAIL` | | sadece directory |
| `MAIL_FROM_NAME` | `İdriscan Ocakdan` | |
| `MAIL_SUBJECT` | `{app_name} test grubuna eklendin 🎉` | |
| `IGNORE_EMAILS` | `ben@gmail.com,is@...` | Kendi adreslerin, atlanır |
| `IG_HIDE_EMAIL_COMMENTS` | `true` | Mail yazılan yorumu gizler (önerilir) |
| `IG_COMMENT_REPLY` | `Mailini gönderdim @{username} 📩` | Boşsa yoruma cevap yazılmaz |
| `IG_DM_REPLY` | `Test davetini mailine yolladım @{username}, spam'e de bak 🙏` | Boşsa DM'e cevap yazılmaz |

### 6) Dene ve aç
1. **Actions → "Instagram -> Play test grubu" → Run workflow** (`dry_run` işaretli) → loglarda bulunan mailleri gör, hiçbir şey gönderilmez.
2. Doğruysa `dry_run` işaretini kaldırıp bir kez daha çalıştır. Sonrasında 15 dakikada bir kendisi çalışır.

> GitHub, 60 gün boyunca hiç commit olmayan repolarda zamanlanmış iş akışlarını durdurur. Durursa Actions sekmesinden tekrar **Enable** de.

---

## Mail metnini değiştirmek
`tester_automation/templates/davet.txt` dosyasını düzenle. Kullanılabilen alanlar:
`{username}`, `{email}`, `{app_name}`, `{optin_url}`, `{store_url}`, `{group_url}`, `{group_step}`.

## Kendi bilgisayarında çalıştırmak
```bash
pip install -r requirements.txt
cp .env.example .env   # doldur
set -a; source .env; set +a
python -m tester_automation.main --dry-run   # sadece göster
python -m tester_automation.main             # gerçek çalıştırma
python -m pytest -q tests
```
Yerelde kayıt `tester_state.json` dosyasına yazılır (gitignore'da, repoya gitmez).

## Nasıl çalışır?
- Son 15 gönderinin yorumları (yanıtlar dahil) ve son 25 DM konuşması taranır (`IG_MEDIA_LIMIT` ile değiştirilebilir).
- Kendi yorumların ve mesajların atlanır.
- Bakılan her yorum/mesaj id'si kaydedilir, bir daha işlenmez. Aynı mail farklı yerden gelse de tek mail gider.
- Bir kişide hata olursa (ör. mail gönderilemedi) kaydedilmez ve sonraki turda yeniden denenir.
