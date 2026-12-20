import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { Bot, Code2, Rocket } from "lucide-react";
import { getProfile } from "@/lib/data";
import { Logo } from "@/components/logo";
import { Card } from "@/components/ui/card";
import { OnboardingForm } from "./onboarding-form";

export const metadata: Metadata = { title: "Welcome" };

export default async function OnboardingPage() {
  const profile = await getProfile();
  if (profile.onboarded_at) redirect("/dashboard");

  return (
    <div className="relative flex min-h-dvh items-center justify-center px-4 py-12">
      <div className="nova-glow pointer-events-none absolute inset-x-0 top-0 h-96" />
      <Card className="relative w-full max-w-md space-y-6 p-8">
        <Logo />
        <div className="space-y-1.5">
          <h1 className="font-display text-2xl font-semibold tracking-tight">Your account is ready 🎉</h1>
          <p className="text-sm text-fg-muted">You have 100 free credits to start building.</p>
        </div>
        <ol className="space-y-3 text-sm">
          {[
            { Icon: Bot, text: "Describe the app you want in plain language" },
            { Icon: Code2, text: "NOVA plans and writes the code, database and auth" },
            { Icon: Rocket, text: "Preview it live, refine it by chatting, then ship" },
          ].map(({ Icon, text }, i) => (
            <li key={text} className="flex items-center gap-3">
              <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-accent-soft text-accent">
                <Icon className="h-4 w-4" />
              </span>
              <span><span className="text-fg-subtle">{i + 1}.</span> {text}</span>
            </li>
          ))}
        </ol>
        <OnboardingForm defaultName={profile.full_name ?? ""} />
      </Card>
    </div>
  );
}
