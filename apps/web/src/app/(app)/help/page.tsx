import type { Metadata } from "next";
import { PageHeader } from "@/components/app/page-header";
import { Card } from "@/components/ui/card";

export const metadata: Metadata = { title: "Yardım" };

const FAQ = [
  { q: "Nasıl uygulama oluştururum?", a: "Ana sayfadaki alana fikrini kendi cümlelerinle yaz ve “Hayalindeki uygulamayı oluştur”a bas. Platform, teknoloji ya da veritabanı seçmen gerekmez; bunlara NOVA karar verir, gerekirse sana birkaç kısa soru sorar." },
  { q: "Fikirden yayına hangi adımlar var?", a: "Fikir → Plan → Geliştirme → Önizleme → Onarım → Test → Paketleme → Yayın. Uygulamanın çalışma alanındaki ilerleme çubuğu her adımın gerçek durumunu gösterir. Bir adım ancak sunucu tarafından doğrulandığında “Tamamlandı” olur." },
  { q: "Kod yazmam gerekiyor mu?", a: "Hayır. NOVA ile konuşarak değişiklik istersin. Yine de uygulamanın gerçek kaynak kodu, veritabanı ve sürüm geçmişi her zaman çalışma alanında erişilebilir." },
  { q: "Uygulamam App Store ve Google Play'de nasıl yayınlanır?", a: "Yayınla ekranında Apple ve Google geliştirici hesaplarını bağlar, mağaza görsellerini ve bilgilerini tamamlarsın. Native build'ler senin hesaplarınla hazırlanır. Mağaza uygulamanı gerçekten yayınladığını doğrulamadan NOVA hiçbir zaman “Yayında” göstermez." },
  { q: "Neden kendi geliştirici hesabım gerekiyor?", a: "Apple ve Google, uygulamaların geliştiricinin kendi hesabından yayınlanmasını şart koşar. Uygulama senin adına ve senin mülkiyetinde yayınlanır." },
  { q: "Krediler nedir?", a: "Krediler AI kullanımını ölçer. Planlama, geliştirme, sohbet ve native build işlemleri kredi harcar. Bakiyen ve tüm hareketler Krediler sayfasında görünür." },
  { q: "Kaç uygulamam olabilir?", a: "Her planın bir aktif uygulama sınırı vardır (Ücretsiz: 3). Arşivdeki uygulamalar sayılmaz." },
  { q: "Uygulamam gizli mi?", a: "Evet. Her uygulama veritabanı seviyesindeki erişim kurallarıyla korunur; yalnızca senin hesabın görebilir ve değiştirebilir." },
];

export default function HelpPage() {
  return (
    <div className="max-w-3xl">
      <PageHeader title="Yardım" description="Sık sorulan sorular." />
      <div className="space-y-3">
        {FAQ.map((item) => (
          <Card key={item.q} className="p-0">
            <details className="group p-5">
              <summary className="cursor-pointer list-none font-medium marker:hidden">
                <span className="flex items-center justify-between gap-4">
                  {item.q}
                  <span className="text-fg-subtle transition-transform group-open:rotate-45">+</span>
                </span>
              </summary>
              <p className="mt-3 text-sm text-fg-muted">{item.a}</p>
            </details>
          </Card>
        ))}
      </div>
    </div>
  );
}
