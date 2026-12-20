"use client";

import { useActionState } from "react";
import { completeOnboarding } from "./actions";
import { Input, Label, FieldError } from "@/components/ui/input";
import { SubmitButton } from "@/components/ui/submit-button";
import { Alert } from "@/components/ui/alert";
import type { ActionState } from "@/lib/validation";

export function OnboardingForm({ defaultName }: { defaultName: string }) {
  const [state, action] = useActionState<ActionState, FormData>(completeOnboarding, {});
  return (
    <form action={action} className="space-y-4">
      {state.error && <Alert>{state.error}</Alert>}
      <div>
        <Label htmlFor="fullName">What should we call you?</Label>
        <Input id="fullName" name="fullName" defaultValue={defaultName} autoFocus maxLength={120} aria-invalid={!!state.fieldErrors?.fullName} />
        <FieldError messages={state.fieldErrors?.fullName} />
      </div>
      <SubmitButton size="lg" className="w-full" pendingText="Setting up…">
        Enter NOVA
      </SubmitButton>
    </form>
  );
}
