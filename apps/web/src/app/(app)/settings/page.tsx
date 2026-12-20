import type { Metadata } from "next";
import Link from "next/link";
import { getProfile } from "@/lib/data";
import { PageHeader } from "@/components/app/page-header";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { ThemeToggle } from "@/components/theme-toggle";
import { buttonClasses } from "@/components/ui/button";
import { signOut } from "@/app/(auth)/actions";
import { ProfileForm } from "./profile-form";

export const metadata: Metadata = { title: "Settings" };

export default async function SettingsPage() {
  const profile = await getProfile();
  return (
    <div className="max-w-2xl space-y-6">
      <PageHeader title="Settings" />
      <Card>
        <CardHeader><CardTitle>Profile</CardTitle></CardHeader>
        <CardContent><ProfileForm fullName={profile.full_name ?? ""} email={profile.email} /></CardContent>
      </Card>
      <Card>
        <CardHeader><CardTitle>Appearance</CardTitle></CardHeader>
        <CardContent className="flex items-center justify-between gap-4">
          <p className="text-sm text-fg-muted">Choose light, dark, or follow your system.</p>
          <ThemeToggle />
        </CardContent>
      </Card>
      <Card>
        <CardHeader><CardTitle>Security</CardTitle></CardHeader>
        <CardContent className="flex flex-wrap items-center justify-between gap-4">
          <p className="text-sm text-fg-muted">Change your password via a secure email link.</p>
          <div className="flex gap-2">
            <Link href="/forgot-password" className={buttonClasses("outline")}>Reset password</Link>
            <form action={signOut}><button className={buttonClasses("secondary")}>Sign out</button></form>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
