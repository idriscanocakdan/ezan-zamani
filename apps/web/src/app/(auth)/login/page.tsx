import type { Metadata } from "next";
import Link from "next/link";
import { LoginForm } from "./login-form";
import { OAuthButtons } from "../oauth-buttons";
import { Alert } from "@/components/ui/alert";
import { safeRedirectPath } from "@/lib/routes";

export const metadata: Metadata = { title: "Sign in" };

export default async function LoginPage({ searchParams }: { searchParams: Promise<Record<string, string | undefined>> }) {
  const sp = await searchParams;
  const next = safeRedirectPath(sp.next);
  return (
    <div className="space-y-6">
      <div className="space-y-1.5">
        <h1 className="font-display text-2xl font-semibold tracking-tight">Welcome back</h1>
        <p className="text-sm text-fg-muted">Sign in to keep building.</p>
      </div>
      {sp.error && <Alert>{sp.error.slice(0, 200)}</Alert>}
      <OAuthButtons next={next} />
      <LoginForm next={next} />
      <p className="text-center text-sm text-fg-muted">
        New to NOVA?{" "}
        <Link href="/signup" className="font-medium text-accent hover:underline">
          Create an account
        </Link>
      </p>
    </div>
  );
}
