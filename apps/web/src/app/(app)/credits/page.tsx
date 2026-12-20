import type { Metadata } from "next";
import Link from "next/link";
import { Gem } from "lucide-react";
import { getDashboardStats, listCreditTransactions } from "@/lib/data";
import { PageHeader } from "@/components/app/page-header";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { buttonClasses } from "@/components/ui/button";
import { cn, formatNumber } from "@/lib/utils";

export const metadata: Metadata = { title: "Krediler" };

const REASON_LABEL: Record<string, string> = {
  signup_bonus: "Hoş geldin bonusu",
  monthly_grant: "Aylık krediler",
  purchase: "Kredi satın alma",
  ai_generation: "Uygulama üretimi",
  ai_chat: "AI sohbeti",
  build: "Mobil build",
  refund: "İade",
  admin_adjustment: "Düzeltme",
};

const dateFmt = new Intl.DateTimeFormat("tr-TR", { dateStyle: "medium", timeStyle: "short" });

export default async function CreditsPage() {
  const [stats, txs] = await Promise.all([getDashboardStats(), listCreditTransactions(100)]);
  return (
    <div className="space-y-6">
      <PageHeader title="Krediler" description="NOVA uygulamanı planlarken, geliştirirken ve paketlerken kredi kullanır." />
      <div className="grid gap-4 md:grid-cols-3">
        <Card className="relative overflow-hidden p-6 md:col-span-2">
          <div className="nova-glow absolute inset-0 opacity-70" />
          <div className="relative">
            <p className="flex items-center gap-2 text-sm text-fg-muted"><Gem className="h-4 w-4 text-accent" /> Kullanılabilir bakiye</p>
            <p className="mt-2 font-display text-5xl font-semibold tracking-tight" data-testid="credit-balance">
              {formatNumber(stats.credit_balance)}
            </p>
            <p className="mt-2 text-sm text-fg-muted">{formatNumber(stats.credits_spent_30d)} son 30 günde kullanıldı</p>
          </div>
        </Card>
        <Card className="flex flex-col justify-between gap-4 p-6">
          <p className="text-sm text-fg-muted">Daha fazla krediye mi ihtiyacın var? Planını yükselterek aylık kredini artır.</p>
          <Link href="/subscription" className={buttonClasses("primary", "md", "w-full")}>Planları gör</Link>
        </Card>
      </div>

      <Card>
        <CardHeader><CardTitle>İşlem geçmişi</CardTitle></CardHeader>
        <CardContent>
          {txs.length === 0 ? (
            <p className="py-6 text-center text-sm text-fg-muted">Henüz işlem yok.</p>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-sm">
                <thead className="text-left text-xs text-fg-subtle">
                  <tr>
                    <th className="py-2 font-medium">Tarih</th>
                    <th className="py-2 font-medium">Açıklama</th>
                    <th className="py-2 text-right font-medium">Miktar</th>
                    <th className="py-2 text-right font-medium">Bakiye</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-border">
                  {txs.map((t) => (
                    <tr key={t.id} data-testid="credit-tx">
                      <td className="whitespace-nowrap py-3 text-fg-muted">{dateFmt.format(new Date(t.created_at))}</td>
                      <td className="py-3">{REASON_LABEL[t.reason] ?? t.reason}</td>
                      <td className={cn("py-3 text-right font-medium tabular-nums", t.amount > 0 ? "text-success" : "text-fg")}>
                        {t.amount > 0 ? "+" : ""}{formatNumber(t.amount)}
                      </td>
                      <td className="py-3 text-right tabular-nums text-fg-muted">{formatNumber(t.balance_after)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </CardContent>
      </Card>
    </div>
  );
}
