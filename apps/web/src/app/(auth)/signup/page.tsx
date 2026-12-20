import type { Metadata } from "next";
import Link from "next/link";
import { SignupForm } from "./signup-form";
import { OAuthButtons } from "../oauth-buttons";
import { peekIdea } from "@/lib/pending-idea";
import { IdeaNote } from "../idea-note";

export const metadata: Metadata = { title: "Hesap oluştur" };

export default async function SignupPage() {
  const idea = await peekIdea();
  return (
    <div className="space-y-6">
      <div className="space-y-1.5">
        <h1 className="font-display text-2xl font-semibold tracking-tight">
          {idea ? "Uygulaman için son bir adım" : "Hesabını oluştur"}
        </h1>
        <p className="text-sm text-fg-muted">100 ücretsiz kredi ile başla. Kart gerekmez.</p>
      </div>
      {idea && <IdeaNote idea={idea} />}
      <OAuthButtons next="/start" />
      <SignupForm hasIdea={!!idea} />
      <p className="text-center text-sm text-fg-muted">
        Zaten hesabın var mı?{" "}
        <Link href="/login" className="font-medium text-accent hover:underline">
          Giriş yap
        </Link>
      </p>
    </div>
  );
}
