import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowLeft, Check, Circle, ShieldCheck, Trash2 } from "lucide-react";
import { z } from "zod";
import { getProject, getPublishData, requireUser, type StoreConnection } from "@/lib/data";
import { createClient } from "@/lib/supabase/server";
import { publishReadiness } from "@/lib/publish";
import { appleAcceptsScreenshot, googleAcceptsScreenshot } from "@/lib/store-rules";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { IdentityForm, ListingForm } from "@/components/publish/forms";
import { AssetUploader } from "@/components/publish/asset-uploader";
import { deleteStoreAsset } from "./actions";
import { timeAgo } from "@/lib/utils";

export const metadata: Metadata = { title: "Yayınla" };

const CONNECTION_LABEL: Record<string, { text: string; tone: "success" | "warning" | "danger" | "neutral" }> = {
  verified: { text: "Doğrulandı", tone: "success" },
  pending_verification: { text: "Doğrulanıyor", tone: "warning" },
  invalid: { text: "Geçersiz", tone: "danger" },
  revoked: { text: "Kaldırıldı", tone: "danger" },
};

const SIGNING_LABEL: Record<string, string> = {
  not_configured: "Hazırlanmadı",
  managed: "NOVA tarafından yönetiliyor",
  ready: "Hazır",
  invalid: "Geçersiz",
};

const BUILD_LABEL: Record<string, string> = { queued: "Sırada", in_progress: "Derleniyor", finished: "Tamamlandı", errored: "Hata", canceled: "İptal" };
const SUBMISSION_LABEL: Record<string, string> = {
  preparing: "Hazırlanıyor", submitted: "Gönderildi", in_review: "İncelemede", approved: "Onaylandı",
  rejected: "Reddedildi", live: "Yayında", failed: "Başarısız",
};
const TRACK_LABEL: Record<string, string> = { testflight: "TestFlight", app_store: "App Store", internal: "Dahili test", closed: "Kapalı test", production: "Üretim" };

const ACCOUNTS: { provider: "apple" | "google"; name: string; needs: string[] }[] = [
  {
    provider: "apple",
    name: "Apple Developer",
    needs: ["Ücretli Apple Developer Program üyeliği", "App Store Connect API anahtarı (Issuer ID, Key ID, .p8 dosyası)"],
  },
  {
    provider: "google",
    name: "Google Play Console",
    needs: ["Google Play geliştirici hesabı", "Play Console'a yetkili servis hesabı (JSON anahtarı)"],
  },
];

export default async function PublishPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  if (!z.uuid().safeParse(id).success) notFound();
  const user = await requireUser();
  const project = await getProject(id);
  if (!project) notFound();

  const data = await getPublishData(id);
  if (!data.config) notFound();
  const config = data.config;
  const readiness = publishReadiness({
    testPassed: data.testPassed,
    config,
    assets: data.assets,
    connections: data.connections,
    builds: data.builds,
  });
  const done = readiness.filter((r) => r.ok).length;
  const allReady = done === readiness.length;

  const supabase = await createClient();
  const signed = data.assets.length
    ? (await supabase.storage.from("project-assets").createSignedUrls(data.assets.map((a) => a.storage_path), 3600)).data ?? []
    : [];
  const urlFor = (path: string) => signed.find((s) => s.path === path)?.signedUrl ?? undefined;
  const icon = data.assets.find((a) => a.kind === "icon");
  const screenshots = data.assets.filter((a) => a.kind === "phone_screenshot");
  const connection = (p: "apple" | "google"): StoreConnection | undefined => data.connections.find((c) => c.provider === p);

  return (
    <div className="mx-auto max-w-4xl space-y-6">
      <Link href={`/projects/${id}`} className="inline-flex items-center gap-1.5 text-sm text-fg-muted hover:text-fg">
        <ArrowLeft className="h-4 w-4" /> {project.name}
      </Link>
      <div className="space-y-1">
        <h1 className="font-display text-2xl font-semibold tracking-tight sm:text-3xl">Yayınla</h1>
        <p className="text-sm text-fg-muted">App Store ve Google Play&apos;e çıkış için gereken her şey tek yerde.</p>
      </div>

      {/* Readiness */}
      <Card data-testid="readiness">
        <CardHeader>
          <CardTitle>Yayına hazırlık</CardTitle>
          <span className="text-sm font-medium tabular-nums text-fg-muted" data-testid="readiness-count">{done}/{readiness.length}</span>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="h-2 overflow-hidden rounded-full bg-bg-subtle">
            <div className="nova-gradient h-full rounded-full transition-all" style={{ width: `${(done / readiness.length) * 100}%` }} />
          </div>
          <ul className="grid gap-2 sm:grid-cols-2">
            {readiness.map((r) => (
              <li key={r.key} className="flex items-start gap-2.5 text-sm" data-testid={`ready-${r.key}`} data-ok={r.ok}>
                {r.ok ? <Check className="mt-0.5 h-4 w-4 shrink-0 text-success" /> : <Circle className="mt-0.5 h-4 w-4 shrink-0 text-fg-subtle" />}
                <span>
                  <span className={r.ok ? "" : "font-medium"}>{r.label}</span>
                  {!r.ok && <span className="block text-xs text-fg-subtle">{r.hint}</span>}
                </span>
              </li>
            ))}
          </ul>
          <div className="flex flex-col gap-2 border-t border-border pt-4 sm:flex-row sm:items-center sm:justify-between">
            <p className="text-xs text-fg-subtle">
              {allReady
                ? "Her şey hazır."
                : "Gönderim, tüm maddeler doğrulandığında açılır. Bir uygulama, mağaza onu gerçekten yayınladığını doğrulamadan “Yayında” görünmez."}
            </p>
            <Button className="shrink-0 whitespace-nowrap" disabled={!allReady} data-testid="submit-to-stores">Mağazalara gönder</Button>
          </div>
        </CardContent>
      </Card>

      {/* Accounts */}
      <Card>
        <CardHeader><CardTitle>Geliştirici hesapları</CardTitle></CardHeader>
        <CardContent className="grid gap-3 sm:grid-cols-2">
          {ACCOUNTS.map((acc) => {
            const c = connection(acc.provider);
            const label = c ? CONNECTION_LABEL[c.status] : null;
            return (
              <div key={acc.provider} className="space-y-3 rounded-xl border border-border p-4" data-testid={`account-${acc.provider}`}>
                <div className="flex items-center justify-between">
                  <p className="font-semibold">{acc.name}</p>
                  {label ? <Badge tone={label.tone}>{label.text}</Badge> : <Badge>Bağlı değil</Badge>}
                </div>
                {c?.account_label && <p className="text-sm">{c.account_label}</p>}
                {c?.last_error && <p className="text-xs text-danger">{c.last_error}</p>}
                <ul className="space-y-1 text-xs text-fg-muted">
                  {acc.needs.map((n) => <li key={n}>• {n}</li>)}
                </ul>
                <Button variant="outline" size="sm" className="w-full" disabled>
                  Hesabı bağla
                </Button>
                <p className="flex items-start gap-1.5 text-[11px] text-fg-subtle">
                  <ShieldCheck className="mt-px h-3.5 w-3.5 shrink-0" />
                  Anahtarlar şifreli kasada saklanır, sana veya tarayıcıya geri gösterilmez. Bağlantı sihirbazı PAKETLEME
                  aşamasıyla birlikte açılacak.
                </p>
              </div>
            );
          })}
        </CardContent>
      </Card>

      {/* Identity & signing */}
      <Card>
        <CardHeader><CardTitle>Uygulama kimliği ve imzalama</CardTitle></CardHeader>
        <CardContent className="space-y-5">
          <IdentityForm projectId={id} config={config} />
          <div className="grid gap-3 border-t border-border pt-4 text-sm sm:grid-cols-3">
            <div><p className="text-xs text-fg-subtle">Build numarası</p><p className="font-medium">{config.build_number}</p></div>
            <div><p className="text-xs text-fg-subtle">iOS imzalama</p><p className="font-medium" data-testid="ios-signing">{SIGNING_LABEL[config.ios_signing_status]}</p></div>
            <div><p className="text-xs text-fg-subtle">Android imzalama</p><p className="font-medium">{SIGNING_LABEL[config.android_signing_status]}</p></div>
          </div>
        </CardContent>
      </Card>

      {/* Assets */}
      <Card>
        <CardHeader><CardTitle>Mağaza görselleri</CardTitle></CardHeader>
        <CardContent className="space-y-5">
          <div>
            <p className="mb-2 text-sm font-medium">Uygulama ikonu <span className="font-normal text-fg-subtle">· 1024×1024 PNG</span></p>
            <div className="flex items-start gap-3">
              {icon && (
                <figure className="relative" data-testid="asset-icon">
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img src={urlFor(icon.storage_path)} alt="Uygulama ikonu" className="h-28 w-28 rounded-[22%] border border-border object-cover" />
                </figure>
              )}
              <AssetUploader projectId={id} userId={user.id} kind="icon" label={icon ? "İkonu değiştir" : "İkon yükle"} className="w-28" />
            </div>
          </div>
          <div>
            <p className="mb-2 text-sm font-medium">
              Telefon ekran görüntüleri <span className="font-normal text-fg-subtle">· en az 2, en fazla 8</span>
            </p>
            <ul className="grid grid-cols-3 gap-3 sm:grid-cols-5">
              {screenshots.map((s) => (
                <li key={s.id} className="space-y-1" data-testid="asset-screenshot">
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img src={urlFor(s.storage_path)} alt="Ekran görüntüsü" className="aspect-[9/19] w-full rounded-lg border border-border object-cover" />
                  <div className="flex items-center justify-between gap-1">
                    <span className="text-[10px] text-fg-subtle">
                      {appleAcceptsScreenshot(s.width, s.height) ? "iOS ✓" : "iOS ✗"} · {googleAcceptsScreenshot(s.width, s.height) ? "Play ✓" : "Play ✗"}
                    </span>
                    <form action={deleteStoreAsset}>
                      <input type="hidden" name="id" value={s.id} />
                      <input type="hidden" name="projectId" value={id} />
                      <button aria-label="Ekran görüntüsünü sil" className="rounded p-0.5 text-fg-subtle hover:text-danger"><Trash2 className="h-3.5 w-3.5" /></button>
                    </form>
                  </div>
                </li>
              ))}
              {screenshots.length < 8 && (
                <li><AssetUploader projectId={id} userId={user.id} kind="phone_screenshot" label="Ekran görüntüsü ekle" className="aspect-[9/19]" /></li>
              )}
            </ul>
            <p className="mt-2 text-xs text-fg-subtle">
              App Store için 1320×2868 veya 1290×2796 gibi iPhone boyutları; Google Play için uzun kenarı kısa kenarın en fazla 2 katı olan görseller.
            </p>
          </div>
        </CardContent>
      </Card>

      {/* Metadata */}
      <Card>
        <CardHeader><CardTitle>Mağaza bilgileri</CardTitle></CardHeader>
        <CardContent><ListingForm projectId={id} config={config} /></CardContent>
      </Card>

      {/* Builds */}
      <Card>
        <CardHeader><CardTitle>Build durumu</CardTitle></CardHeader>
        <CardContent>
          {data.builds.length === 0 ? (
            <p className="text-sm text-fg-muted" data-testid="builds-empty">
              Henüz native build yok. iOS (IPA) ve Android (AAB) build&apos;leri, uygulama test edildikten sonra PAKETLEME aşamasında
              senin geliştirici hesaplarınla hazırlanır.
            </p>
          ) : (
            <ul className="divide-y divide-border text-sm">
              {data.builds.map((b) => (
                <li key={b.id} className="flex flex-wrap items-center justify-between gap-2 py-2.5">
                  <span className="font-medium">{b.platform === "ios" ? "iOS" : "Android"} · {b.version_name} ({b.build_number})</span>
                  <span className="flex items-center gap-2">
                    <Badge tone={b.status === "finished" ? "success" : b.status === "errored" ? "danger" : "accent"}>{BUILD_LABEL[b.status]}</Badge>
                    {b.status === "finished" && b.artifact_url && <a href={b.artifact_url} className="text-xs text-accent hover:underline">İndir</a>}
                    <span className="text-xs text-fg-subtle">{timeAgo(b.created_at)}</span>
                  </span>
                </li>
              ))}
            </ul>
          )}
        </CardContent>
      </Card>

      {/* Submissions */}
      <Card>
        <CardHeader><CardTitle>Gönderim takibi</CardTitle></CardHeader>
        <CardContent>
          {data.submissions.length === 0 ? (
            <p className="text-sm text-fg-muted" data-testid="submissions-empty">Henüz mağazaya gönderim yapılmadı.</p>
          ) : (
            <ul className="divide-y divide-border text-sm">
              {data.submissions.map((s) => (
                <li key={s.id} className="flex flex-wrap items-center justify-between gap-2 py-2.5">
                  <span className="font-medium">{s.store === "apple" ? "App Store" : "Google Play"} · {TRACK_LABEL[s.track]}</span>
                  <span className="flex items-center gap-2">
                    <Badge tone={s.status === "live" ? "success" : s.status === "rejected" || s.status === "failed" ? "danger" : "accent"}>
                      {SUBMISSION_LABEL[s.status]}
                    </Badge>
                    {s.status === "live" && s.store_url && <a href={s.store_url} target="_blank" rel="noopener noreferrer" className="text-xs text-accent hover:underline">Mağazada gör</a>}
                    {s.status_checked_at && <span className="text-xs text-fg-subtle">kontrol: {timeAgo(s.status_checked_at)}</span>}
                  </span>
                </li>
              ))}
            </ul>
          )}
        </CardContent>
      </Card>
    </div>
  );
}
