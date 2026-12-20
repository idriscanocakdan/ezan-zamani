import { describe, expect, it } from "vitest";
import { formatNumber, timeAgo } from "@/lib/utils";
import { initials } from "@/components/app/avatar";

describe("timeAgo", () => {
  const now = new Date("2026-01-10T12:00:00Z");
  it("formats recent times", () => {
    expect(timeAgo("2026-01-10T11:59:50Z", now)).toBe("just now");
    expect(timeAgo("2026-01-10T11:55:00Z", now)).toBe("5 minutes ago");
    expect(timeAgo("2026-01-09T12:00:00Z", now)).toBe("yesterday");
    expect(timeAgo("2025-12-27T12:00:00Z", now)).toBe("2 weeks ago");
  });
});

describe("formatNumber", () => {
  it("formats with separators and handles nullish", () => {
    expect(formatNumber(12345)).toBe("12,345");
    expect(formatNumber(null)).toBe("0");
  });
});

describe("initials", () => {
  it.each([
    ["Ada Lovelace", "AL"],
    ["grace", "G"],
    ["  Alan  Mathison Turing ", "AT"],
    ["", "?"],
  ])("%s → %s", (name, expected) => expect(initials(name)).toBe(expected));
});
