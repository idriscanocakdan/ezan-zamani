import { z } from "zod";
import type { Database } from "@/lib/database.types";

export type AssetKind = Database["public"]["Enums"]["asset_kind"];

/** iPhone screenshot sizes App Store Connect accepts (portrait; landscape is the swap). */
export const APPLE_IPHONE_SIZES: [number, number][] = [
  [1320, 2868], [1290, 2796], [1260, 2736], // 6.9"
  [1284, 2778], [1242, 2688],               // 6.5"
  [1242, 2208],                             // 5.5"
];

export function appleAcceptsScreenshot(w: number, h: number) {
  return APPLE_IPHONE_SIZES.some(([a, b]) => (w === a && h === b) || (w === b && h === a));
}

/** Google Play: each side 320–3840 px and the long side at most 2× the short side. */
export function googleAcceptsScreenshot(w: number, h: number) {
  const short = Math.min(w, h);
  const long = Math.max(w, h);
  return short >= 320 && long <= 3840 && long <= short * 2;
}

export type AssetCheck = { ok: true } | { ok: false; error: string };

export function validateAsset(kind: AssetKind, type: string, w: number, h: number): AssetCheck {
  if (type !== "image/png" && type !== "image/jpeg") return { ok: false, error: "Yalnızca PNG veya JPEG yükleyebilirsin." };
  switch (kind) {
    case "icon":
      if (type !== "image/png") return { ok: false, error: "Uygulama ikonu PNG olmalı." };
      if (w !== 1024 || h !== 1024) return { ok: false, error: `İkon 1024×1024 piksel olmalı (yüklenen: ${w}×${h}).` };
      return { ok: true };
    case "phone_screenshot":
    case "tablet_screenshot":
      if (!appleAcceptsScreenshot(w, h) && !googleAcceptsScreenshot(w, h)) {
        return { ok: false, error: `Bu boyut (${w}×${h}) iki mağaza tarafından da kabul edilmiyor.` };
      }
      return { ok: true };
    case "feature_graphic":
      if (w !== 1024 || h !== 500) return { ok: false, error: `Google Play tanıtım görseli 1024×500 olmalı (yüklenen: ${w}×${h}).` };
      return { ok: true };
  }
}

const optionalText = (max: number, label: string) =>
  z.string().trim().max(max, `${label} en fazla ${max} karakter olabilir`).transform((v) => (v === "" ? null : v));

const optionalHttpsUrl = (label: string) =>
  z
    .string()
    .trim()
    .max(2048)
    .refine((v) => v === "" || /^https:\/\/[^\s]+\.[^\s]+/.test(v), `${label} https:// ile başlayan geçerli bir adres olmalı`)
    .transform((v) => (v === "" ? null : v));

/** Mirrors the database constraints on app_configs so users get friendly, field-level errors. */
export const appIdentitySchema = z.object({
  app_name: z.string().trim().min(1, "Uygulama adı gerekli").max(30, "Uygulama adı en fazla 30 karakter olabilir"),
  ios_bundle_id: z
    .string()
    .trim()
    .refine((v) => v === "" || /^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$/.test(v), "Örnek biçim: com.sirketin.uygulama")
    .transform((v) => (v === "" ? null : v)),
  android_package: z
    .string()
    .trim()
    .refine((v) => v === "" || /^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*)+$/.test(v), "Örnek biçim: com.sirketin.uygulama")
    .transform((v) => (v === "" ? null : v)),
  version_name: z.string().trim().regex(/^\d{1,4}\.\d{1,4}\.\d{1,4}$/, "Sürüm 1.0.0 biçiminde olmalı"),
});

export const storeListingSchema = z.object({
  subtitle: optionalText(30, "Alt başlık"),
  short_description: optionalText(80, "Kısa açıklama"),
  description: optionalText(4000, "Açıklama"),
  keywords: optionalText(100, "Anahtar kelimeler"),
  promotional_text: optionalText(170, "Tanıtım metni"),
  release_notes: optionalText(4000, "Sürüm notları"),
  category: optionalText(50, "Kategori"),
  support_url: optionalHttpsUrl("Destek adresi"),
  privacy_policy_url: optionalHttpsUrl("Gizlilik politikası adresi"),
});
