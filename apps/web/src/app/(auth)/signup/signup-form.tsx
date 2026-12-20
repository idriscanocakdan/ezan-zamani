"use client";

import { useActionState } from "react";
import { MailCheck } from "lucide-react";
import { signUp } from "../actions";
import { Input, Label, FieldError } from "@/components/ui/input";
import { SubmitButton } from "@/components/ui/submit-button";
import { Alert } from "@/components/ui/alert";
import type { ActionState } from "@/lib/validation";

export function SignupForm({ hasIdea }: { hasIdea: boolean }) {
  const [state, action] = useActionState<ActionState, FormData>(signUp, {});

  if (state.ok) {
    return (
      <div className="space-y-4 rounded-2xl border border-border bg-bg-elevated p-6 text-center" data-testid="signup-success">
        <MailCheck className="mx-auto h-10 w-10 text-accent" />
        <h2 className="font-display text-lg font-semibold">Gelen kutunu kontrol et</h2>
        <p className="text-sm text-fg-muted">{state.message}</p>
      </div>
    );
  }

  return (
    <form action={action} className="space-y-4" noValidate>
      {state.error && <Alert>{state.error}</Alert>}
      <div>
        <Label htmlFor="email">E-posta</Label>
        <Input id="email" name="email" type="email" autoComplete="email" required
          aria-invalid={!!state.fieldErrors?.email} aria-describedby="email-error" />
        <FieldError id="email-error" messages={state.fieldErrors?.email} />
      </div>
      <div>
        <Label htmlFor="password">Şifre</Label>
        <Input id="password" name="password" type="password" autoComplete="new-password" required
          aria-invalid={!!state.fieldErrors?.password} aria-describedby="password-error password-hint" />
        <FieldError id="password-error" messages={state.fieldErrors?.password} />
        {!state.fieldErrors?.password && (
          <p id="password-hint" className="mt-1.5 text-xs text-fg-subtle">En az 8 karakter; bir harf ve bir rakam içersin.</p>
        )}
      </div>
      <SubmitButton size="lg" className="w-full" pendingText="Hesap oluşturuluyor…">
        {hasIdea ? "Hesap oluştur ve uygulamamı yap" : "Hesap oluştur"}
      </SubmitButton>
      <p className="text-xs text-fg-subtle">Devam ederek Kullanım Koşulları&apos;nı ve Gizlilik Politikası&apos;nı kabul etmiş olursun.</p>
    </form>
  );
}
