import type { Metadata } from "next";
import Link from "next/link";
import { LoginForm } from "./login-form";
import { OAuthButtons } from "../oauth-buttons";
import { Alert } from "@/components/ui/alert";
import { safeRedirectPath } from "@/lib/routes";
import { peekIdea } from "@/lib/pending-idea";
import { IdeaNote } from "../idea-note";

export const metadata: Metadata = { title: "Giriş yap" };

export default async function LoginPage({ searchParams }: { searchParams: Promise<Record<string, string | undefined>> }) {
  const sp = await searchParams;
  const next = safeRedirectPath(sp.next);
  const idea = await peekIdea();
  return (
    <div className="space-y-6">
      <div className="space-y-1.5">
        <h1 className="font-display text-2xl font-semibold tracking-tight">Tekrar hoş geldin</h1>
        <p className="text-sm text-fg-muted">Kaldığın yerden devam et.</p>
      </div>
      {idea && <IdeaNote idea={idea} />}
      {sp.error && <Alert>{sp.error.slice(0, 200)}</Alert>}
      <OAuthButtons next={idea ? "/start" : next} />
      <LoginForm next={next} />
      <p className="text-center text-sm text-fg-muted">
        NOVA&apos;da yeni misin?{" "}
        <Link href="/signup" className="font-medium text-accent hover:underline">
          Hesap oluştur
        </Link>
      </p>
    </div>
  );
}
