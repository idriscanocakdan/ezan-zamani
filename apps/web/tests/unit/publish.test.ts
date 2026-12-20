import { describe, expect, it } from "vitest";
import { publishReadiness, type ReadinessInput } from "@/lib/publish";

const completeConfig = {
  app_name: "Kuaförüm",
  ios_bundle_id: "com.kuaforum.app",
  android_package: "com.kuaforum.app",
  description: "Randevu al.",
  short_description: "Randevu al",
  subtitle: "Randevu",
  keywords: "kuaför,randevu",
  category: "Yaşam tarzı",
  support_url: "https://kuaforum.app/destek",
  privacy_policy_url: "https://kuaforum.app/gizlilik",
  ios_signing_status: "managed",
  android_signing_status: "ready",
};

const ready: ReadinessInput = {
  testPassed: true,
  config: completeConfig,
  assets: [{ kind: "icon" }, { kind: "phone_screenshot" }, { kind: "phone_screenshot" }],
  connections: [{ provider: "apple", status: "verified" }, { provider: "google", status: "verified" }],
  builds: [{ platform: "ios", status: "finished" }, { platform: "android", status: "finished" }],
};

const failing = (input: ReadinessInput) => publishReadiness(input).filter((i) => !i.ok).map((i) => i.key);

describe("publishReadiness", () => {
  it("is fully ready only when everything is verified", () => {
    expect(failing(ready)).toEqual([]);
  });

  it("a new project is ready for nothing", () => {
    expect(failing({ testPassed: false, config: null, assets: [], connections: [], builds: [] })).toEqual([
      "test", "identity", "listing", "icon", "screenshots", "apple", "google", "signing", "builds",
    ]);
  });

  it("a connected but unverified account does not count", () => {
    expect(failing({ ...ready, connections: [{ provider: "apple", status: "pending" }, { provider: "google", status: "verified" }] })).toEqual(["apple"]);
  });

  it("builds that are queued, building or failed do not count", () => {
    for (const status of ["queued", "building", "failed", "canceled"]) {
      expect(failing({ ...ready, builds: [{ platform: "ios", status }, { platform: "android", status: "finished" }] })).toEqual(["builds"]);
    }
  });

  it("needs two screenshots and signing on both platforms", () => {
    expect(failing({ ...ready, assets: [{ kind: "icon" }, { kind: "phone_screenshot" }] })).toEqual(["screenshots"]);
    expect(failing({ ...ready, config: { ...completeConfig, android_signing_status: "missing" } })).toEqual(["signing"]);
  });
});
