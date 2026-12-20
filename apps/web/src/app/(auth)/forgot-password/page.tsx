import type { Metadata } from "next";
import Link from "next/link";
import { ForgotForm } from "./forgot-form";

export const metadata: Metadata = { title: "Reset password" };

export default function ForgotPasswordPage() {
  return (
    <div className="space-y-6">
      <div className="space-y-1.5">
        <h1 className="font-display text-2xl font-semibold tracking-tight">Forgot your password?</h1>
        <p className="text-sm text-fg-muted">Enter your email and we&apos;ll send you a reset link.</p>
      </div>
      <ForgotForm />
      <p className="text-center text-sm text-fg-muted">
        <Link href="/login" className="font-medium text-accent hover:underline">Back to sign in</Link>
      </p>
    </div>
  );
}
