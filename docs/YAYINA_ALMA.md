# NOVA AI'ı yayına alma — nova.idriscanocakdan.com

Bu rehber telefondan da uygulanabilir. Toplam süre 20–30 dakika.
Sıra önemli: **1 → 6**.

Neler gerekiyor: GitHub hesabı (var), ücretsiz bir **Supabase** hesabı,
ücretsiz bir **Vercel** hesabı ve `idriscanocakdan.com` alan adının DNS
ayarlarına erişim.

---

## 1. PR'ı birleştir (main dalına al)

Vercel ve veritabanı kurulumu `main` dalından çalışır.

1. https://github.com/idriscanocakdan/ezan-zamani/pull/1 adresini aç.
2. Testler (CI) yeşilse önce **Ready for review**, sonra **Merge pull request** → **Confirm merge**.

## 2. Supabase projesi oluştur

1. https://supabase.com → GitHub ile giriş yap → **New project**.
2. Ad: `nova-ai` · Bölge: **Central EU (Frankfurt)** · Bir **veritabanı şifresi** belirle ve bir yere kaydet.
3. Proje açılınca şu üç değeri not al:
   - **Project ID (ref):** Project Settings → General → *Project ID* (ör. `abcdefghijklmnopqrst`)
   - **URL:** Project Settings → Data API → *Project URL* (`https://<ref>.supabase.co`)
   - **Anahtarlar:** Project Settings → API Keys → *anon / publishable* anahtarı ve *service_role / secret* anahtarı
4. Erişim anahtarı: sağ üstte profil → **Account preferences → Access Tokens → Generate new token** (ad: `github-deploy`).

> `service_role` anahtarı ve veritabanı şifresi gizlidir; kimseyle paylaşma, sohbete yapıştırma.

## 3. Veritabanını tek tuşla kur (GitHub Actions)

1. GitHub'da depo → **Settings → Secrets and variables → Actions → New repository secret**.
   Şu üçünü ekle:

   | Ad | Değer |
   |---|---|
   | `SUPABASE_ACCESS_TOKEN` | 2.4'te oluşturduğun token |
   | `SUPABASE_PROJECT_ID` | Project ID (ref) |
   | `SUPABASE_DB_PASSWORD` | 2.2'deki veritabanı şifresi |

2. Depo → **Actions** → soldan **"Veritabanını kur / güncelle"** → **Run workflow** → **Run workflow**.
3. Yeşil tik gelince tablolar, güvenlik kuralları ve depolama alanı kurulmuştur.
   (Kırmızıysa hata mesajının ekran görüntüsünü bana gönder.)

İleride veritabanı değiştiğinde aynı düğmeye basman yeterli.

## 4. Supabase giriş ayarları

Supabase panelinde **Authentication**:

1. **URL Configuration**
   - Site URL: `https://nova.idriscanocakdan.com`
   - Redirect URLs → **Add URL**: `https://nova.idriscanocakdan.com/**`
2. **Sign In / Providers → Email**: *Confirm email* açık olsun.
3. **Emails → Templates** (iki şablonu Türkçe ve doğru bağlantıyla değiştir):
   - **Confirm signup** → Konu: `NOVA AI hesabını doğrula` → İçerik:
     `supabase/templates/confirmation.html` dosyasının tamamı.
   - **Reset password** → Konu: `NOVA AI şifre sıfırlama` → İçerik:
     `supabase/templates/recovery.html` dosyasının tamamı.

   Bu şablonlar önemli: doğrulama bağlantısı başka bir cihazda açılsa bile
   fikrin uygulamaya dönüşmesini sağlıyor.

> **E-posta sınırı:** Supabase'in yerleşik e-posta servisi saatte birkaç e-posta
> gönderir ve yalnızca proje ekibindeki adreslere (yani Supabase hesabını
> açtığın e-postaya) ulaşır. İlk denemede **kendi e-postanla** kayıt ol.
> Herkese açmadan önce Authentication → Emails → **SMTP Settings** bölümüne bir
> e-posta servisi (ör. Resend, Brevo) bağlanmalı.

## 5. Vercel'e yükle

1. https://vercel.com → **Continue with GitHub** → **Add New… → Project**.
2. `ezan-zamani` deposunu **Import** et. Vercel'in Claude ile aynı depoya erişmesi için GitHub izni isteyebilir; onayla.
3. **Root Directory:** `apps/web` (Edit → `apps/web` seç). Framework: Next.js (otomatik).
4. **Environment Variables** — şunları ekle:

   | Ad | Değer |
   |---|---|
   | `NEXT_PUBLIC_SUPABASE_URL` | `https://<ref>.supabase.co` |
   | `NEXT_PUBLIC_SUPABASE_ANON_KEY` | anon / publishable anahtar |
   | `SUPABASE_SERVICE_ROLE_KEY` | service_role / secret anahtar |
   | `NEXT_PUBLIC_SITE_URL` | `https://nova.idriscanocakdan.com` |

5. **Deploy**. Birkaç dakika sonra `https://<proje>.vercel.app` adresi açılır.

> Ortam değişkenlerinden birini sonradan değiştirirsen: Deployments → son
> deploy → **⋯ → Redeploy** (`NEXT_PUBLIC_` değerleri derleme sırasında okunur).

## 6. nova.idriscanocakdan.com alt alan adını bağla

1. Vercel'de proje → **Settings → Domains** → `nova.idriscanocakdan.com` yaz → **Add**.
2. Vercel bir **CNAME** kaydı gösterir. Alan adının DNS panelinde
   (alan adını nereden aldıysan: Natro, GoDaddy, İsimtescil, Cloudflare…) yeni kayıt ekle:

   | Tür | Ad / Host | Değer |
   |---|---|---|
   | `CNAME` | `nova` | Vercel'in gösterdiği değer (genelde `cname.vercel-dns.com`) |

   Cloudflare kullanıyorsan bulut simgesini **gri (DNS only)** yap.
3. Vercel'de alan adının yanında **Valid Configuration** yazınca (5 dk – birkaç saat)
   `https://nova.idriscanocakdan.com` hazır. SSL sertifikasını Vercel otomatik verir.

---

## Kontrol listesi — telefonda dene

1. `https://nova.idriscanocakdan.com` → fikrini yaz → **Hayalindeki uygulamayı oluştur**.
2. Kendi e-postan ve bir şifreyle kayıt ol.
3. Gelen e-postadaki **E-postamı doğrula** butonuna bas → uygulaman otomatik açılır.
4. **Yayınla** → uygulama kimliği, mağaza bilgileri, ikon (1024×1024 PNG) ve ekran görüntüleri.

Şu an çalışanlar: fikir girişi, kayıt / giriş / şifre sıfırlama, uygulamanın
oluşması, çalışma alanı, Yayınla ekranı, proje yönetimi, krediler.
Henüz olmayanlar: AI'ın planlayıp kod üretmesi (sıradaki aşama), canlı önizleme,
iOS/Android build ve mağazaya gönderim. Ekranlar bunları olmuş gibi göstermez.

Kendini yönetici yapmak için (Supabase → SQL Editor):

```sql
update public.profiles set role = 'admin' where email = 'senin@epostan.com';
```
