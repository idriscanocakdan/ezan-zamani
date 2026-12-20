import { redirect } from "next/navigation";
import { getDashboardStats, getProfile, requireUser } from "@/lib/data";
import { SidebarContent, type ShellUser } from "@/components/app/sidebar";
import { MobileHeader } from "@/components/app/mobile-header";
import { MobileTabBar } from "@/components/app/nav-link";

const PLAN_NAMES: Record<string, string> = { free: "Free", pro: "Pro", business: "Business" };

export default async function AppLayout({ children }: { children: React.ReactNode }) {
  const user = await requireUser();
  const [profile, stats] = await Promise.all([getProfile(), getDashboardStats()]);
  if (!profile.onboarded_at) redirect("/onboarding");

  const shellUser: ShellUser = {
    name: profile.full_name || user.email?.split("@")[0] || "Maker",
    email: profile.email,
    avatarUrl: profile.avatar_url,
    credits: stats.credit_balance ?? 0,
    planName: PLAN_NAMES[stats.plan_id] ?? stats.plan_id,
  };

  return (
    <div className="min-h-dvh lg:grid lg:grid-cols-[264px_1fr]">
      <aside className="sticky top-0 hidden h-dvh overflow-y-auto border-r border-border bg-bg-subtle/60 lg:block">
        <SidebarContent user={shellUser} />
      </aside>
      <div className="min-w-0 overflow-x-clip">
        <MobileHeader user={shellUser} />
        <main className="mx-auto w-full max-w-6xl px-4 pb-28 pt-6 sm:px-8 lg:pb-12 lg:pt-10">{children}</main>
      </div>
      <MobileTabBar />
    </div>
  );
}
