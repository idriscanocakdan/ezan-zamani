import type { Metadata } from "next";
import { Check } from "lucide-react";
import { getSubscription, listPlans } from "@/lib/data";
import { PageHeader } from "@/components/app/page-header";
import { Card } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { cn, formatNumber } from "@/lib/utils";

export const metadata: Metadata = { title: "Abonelik" };

const FEATURE_LABELS: Record<string, string> = {
  advanced_models: "Gelişmiş AI modelleri",
  code_export: "Kaynak kodu dışa aktarma",
  mobile_builds: "iOS ve Android build'leri",
  team: "Ekip çalışması",
  priority: "Öncelikli işleme",
};

const money = (cents: number) =>
  new Intl.NumberFormat("tr-TR", { style: "currency", currency: "USD", maximumFractionDigits: 0 }).format(cents / 100);

export default async function SubscriptionPage() {
  const [plans, sub] = await Promise.all([listPlans(), getSubscription()]);
  return (
    <div>
      <PageHeader title="Abonelik" description="Planlar, sınırlar ve fiyatlar NOVA yönetim panelinden yönetilir." />
      <div className="grid gap-4 lg:grid-cols-3">
        {plans.map((plan) => {
          const current = sub?.plan_id === plan.id;
          const features = (plan.features ?? {}) as Record<string, boolean>;
          return (
            <Card key={plan.id} className={cn("flex flex-col p-6", current && "border-accent ring-4 ring-[var(--ring)]")} data-testid={`plan-${plan.id}`}>
              <div className="flex items-center justify-between">
                <h2 className="font-display text-lg font-semibold">{plan.name}</h2>
                {current && <Badge tone="accent">Mevcut plan</Badge>}
              </div>
              <p className="mt-1 text-sm text-fg-muted">{plan.description}</p>
              <p className="mt-5 font-display text-4xl font-semibold">
                {money(plan.price_monthly_cents)}
                <span className="text-sm font-normal text-fg-muted"> / ay</span>
              </p>
              <ul className="mt-6 flex-1 space-y-2.5 text-sm">
                <li className="flex gap-2"><Check className="h-4 w-4 shrink-0 text-success" />Ayda {formatNumber(plan.monthly_credits)} kredi</li>
                <li className="flex gap-2"><Check className="h-4 w-4 shrink-0 text-success" />{plan.max_active_projects} aktif uygulamaya kadar</li>
                {Object.entries(FEATURE_LABELS).map(([key, label]) =>
                  features[key] ? (
                    <li key={key} className="flex gap-2"><Check className="h-4 w-4 shrink-0 text-success" />{label}</li>
                  ) : null,
                )}
              </ul>
              <Button className="mt-6 w-full" variant={current ? "outline" : "primary"} disabled>
                {current ? "Mevcut planın" : "Yükselt"}
              </Button>
            </Card>
          );
        })}
      </div>
      <p className="mt-6 text-sm text-fg-subtle">
        Online ödeme henüz bağlı değil. Ödeme altyapısı devreye girene kadar plan yükseltme kapalıdır ve
        hiçbir ücret alınamaz.
      </p>
    </div>
  );
}
