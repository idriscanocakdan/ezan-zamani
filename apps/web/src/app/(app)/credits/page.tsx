import type { Metadata } from "next";
import Link from "next/link";
import { Gem } from "lucide-react";
import { getDashboardStats, listCreditTransactions } from "@/lib/data";
import { PageHeader } from "@/components/app/page-header";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { buttonClasses } from "@/components/ui/button";
import { cn, formatNumber } from "@/lib/utils";

export const metadata: Metadata = { title: "Credits" };

const REASON_LABEL: Record<string, string> = {
  signup_bonus: "Welcome bonus",
  monthly_grant: "Monthly credits",
  purchase: "Credit purchase",
  ai_generation: "App generation",
  ai_chat: "AI chat",
  build: "Mobile build",
  refund: "Refund",
  admin_adjustment: "Adjustment",
};

const dateFmt = new Intl.DateTimeFormat("en-US", { dateStyle: "medium", timeStyle: "short" });

export default async function CreditsPage() {
  const [stats, txs] = await Promise.all([getDashboardStats(), listCreditTransactions(100)]);
  return (
    <div className="space-y-6">
      <PageHeader title="Credits" description="Credits are used when NOVA generates code, chats, and builds apps." />
      <div className="grid gap-4 md:grid-cols-3">
        <Card className="relative overflow-hidden p-6 md:col-span-2">
          <div className="nova-glow absolute inset-0 opacity-70" />
          <div className="relative">
            <p className="flex items-center gap-2 text-sm text-fg-muted"><Gem className="h-4 w-4 text-accent" /> Available balance</p>
            <p className="mt-2 font-display text-5xl font-semibold tracking-tight" data-testid="credit-balance">
              {formatNumber(stats.credit_balance)}
            </p>
            <p className="mt-2 text-sm text-fg-muted">{formatNumber(stats.credits_spent_30d)} used in the last 30 days</p>
          </div>
        </Card>
        <Card className="flex flex-col justify-between gap-4 p-6">
          <p className="text-sm text-fg-muted">Need more credits? Upgrade for a larger monthly allowance.</p>
          <Link href="/subscription" className={buttonClasses("primary", "md", "w-full")}>View plans</Link>
        </Card>
      </div>

      <Card>
        <CardHeader><CardTitle>Transaction history</CardTitle></CardHeader>
        <CardContent>
          {txs.length === 0 ? (
            <p className="py-6 text-center text-sm text-fg-muted">No transactions yet.</p>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-sm">
                <thead className="text-left text-xs text-fg-subtle">
                  <tr>
                    <th className="py-2 font-medium">Date</th>
                    <th className="py-2 font-medium">Description</th>
                    <th className="py-2 text-right font-medium">Amount</th>
                    <th className="py-2 text-right font-medium">Balance</th>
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
