/** Publish readiness: every item is computed from verified records, never from user claims. */

export type ReadinessInput = {
  testPassed: boolean;
  config: {
    app_name: string;
    ios_bundle_id: string | null;
    android_package: string | null;
    description: string | null;
    short_description: string | null;
    subtitle: string | null;
    keywords: string | null;
    category: string | null;
    support_url: string | null;
    privacy_policy_url: string | null;
    ios_signing_status: string;
    android_signing_status: string;
  } | null;
  assets: { kind: string }[];
  connections: { provider: "apple" | "google"; status: string }[];
  builds: { platform: "ios" | "android"; status: string }[];
};

export type ReadinessItem = { key: string; label: string; ok: boolean; hint: string };

export function publishReadiness(input: ReadinessInput): ReadinessItem[] {
  const c = input.config;
  const verified = (p: "apple" | "google") => input.connections.some((x) => x.provider === p && x.status === "verified");
  const signed = (s: string | undefined) => s === "ready" || s === "managed";
  const finished = (p: "ios" | "android") => input.builds.some((b) => b.platform === p && b.status === "finished");
  const screenshots = input.assets.filter((a) => a.kind === "phone_screenshot").length;

  return [
    { key: "test", label: "Uygulama test edildi", ok: input.testPassed, hint: "TEST aşaması başarıyla tamamlanmalı." },
    {
      key: "identity",
      label: "Uygulama kimliği",
      ok: !!(c?.app_name && c.ios_bundle_id && c.android_package),
      hint: "Uygulama adı, iOS bundle kimliği ve Android paket adı gerekli.",
    },
    {
      key: "listing",
      label: "Mağaza bilgileri",
      ok: !!(c?.subtitle && c.short_description && c.description && c.keywords && c.category && c.support_url && c.privacy_policy_url),
      hint: "Alt başlık, kısa ve uzun açıklama, anahtar kelimeler, kategori, destek ve gizlilik adresi gerekli.",
    },
    { key: "icon", label: "Uygulama ikonu", ok: input.assets.some((a) => a.kind === "icon"), hint: "1024×1024 PNG ikon yükle." },
    { key: "screenshots", label: "Ekran görüntüleri", ok: screenshots >= 2, hint: `En az 2 telefon ekran görüntüsü gerekli (${screenshots}/2).` },
    { key: "apple", label: "Apple geliştirici hesabı", ok: verified("apple"), hint: "Apple Developer hesabını bağla ve doğrula." },
    { key: "google", label: "Google Play geliştirici hesabı", ok: verified("google"), hint: "Google Play Console hesabını bağla ve doğrula." },
    {
      key: "signing",
      label: "Uygulama imzalama",
      ok: signed(c?.ios_signing_status) && signed(c?.android_signing_status),
      hint: "iOS sertifikaları ve Android anahtar deposu hazırlanmalı.",
    },
    { key: "builds", label: "Native build'ler", ok: finished("ios") && finished("android"), hint: "iOS (IPA) ve Android (AAB) build'leri tamamlanmalı." },
  ];
}
