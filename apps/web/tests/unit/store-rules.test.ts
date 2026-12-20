import { describe, expect, it } from "vitest";
import {
  appIdentitySchema,
  appleAcceptsScreenshot,
  googleAcceptsScreenshot,
  storeListingSchema,
  validateAsset,
} from "@/lib/store-rules";

describe("validateAsset", () => {
  it("requires a 1024×1024 PNG icon", () => {
    expect(validateAsset("icon", "image/png", 1024, 1024)).toEqual({ ok: true });
    expect(validateAsset("icon", "image/png", 512, 512)).toEqual({ ok: false, error: "İkon 1024×1024 piksel olmalı (yüklenen: 512×512)." });
    expect(validateAsset("icon", "image/jpeg", 1024, 1024).ok).toBe(false);
  });
  it("accepts screenshot sizes at least one store accepts", () => {
    expect(validateAsset("phone_screenshot", "image/png", 1290, 2796).ok).toBe(true);
    expect(validateAsset("phone_screenshot", "image/jpeg", 1080, 1920).ok).toBe(true);
    expect(validateAsset("phone_screenshot", "image/png", 100, 100).ok).toBe(false);
    expect(validateAsset("phone_screenshot", "image/png", 1000, 3000).ok).toBe(false);
  });
  it("requires a 1024×500 feature graphic and rejects other types", () => {
    expect(validateAsset("feature_graphic", "image/png", 1024, 500).ok).toBe(true);
    expect(validateAsset("feature_graphic", "image/png", 1024, 512).ok).toBe(false);
    expect(validateAsset("icon", "image/gif", 1024, 1024).ok).toBe(false);
  });
});

describe("store screenshot rules", () => {
  it("Apple accepts exact device sizes in either orientation", () => {
    expect(appleAcceptsScreenshot(1320, 2868)).toBe(true);
    expect(appleAcceptsScreenshot(2868, 1320)).toBe(true);
    expect(appleAcceptsScreenshot(1080, 1920)).toBe(false);
  });
  it("Google accepts 320–3840 with an aspect of at most 2:1", () => {
    expect(googleAcceptsScreenshot(1080, 1920)).toBe(true);
    expect(googleAcceptsScreenshot(319, 600)).toBe(false);
    expect(googleAcceptsScreenshot(1080, 3841)).toBe(false);
    expect(googleAcceptsScreenshot(1000, 2001)).toBe(false);
  });
});

describe("appIdentitySchema", () => {
  const base = { app_name: "Kuaförüm", ios_bundle_id: "", android_package: "", version_name: "1.0.0" };
  it("accepts empty identifiers (filled later) and turns them into null", () => {
    expect(appIdentitySchema.parse(base)).toMatchObject({ ios_bundle_id: null, android_package: null });
  });
  it("validates bundle and package identifiers", () => {
    expect(appIdentitySchema.safeParse({ ...base, ios_bundle_id: "com.kuaforum.app", android_package: "com.kuaforum.app" }).success).toBe(true);
    expect(appIdentitySchema.safeParse({ ...base, ios_bundle_id: "kuaforum" }).success).toBe(false);
    expect(appIdentitySchema.safeParse({ ...base, android_package: "com.1kuafor.app" }).success).toBe(false);
  });
  it("enforces the 30 character App Store name limit and semver", () => {
    expect(appIdentitySchema.safeParse({ ...base, app_name: "x".repeat(31) }).success).toBe(false);
    expect(appIdentitySchema.safeParse({ ...base, version_name: "1.0" }).success).toBe(false);
  });
});

describe("storeListingSchema", () => {
  const empty = {
    subtitle: "", short_description: "", description: "", keywords: "", promotional_text: "",
    release_notes: "", category: "", support_url: "", privacy_policy_url: "",
  };
  it("maps empty fields to null", () => {
    expect(Object.values(storeListingSchema.parse(empty)).every((v) => v === null)).toBe(true);
  });
  it("enforces store length limits", () => {
    expect(storeListingSchema.safeParse({ ...empty, subtitle: "x".repeat(31) }).success).toBe(false);
    expect(storeListingSchema.safeParse({ ...empty, short_description: "x".repeat(81) }).success).toBe(false);
    expect(storeListingSchema.safeParse({ ...empty, keywords: "x".repeat(101) }).success).toBe(false);
  });
  it("requires https URLs", () => {
    expect(storeListingSchema.safeParse({ ...empty, support_url: "http://ornek.com" }).success).toBe(false);
    expect(storeListingSchema.safeParse({ ...empty, support_url: "javascript:alert(1)" }).success).toBe(false);
    expect(storeListingSchema.parse({ ...empty, support_url: "https://ornek.com/destek" }).support_url).toBe("https://ornek.com/destek");
  });
});
