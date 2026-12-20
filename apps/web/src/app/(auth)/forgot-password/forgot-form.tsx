"use client";

import { useActionState } from "react";
import { requestPasswordReset } from "../actions";
import { Input, Label, FieldError } from "@/components/ui/input";
import { SubmitButton } from "@/components/ui/submit-button";
import { Alert } from "@/components/ui/alert";
import type { ActionState } from "@/lib/validation";

export function ForgotForm() {
  const [state, action] = useActionState<ActionState, FormData>(requestPasswordReset, {});
  if (state.ok) return <Alert tone="success">{state.message}</Alert>;
  return (
    <form action={action} className="space-y-4" noValidate>
      {state.error && <Alert>{state.error}</Alert>}
      <div>
        <Label htmlFor="email">E-posta</Label>
        <Input id="email" name="email" type="email" autoComplete="email" required aria-invalid={!!state.fieldErrors?.email} />
        <FieldError messages={state.fieldErrors?.email} />
      </div>
      <SubmitButton size="lg" className="w-full" pendingText="Gönderiliyor…">
        Sıfırlama bağlantısı gönder
      </SubmitButton>
    </form>
  );
}
