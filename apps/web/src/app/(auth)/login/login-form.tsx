"use client";

import Link from "next/link";
import { useActionState } from "react";
import { signIn } from "../actions";
import { Input, Label, FieldError } from "@/components/ui/input";
import { SubmitButton } from "@/components/ui/submit-button";
import { Alert } from "@/components/ui/alert";
import type { ActionState } from "@/lib/validation";

export function LoginForm({ next }: { next?: string }) {
  const [state, action] = useActionState<ActionState, FormData>(signIn, {});
  return (
    <form action={action} className="space-y-4" noValidate>
      {state.error && <Alert>{state.error}</Alert>}
      <input type="hidden" name="next" value={next ?? "/dashboard"} />
      <div>
        <Label htmlFor="email">E-posta</Label>
        <Input id="email" name="email" type="email" autoComplete="email" required
          aria-invalid={!!state.fieldErrors?.email} aria-describedby="email-error" />
        <FieldError id="email-error" messages={state.fieldErrors?.email} />
      </div>
      <div>
        <div className="flex items-center justify-between">
          <Label htmlFor="password">Şifre</Label>
          <Link href="/forgot-password" className="mb-1.5 text-xs text-accent hover:underline">
            Şifremi unuttum
          </Link>
        </div>
        <Input id="password" name="password" type="password" autoComplete="current-password" required
          aria-invalid={!!state.fieldErrors?.password} aria-describedby="password-error" />
        <FieldError id="password-error" messages={state.fieldErrors?.password} />
      </div>
      <SubmitButton size="lg" className="w-full" pendingText="Giriş yapılıyor…">
        Giriş yap
      </SubmitButton>
    </form>
  );
}
