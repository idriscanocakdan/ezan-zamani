import type { Metadata } from "next";
import { LayoutTemplate } from "lucide-react";
import { PageHeader } from "@/components/app/page-header";
import { Card } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";

export const metadata: Metadata = { title: "Şablonlar" };

const PLANNED = ["E-ticaret", "Emlak", "Sosyal medya", "Randevu", "Restoran", "Eğitim", "Finans paneli", "Spor & fitness", "Verimlilik", "AI sohbet botu", "CRM", "Portfolyo"];

export default function TemplatesPage() {
  return (
    <div>
      <PageHeader title="Şablonlar" description="Fikrini daha da hızlı hayata geçiren, çalışır durumda başlangıç uygulamaları." />
      <Card className="mb-6 flex items-start gap-4 p-5">
        <LayoutTemplate className="mt-0.5 h-5 w-5 shrink-0 text-accent" />
        <p className="text-sm text-fg-muted">
          Şablonlar gerçek, çalışan başlangıç projeleridir; bu yüzden geliştirme ve önizleme motoruyla birlikte
          yayına girecekler. O zamana kadar bunlardan birini ana sayfada kendi cümlelerinle anlatman yeterli.
        </p>
      </Card>
      <ul className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4">
        {PLANNED.map((name) => (
          <li key={name}>
            <Card className="flex items-center justify-between p-4">
              <span className="text-sm font-medium">{name}</span>
              <Badge>Yakında</Badge>
            </Card>
          </li>
        ))}
      </ul>
    </div>
  );
}
