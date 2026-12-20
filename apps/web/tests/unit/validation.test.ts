import { describe, expect, it } from "vitest";
import {
  createProjectSchema,
  projectNameFromPrompt,
  renameProjectSchema,
  resetPasswordSchema,
  signUpSchema,
} from "@/lib/validation";
import { friendlyDbError } from "@/lib/errors";

describe("signUpSchema", () => {
  it("normalises email and accepts strong passwords", () => {
    const r = signUpSchema.parse({ fullName: " Ada ", email: " Ada@Example.COM ", password: "secret123" });
    expect(r).toEqual({ fullName: "Ada", email: "ada@example.com", password: "secret123" });
  });
  it.each(["short1", "allletters", "12345678", "a".repeat(80) + "1"])("rejects weak password %s", (password) => {
    expect(signUpSchema.safeParse({ fullName: "A", email: "a@b.co", password }).success).toBe(false);
  });
  it("rejects invalid email", () => {
    expect(signUpSchema.safeParse({ fullName: "A", email: "nope", password: "secret123" }).success).toBe(false);
  });
});

describe("resetPasswordSchema", () => {
  it("requires matching passwords", () => {
    const r = resetPasswordSchema.safeParse({ password: "secret123", confirm: "secret124" });
    expect(r.success).toBe(false);
  });
});

describe("createProjectSchema", () => {
  it("defaults platform to web", () => {
    expect(createProjectSchema.parse({ prompt: "Build a todo app" }).platform).toBe("web");
  });
  it("rejects too-short and unknown platforms", () => {
    expect(createProjectSchema.safeParse({ prompt: "hi" }).success).toBe(false);
    expect(createProjectSchema.safeParse({ prompt: "Build a todo app", platform: "desktop" }).success).toBe(false);
  });
  it("rejects prompts over 8000 chars", () => {
    expect(createProjectSchema.safeParse({ prompt: "x".repeat(8001) }).success).toBe(false);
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
    ["Build me a real estate application.", "Real estate application"],
    ["Create an app for dog walkers to manage clients and payments", "App for dog walkers to manage"],
    ["please make a habit tracker! with streaks", "Habit tracker"],
    ["   ", "Untitled app"],
    ["A real estate app with listings, filters and viewing bookings", "Real estate app with listings"],
    ["The best CRM: leads and deals", "Best CRM"],
    ["Build us an AI chatbot - with memory", "AI chatbot"],
  ])("%s → %s", (prompt, name) => {
    expect(projectNameFromPrompt(prompt)).toBe(name);
  });
  it("never exceeds 80 chars", () => {
    expect(projectNameFromPrompt("Supercalifragilistic".repeat(10)).length).toBeLessThanOrEqual(80);
  });
});

describe("friendlyDbError", () => {
  it("maps quota errors", () => {
    expect(friendlyDbError({ message: "project_limit_reached" })).toMatch(/active project limit/);
  });
  it("hides internal messages", () => {
    expect(friendlyDbError({ message: 'relation "secret_table" does not exist', code: "42P01" })).toBe(
      "Something went wrong. Please try again.",
    );
  });
  it("maps permission errors", () => {
    expect(friendlyDbError({ message: "x", code: "42501" })).toMatch(/permission/);
  });
});
