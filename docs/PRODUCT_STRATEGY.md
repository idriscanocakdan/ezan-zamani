# NOVA AI — Ürün Stratejisi

> **Fikrini yaz → Uygulaman hazır olsun → Yayınla.**

NOVA bir kod editörü değildir. NOVA, bir fikri **çalışan ve mağazada yayınlanabilir**
bir uygulamaya dönüştüren bir üretim hattıdır. Kullanıcı kod yazmaz, teknik karar
vermez; ne istediğini anlatır. Geri kalan her şey NOVA'nın işidir.

Bu belge, ürünle ilgili **her** tasarım, mimari ve geliştirme kararının referansıdır.
Bir özellik bu vaade hizmet etmiyorsa yapılmaz; vaadi yavaşlatıyorsa kaldırılır.

---

## 1. Kuzey yıldızı

**Fikirden yayına giden en kısa yol.**

| Metrik | Tanım | Neden |
|---|---|---|
| **İlk önizlemeye süre** (TTFP) | Fikrin gönderilmesinden çalışan önizlemenin açılmasına kadar geçen süre | Vaadin "Uygulaman hazır olsun" kısmının ölçüsü |
| **Kullanıcı adımı sayısı** | Fikirden önizlemeye kadar kullanıcının yaptığı tıklama/cevap sayısı | "En az adım" önceliğinin ölçüsü |
| **Fikir → Önizleme oranı** | Önizlemesi çalışan projelerin, oluşturulan projelere oranı | Üretim hattının güvenilirliği |
| **Önizleme → Yayın oranı** | Mağazada *doğrulanmış* yayına ulaşan projelerin oranı | Vaadin "Yayınla" kısmının ölçüsü |

Hedef: yeni bir kullanıcı **fikrini yazdıktan sonra en fazla 3 kısa cevapla** çalışan bir
önizlemeye ulaşmalı.

## 2. Ürün ilkeleri

1. **Kullanıcıdan teknik bilgi istenmez.** Platform, framework, veritabanı, kimlik
   doğrulama yöntemi gibi kararları AI verir. Kullanıcıya yalnızca *ürünle* ilgili
   sorular sorulur ("Kullanıcılar giriş yapsın mı?" — "Supabase mi Firebase mi?" değil).
2. **Tek ana eylem.** Her ekranda bir birincil buton vardır. Ana ekranda bu
   **"Hayalindeki uygulamayı oluştur"** butonudur.
3. **Konuşma, kodun önündedir.** Geliştirme ekranının merkezi AI ile sohbettir.
   Kaynak kod, veritabanı ve sürüm geçmişi gerçektir ve her zaman erişilebilirdir,
   ama ikincil sekmelerdedir.
4. **Kanıt yoksa başarı yoktur.** Hiçbir aşama, sunucu tarafından doğrulanmış kanıt
   olmadan "tamamlandı" gösterilmez. Bu kural arayüzde değil **veritabanında** uygulanır
   (bkz. §5).
5. **Sahte ilerleme yoktur.** İlerleme göstergeleri yalnızca gerçek iş akışı kayıtlarından
   (`pipeline_runs`) beslenir. Henüz çalışmayan bir özellik "hazırlanıyor" diye
   gösterilir, taklit edilmez.
6. **Varsayılanlar akıllıdır.** AI bir soruyu sormak yerine makul bir varsayılan
   seçebiliyorsa, seçer ve bunu planda açıkça belirtir; kullanıcı istediği an değiştirir.
7. **Her şey geri alınabilir.** Her AI değişikliği bir sürüm oluşturur; kullanıcı
   tek tıkla önceki sürüme döner. Bu, kullanıcının korkmadan denemesini sağlar.

## 3. Ana akış: 8 aşama

Her proje aşağıdaki aşamalardan sırayla geçer. Kullanıcı aşamaları *yönetmez*;
ilerlemeyi izler ve gerektiğinde cevap verir.

| # | Aşama | Kim yapar | Kullanıcının rolü | Bitti sayılması için gereken **kanıt** |
|---|---|---|---|---|
| 1 | **IDEA** — Fikir | Kullanıcı | Fikrini doğal dille yazar | Proje + ilk mesaj kaydı |
| 2 | **PLAN** — Planlama | AI | En fazla 3 netleştirme sorusunu cevaplar, planı onaylar | Onaylanmış plan (`project_plans.approved_at`) |
| 3 | **BUILD** — Geliştirme | AI ajanı | İzler | Proje dosyaları + sürüm kaydı + bağımlılık kurulumu başarılı |
| 4 | **PREVIEW** — Önizleme | Sandbox | Uygulamayı dener | Önizleme URL'si sağlık kontrolünden HTTP 200 döndü |
| 5 | **REPAIR** — Onarım | AI ajanı | Gerekirse sorunu kendi cümleleriyle anlatır | Yakalanan hata → düzeltme → yeniden derleme başarılı |
| 6 | **TEST** — Test | Test çalıştırıcı | Raporu görür | Fonksiyonel test raporu, başarısız test = 0 |
| 7 | **PACKAGE** — Paketleme | EAS Build | Mağaza hesaplarını bağlar | Bitmiş build + indirilebilir artefakt (IPA/AAB) |
| 8 | **PUBLISH** — Yayın | Mağaza API'leri | Mağaza bilgilerini kontrol eder, "Gönder"e basar | Mağazanın gönderim kimliği; "Yayında" için mağaza sayfasının doğrulanması |

### Aşama ayrıntıları

**1. IDEA.** Tek bir metin alanı. Platform seçimi, şablon zorunluluğu, form yok.
Ziyaretçi ana sayfada fikrini yazıp **kayıt olmadan önce** gönderebilir; fikir hesap
oluşturulduktan sonra otomatik olarak ilk projeye dönüşür (ara ekran yok).

**2. PLAN.** AI fikri analiz eder ve kullanıcıya sade bir plan sunar:
- *Ekranlar* (ör. Giriş, İlan listesi, İlan detayı, Randevu al, Profil)
- *Özellikler* (ör. filtreleme, favoriler, randevu, bildirim)
- *Veri* (ör. İlanlar, Randevular, Kullanıcılar) — teknik terim olmadan
- *Platformlar* (web / iOS / Android — AI fikre göre önerir)
- *Teknik mimari* — kullanıcıya özet, ajana tam şartname

Netleştirme soruları kuralları: en fazla 3 soru, her biri **seçenekli** ve önerilen
cevap işaretli; cevaplanmayan sorular için varsayılan kullanılır. Kullanıcı
"Planı onayla ve oluştur" ile tek adımda BUILD'e geçer.

**3. BUILD.** AI ajanı onaylı plana göre gerçek kod üretir: frontend (Expo / React
Native + web), backend (veritabanı tabloları, güvenlik politikaları, sunucu
fonksiyonları), kimlik doğrulama. Her dosya `project_files` tablosunda, her tur
`project_versions` tablosunda saklanır.

**4. PREVIEW.** Uygulama izole bir sandbox'ta çalıştırılır. Masaüstü ve telefon
görünümü, yenileme, yeni sekmede açma, hata konsolu ve build logları.

**5. REPAIR.** Derleme veya çalışma zamanı hataları otomatik yakalanır, ilgili
bağlamla AI'a gönderilir, düzeltilir ve yeniden doğrulanır. Sınırlı sayıda denemeden
sonra başarısız olursa kullanıcıya dürüstçe ve sade bir dille bildirilir.

**6. TEST.** Plandaki her ana kullanıcı akışı için otomatik fonksiyonel test
(gerçek tarayıcı/simülatör) çalışır. Rapor kullanıcıya anlaşılır biçimde gösterilir.

**7. PACKAGE.** iOS ve Android native build'leri EAS Build ile, **kullanıcının kendi**
Apple ve Google geliştirici hesaplarıyla hazırlanır: uygulama adı, bundle/paket
kimliği, sürüm, imzalama, ikon ve açılış ekranı.

**8. PUBLISH.** Yayın ekranı yönetir:
- Apple ve Google geliştirici hesabı bağlantıları (doğrulama durumu ile)
- Uygulama kimliği ve imzalama durumu
- Mağaza görselleri (ikon, ekran görüntüleri) — boyut kontrolü sunucuda
- Metadata (ad, alt başlık, açıklama, anahtar kelimeler, gizlilik URL'si...) — mağaza
  sınırları veritabanında uygulanır
- Build durumu ve gönderim takibi (TestFlight / App Store, Internal / Production)
- Bir **yayına hazırlık kontrol listesi**: eksik olan her şey tek bakışta

## 4. Ekranlar

| Ekran | Amaç | Birincil eylem |
|---|---|---|
| Tanıtım sayfası | Vaadi anlatmak, fikri hemen almak | Hayalindeki uygulamayı oluştur |
| Kayıt / giriş | En kısa sürede içeri almak (e-posta + şifre veya Google/Apple) | Hesap oluştur |
| Ana sayfa | Yeni fikir almak; mevcut uygulamalara dönmek | Hayalindeki uygulamayı oluştur |
| Uygulama çalışma alanı | AI ile konuşarak geliştirmek; 8 aşamalı ilerlemeyi görmek | Mesaj gönder / aşamadaki eylem |
| Yayın ekranı | Mağazaya çıkış | Yayına hazırlığı tamamla → Gönder |
| Uygulamalarım, Krediler, Abonelik, Ayarlar, Yardım | Destekleyici | — |

**Kaldırılan / sadeleştirilen** (vaade aykırı olduğu için):
- Ana sayfadaki **platform seçici** → platformu AI planlar.
- Ayrı **"Uygulama Oluştur"** sayfası → ana sayfanın kendisi oluşturma ekranıdır.
- Kayıt formundaki **ad alanı** ve ayrı **hoş geldin/onboarding** ekranı → sıfır ara adım.
- Ana sayfadaki 4 istatistik kartı → ikincil bilgi; tek CTA'nın önüne geçmez.

## 5. "Kanıt yoksa başarı yok" — nasıl garanti ediliyor

Arayüz başarıyı **yalnızca veritabanındaki doğrulanmış kayıtlardan** okur ve
veritabanı sahte başarıyı reddeder:

- Projenin `stage` ve `status` alanlarını yalnızca güvenilir sunucu süreçleri
  değiştirebilir; istemci "hazır" veya "yayında" yazamaz.
- `pipeline_runs`: `succeeded` durumu boş olmayan `evidence` (ör. önizleme URL'si + HTTP
  200, test raporu) ve bitiş zamanı olmadan kaydedilemez.
- `mobile_builds`: `finished` durumu, EAS build kimliği ve indirilebilir artefakt
  olmadan kaydedilemez.
- `store_submissions`: `preparing` dışındaki her durum mağazanın gönderim kimliğini
  ister; **`live`** durumu ayrıca mağaza sayfası URL'si ve bizim yaptığımız
  doğrulamanın zamanını ister. Bitmemiş veya yanlış platformdaki bir build gönderilemez.
- İstemci AI mesajı (`assistant`) yazamaz; AI cevapları yalnızca sunucudan gelir.
- Mağaza hesap bağlantıları yalnızca sunucu tarafından, doğrulama sonrası kaydedilir;
  sırlar Supabase Vault'ta tutulur ve istemciye hiçbir zaman okunmaz.

Bu kuralların tamamı `supabase/tests/database/` altındaki testlerle doğrulanır.

## 6. Mimari karar özeti

| Karar | Gerekçe |
|---|---|
| Üretilen uygulamalar **Expo (React Native) + web** ile | Tek kod tabanından iOS, Android ve web; EAS ile mağaza build'i |
| Üretilen uygulamaların backend'i **Supabase** | Veritabanı + kimlik doğrulama + depolama tek yerde; RLS ile güvenli varsayılanlar |
| AI katmanı **modelden bağımsız** (Claude, OpenAI, ...) | Aşamaya göre en uygun model; sağlayıcı kesintisine dayanıklılık |
| Kod yürütme **ayrı sandbox servisinde** | Üretilen kod asla ana sunucuda çalışmaz |
| İlerleme **`pipeline_runs` tablosundan** | Tek doğruluk kaynağı; sahte ilerleme imkânsız |
| Arayüz dili **Türkçe** (i18n altyapısı sonraki aşamada) | Hedef kitlenin dili; vaat metni Türkçe |

Ayrıntılar: [ARCHITECTURE.md](./ARCHITECTURE.md). Yol haritası: [ROADMAP.md](./ROADMAP.md).
