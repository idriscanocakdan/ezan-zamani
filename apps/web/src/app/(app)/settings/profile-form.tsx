"use client";

import { useActionState } from "react";
import { updateProfile } from "./actions";
import { Input, Label, FieldError } from "@/components/ui/input";
import { SubmitButton } from "@/components/ui/submit-button";
import { Alert } from "@/components/ui/alert";
import type { ActionState } from "@/lib/validation";

export function ProfileForm({ fullName, email }: { fullName: string; email: string }) {
  const [state, action] = useActionState<ActionState, FormData>(updateProfile, {});
  return (
    <form action={action} className="space-y-4">
      {state.error && <Alert>{state.error}</Alert>}
      {state.ok && <Alert tone="success">{state.message}</Alert>}
      <div>
        <Label htmlFor="fullName">Ad soyad</Label>
        <Input id="fullName" name="fullName" defaultValue={fullName} maxLength={120} aria-invalid={!!state.fieldErrors?.fullName} />
        <FieldError messages={state.fieldErrors?.fullName} />
      </div>
      <div>
        <Label htmlFor="email">E-posta</Label>
        <Input id="email" value={email} disabled readOnly />
      </div>
      <SubmitButton pendingText="Kaydediliyor…">Değişiklikleri kaydet</SubmitButton>
    </form>
  );
}
