"use client";

import { useActionState } from "react";
import { updatePassword } from "../actions";
import { Input, Label, FieldError } from "@/components/ui/input";
import { SubmitButton } from "@/components/ui/submit-button";
import { Alert } from "@/components/ui/alert";
import type { ActionState } from "@/lib/validation";

export function ResetForm() {
  const [state, action] = useActionState<ActionState, FormData>(updatePassword, {});
  return (
    <form action={action} className="space-y-4" noValidate>
      {state.error && <Alert>{state.error}</Alert>}
      <div>
        <Label htmlFor="password">Yeni şifre</Label>
        <Input id="password" name="password" type="password" autoComplete="new-password" required aria-invalid={!!state.fieldErrors?.password} />
        <FieldError messages={state.fieldErrors?.password} />
      </div>
      <div>
        <Label htmlFor="confirm">Yeni şifre (tekrar)</Label>
        <Input id="confirm" name="confirm" type="password" autoComplete="new-password" required aria-invalid={!!state.fieldErrors?.confirm} />
        <FieldError messages={state.fieldErrors?.confirm} />
      </div>
      <SubmitButton size="lg" className="w-full" pendingText="Kaydediliyor…">
        Şifreyi güncelle
      </SubmitButton>
    </form>
  );
}
