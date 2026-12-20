import type { Metadata } from "next";
import { Compass } from "lucide-react";
import { PageHeader } from "@/components/app/page-header";
import { Card } from "@/components/ui/card";

export const metadata: Metadata = { title: "Keşfet" };

export default function ExplorePage() {
  return (
    <div>
      <PageHeader title="Keşfet" description="NOVA ile yapılıp yayınlanan uygulamalar." />
      <Card className="flex flex-col items-center gap-2 px-6 py-16 text-center">
        <Compass className="h-8 w-8 text-fg-subtle" />
        <p className="font-medium">Henüz yayınlanan uygulama yok</p>
        <p className="max-w-md text-sm text-fg-muted">
          Mağazada yayında olduğu doğrulanan ve sahibinin paylaşmayı seçtiği uygulamalar burada görünecek.
        </p>
      </Card>
    </div>
  );
}
