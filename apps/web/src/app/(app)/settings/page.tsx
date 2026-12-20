import type { Metadata } from "next";
import Link from "next/link";
import { getProfile } from "@/lib/data";
import { PageHeader } from "@/components/app/page-header";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { ThemeToggle } from "@/components/theme-toggle";
import { buttonClasses } from "@/components/ui/button";
import { signOut } from "@/app/(auth)/actions";
import { ProfileForm } from "./profile-form";

export const metadata: Metadata = { title: "Ayarlar" };

export default async function SettingsPage() {
  const profile = await getProfile();
  return (
    <div className="max-w-2xl space-y-6">
      <PageHeader title="Ayarlar" />
      <Card>
        <CardHeader><CardTitle>Profil</CardTitle></CardHeader>
        <CardContent><ProfileForm fullName={profile.full_name ?? ""} email={profile.email} /></CardContent>
      </Card>
      <Card>
        <CardHeader><CardTitle>Görünüm</CardTitle></CardHeader>
        <CardContent className="flex items-center justify-between gap-4">
          <p className="text-sm text-fg-muted">Açık, koyu ya da sistem ayarını seç.</p>
          <ThemeToggle />
        </CardContent>
      </Card>
      <Card>
        <CardHeader><CardTitle>Güvenlik</CardTitle></CardHeader>
        <CardContent className="flex flex-wrap items-center justify-between gap-4">
          <p className="text-sm text-fg-muted">Şifreni güvenli bir e-posta bağlantısıyla değiştir.</p>
          <div className="flex gap-2">
            <Link href="/forgot-password" className={buttonClasses("outline")}>Şifreyi sıfırla</Link>
            <form action={signOut}><button className={buttonClasses("secondary")}>Çıkış yap</button></form>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
