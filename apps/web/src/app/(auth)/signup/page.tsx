import type { Metadata } from "next";
import Link from "next/link";
import { SignupForm } from "./signup-form";
import { OAuthButtons } from "../oauth-buttons";

export const metadata: Metadata = { title: "Create account" };

export default function SignupPage() {
  return (
    <div className="space-y-6">
      <div className="space-y-1.5">
        <h1 className="font-display text-2xl font-semibold tracking-tight">Create your account</h1>
        <p className="text-sm text-fg-muted">Start with 100 free credits. No card required.</p>
      </div>
      <OAuthButtons next="/onboarding" />
      <SignupForm />
      <p className="text-center text-sm text-fg-muted">
        Already have an account?{" "}
        <Link href="/login" className="font-medium text-accent hover:underline">
          Sign in
        </Link>
      </p>
    </div>
  );
}
