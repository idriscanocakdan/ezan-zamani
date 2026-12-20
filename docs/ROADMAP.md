# NOVA AI — Yol Haritası

Yol haritası, ürün vaadindeki 8 aşamaya göre sıralanmıştır
([PRODUCT_STRATEGY.md](./PRODUCT_STRATEGY.md)). Öncelik: **fikirden çalışan
önizlemeye** giden yolu uçtan uca açmak; sonra paketleme ve yayın.

Durum: ✅ tamamlandı ve test edildi · 🔜 sıradaki · ⏳ planlandı

## Temel (Faz 1) ✅
- ✅ Monorepo, Next.js web uygulaması, Supabase şeması ve göçler
- ✅ Kimlik doğrulama: e-posta (doğrulamalı), şifre sıfırlama, Google/Apple altyapısı
- ✅ Kredi defteri, planlar, abonelik kayıtları; her tabloda RLS

## Vaat hizalaması ✅
- ✅ 8 aşamalı iş akışı veri modeli: `stage`, `pipeline_runs` (kanıt zorunlu),
  `project_messages`, `project_plans`
- ✅ Yayın veri modeli: mağaza hesapları, uygulama kimliği/metadata (mağaza
  sınırları DB'de), mağaza görselleri, build'ler, gönderimler (doğrulama zorunlu)
- ✅ Türkçe arayüz; tek CTA'lı ana sayfa; kayıt öncesi fikir alma; ara ekransız kayıt
- ✅ Konuşma öncelikli çalışma alanı + 8 aşamalı ilerleme göstergesi
- ✅ Yayın ekranı: hazırlık kontrol listesi, uygulama kimliği ve metadata düzenleme,
  sunucu tarafında boyutu doğrulanan mağaza görseli yükleme, build/gönderim takibi

## 1 → 2: IDEA → PLAN 🔜
- `packages/ai`: modelden bağımsız arayüz, Claude + OpenAI adaptörleri, akış (streaming)
- Fikir analizi → en fazla 3 seçenekli netleştirme sorusu → plan (`project_plans`)
- Planı onaylama; AI çağrısı başına kredi düşümü, bakiye ön kontrolü, hız sınırı
- Gerekli: `ANTHROPIC_API_KEY` ve/veya `OPENAI_API_KEY`

## 3 → 4: BUILD → PREVIEW ⏳
- Dosya araçlarıyla çalışan AI ajanı; her tur bir sürüm
- Sandbox çalıştırıcı servisi (izole konteyner, kaynak/süre sınırı) + önizleme proxy'si
- Masaüstü/telefon önizleme, hata konsolu, build logları

## 5 → 6: REPAIR → TEST ⏳
- Hata yakalama → AI onarım döngüsü (sınırlı deneme) → yeniden doğrulama
- Plan akışlarından otomatik fonksiyonel testler, kullanıcıya sade rapor
- Sürüm geçmişi arayüzü, geri yükleme, ZIP dışa aktarma, GitHub bağlantısı

## 7 → 8: PACKAGE → PUBLISH ⏳
- Apple (App Store Connect API anahtarı) ve Google (Play servis hesabı) bağlantı
  sihirbazı; sırlar Vault'ta; bağlantı doğrulaması
- EAS Build entegrasyonu: imzalama, sürüm yönetimi, IPA/AAB
- TestFlight / Play Internal → Production gönderimi ve durum takibi; "Yayında" yalnızca
  mağaza doğrulandıktan sonra

## Destekleyici ⏳
- Şablonlar (12 kategori, gerçek başlangıç projeleri), Keşfet galerisi
- Ödeme sağlayıcısı + imzalı webhook'lar, aylık kredi yüklemesi
- Yönetici paneli, i18n, gözlemlenebilirlik, yük ve güvenlik testleri
