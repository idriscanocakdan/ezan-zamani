import { describe, expect, it } from "vitest";
import {
  createProjectSchema,
  pendingIdeaSchema,
  projectNameFromPrompt,
  renameProjectSchema,
  resetPasswordSchema,
  signUpSchema,
} from "@/lib/validation";
import { friendlyDbError } from "@/lib/errors";

describe("signUpSchema", () => {
  it("asks only for email and password; normalises email", () => {
    const r = signUpSchema.parse({ email: " Ada@Example.COM ", password: "gizli123" });
    expect(r).toEqual({ email: "ada@example.com", password: "gizli123", idea: undefined });
  });
  it("carries a pending idea through signup", () => {
    const r = signUpSchema.parse({ email: "a@b.co", password: "gizli123", idea: "  Kuaför randevu uygulaması  " });
    expect(r.idea).toBe("Kuaför randevu uygulaması");
  });
  it.each(["kisa1", "sadeceharf", "12345678", "a".repeat(80) + "1"])("rejects weak password %s", (password) => {
    expect(signUpSchema.safeParse({ email: "a@b.co", password }).success).toBe(false);
  });
  it("accepts Turkish letters in passwords", () => {
    expect(signUpSchema.safeParse({ email: "a@b.co", password: "şğüçöı1234" }).success).toBe(true);
  });
  it("rejects invalid email with a Turkish message", () => {
    const r = signUpSchema.safeParse({ email: "nope", password: "gizli123" });
    expect(r.success).toBe(false);
    expect(r.error?.issues[0].message).toBe("Geçerli bir e-posta adresi gir");
  });
});

describe("pendingIdeaSchema", () => {
  it("drops ideas that are too short instead of failing signup", () => {
    expect(pendingIdeaSchema.parse("kısa")).toBeUndefined();
    expect(pendingIdeaSchema.parse(undefined)).toBeUndefined();
  });
});

describe("resetPasswordSchema", () => {
  it("requires matching passwords", () => {
    const r = resetPasswordSchema.safeParse({ password: "gizli123", confirm: "gizli124" });
    expect(r.success).toBe(false);
    expect(r.error?.issues[0].message).toBe("Şifreler eşleşmiyor");
  });
});

describe("createProjectSchema", () => {
  it("needs only the idea — no platform or technical choices", () => {
    expect(createProjectSchema.parse({ idea: " Emlak ilan uygulaması " })).toEqual({ idea: "Emlak ilan uygulaması" });
  });
  it("rejects too-short and too-long ideas", () => {
    expect(createProjectSchema.safeParse({ idea: "selam" }).success).toBe(false);
    expect(createProjectSchema.safeParse({ idea: "x".repeat(8001) }).success).toBe(false);
  });
});

describe("renameProjectSchema", () => {
  it("requires a uuid id", () => {
    expect(renameProjectSchema.safeParse({ id: "1", name: "x" }).success).toBe(false);
    expect(renameProjectSchema.safeParse({ id: "8c2f8a41-2f1e-4f6b-9a3e-2b8c1c2d3e4f", name: "x" }).success).toBe(true);
  });
});

describe("projectNameFromPrompt", () => {
  it.each([
    ["Bana bir emlak uygulaması yap", "Emlak uygulaması"],
    ["Kuaför randevu uygulaması istiyorum. Müşteriler saat seçsin", "Kuaför randevu uygulaması"],
    ["bir spor salonu üyelik takip uygulaması oluştur", "Spor salonu üyelik takip uygulaması"],
    ["   ", "Yeni uygulama"],
    ["Build me a real estate application.", "Real estate application"],
    ["A real estate app with listings, filters and viewing bookings", "Real estate app with listings"],
    ["ilaç hatırlatıcı - aileler için", "İlaç hatırlatıcı"],
  ])("%s → %s", (prompt, name) => {
    expect(projectNameFromPrompt(prompt)).toBe(name);
  });
  it("never exceeds 60 chars", () => {
    expect(projectNameFromPrompt("Süperkalifrajilistik".repeat(10)).length).toBeLessThanOrEqual(60);
  });
});

describe("friendlyDbError", () => {
  it("maps quota errors", () => {
    expect(friendlyDbError({ message: "project_limit_reached" })).toMatch(/aktif uygulama sınırına/);
  });
  it("explains server-managed pipeline state", () => {
    expect(friendlyDbError({ message: "pipeline_state_is_server_managed", code: "42501" })).toMatch(/yalnızca NOVA/);
  });
  it("hides internal messages", () => {
    expect(friendlyDbError({ message: 'relation "secret_table" does not exist', code: "42P01" })).toBe(
      "Bir şeyler ters gitti. Lütfen tekrar dene.",
    );
  });
  it("maps permission errors", () => {
    expect(friendlyDbError({ message: "x", code: "42501" })).toBe("Bunu yapma yetkin yok.");
  });
});
