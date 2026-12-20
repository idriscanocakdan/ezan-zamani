"use client";

import { useActionState } from "react";
import { MailCheck } from "lucide-react";
import { signUp } from "../actions";
import { Input, Label, FieldError } from "@/components/ui/input";
import { SubmitButton } from "@/components/ui/submit-button";
import { Alert } from "@/components/ui/alert";
import type { ActionState } from "@/lib/validation";

export function SignupForm() {
  const [state, action] = useActionState<ActionState, FormData>(signUp, {});

  if (state.ok) {
    return (
      <div className="space-y-4 rounded-2xl border border-border bg-bg-elevated p-6 text-center" data-testid="signup-success">
        <MailCheck className="mx-auto h-10 w-10 text-accent" />
        <h2 className="font-display text-lg font-semibold">Check your inbox</h2>
        <p className="text-sm text-fg-muted">{state.message}</p>
      </div>
    );
  }

  return (
    <form action={action} className="space-y-4" noValidate>
      {state.error && <Alert>{state.error}</Alert>}
      <div>
        <Label htmlFor="fullName">Full name</Label>
        <Input id="fullName" name="fullName" autoComplete="name" required
          aria-invalid={!!state.fieldErrors?.fullName} aria-describedby="fullName-error" />
        <FieldError id="fullName-error" messages={state.fieldErrors?.fullName} />
      </div>
      <div>
        <Label htmlFor="email">Email</Label>
        <Input id="email" name="email" type="email" autoComplete="email" required
          aria-invalid={!!state.fieldErrors?.email} aria-describedby="email-error" />
        <FieldError id="email-error" messages={state.fieldErrors?.email} />
      </div>
      <div>
        <Label htmlFor="password">Password</Label>
        <Input id="password" name="password" type="password" autoComplete="new-password" required
          aria-invalid={!!state.fieldErrors?.password} aria-describedby="password-error password-hint" />
        <FieldError id="password-error" messages={state.fieldErrors?.password} />
        {!state.fieldErrors?.password && (
          <p id="password-hint" className="mt-1.5 text-xs text-fg-subtle">At least 8 characters, with a letter and a number.</p>
        )}
      </div>
      <SubmitButton size="lg" className="w-full" pendingText="Creating account…">
        Create account
      </SubmitButton>
      <p className="text-xs text-fg-subtle">By continuing you agree to the Terms of Service and Privacy Policy.</p>
    </form>
  );
}
