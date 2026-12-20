import { describe, expect, it } from "vitest";
import { isAuthPagePath, isProtectedPath, safeRedirectPath } from "@/lib/routes";

describe("safeRedirectPath", () => {
  it.each([
    ["/projects/123", "/projects/123"],
    ["/dashboard?x=1#h", "/dashboard?x=1#h"],
  ])("allows same-origin path %s", (input, expected) => {
    expect(safeRedirectPath(input)).toBe(expected);
  });

  it.each([
    "//evil.com",
    "/\\evil.com",
    "https://evil.com",
    "javascript:alert(1)",
    "evil.com",
    "/\u0000foo",
    "",
    null,
    undefined,
  ])("rejects unsafe redirect %s", (input) => {
    expect(safeRedirectPath(input as string)).toBe("/dashboard");
  });

  it("normalises traversal without leaving the origin", () => {
    expect(safeRedirectPath("/a/../../b")).toBe("/b");
  });

  it("uses custom fallback", () => {
    expect(safeRedirectPath("//x", "/login")).toBe("/login");
  });
});

describe("route guards", () => {
  it("protects app routes", () => {
    for (const p of ["/dashboard", "/projects", "/projects/abc", "/settings", "/onboarding", "/credits"]) {
      expect(isProtectedPath(p)).toBe(true);
    }
  });
  it("does not protect public routes or lookalikes", () => {
    for (const p of ["/", "/login", "/signup", "/auth/callback", "/dashboards", "/projectsx"]) {
      expect(isProtectedPath(p)).toBe(false);
    }
  });
  it("detects auth pages", () => {
    expect(isAuthPagePath("/login")).toBe(true);
    expect(isAuthPagePath("/signup")).toBe(true);
    expect(isAuthPagePath("/reset-password")).toBe(false);
  });
});
