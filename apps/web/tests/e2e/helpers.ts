import { createClient } from "@supabase/supabase-js";
import { expect, type Page } from "@playwright/test";
import { readFileSync } from "node:fs";
import path from "node:path";

/** Load apps/web/.env.local so tests talk to the same local Supabase as the app. */
function loadEnv() {
  try {
    const raw = readFileSync(path.join(__dirname, "../../.env.local"), "utf8");
    for (const line of raw.split("\n")) {
      const m = line.match(/^([A-Z0-9_]+)=(.*)$/);
      if (m && !process.env[m[1]]) process.env[m[1]] = m[2];
    }
  } catch {
    /* env provided by CI */
  }
}
loadEnv();

export const SUPABASE_URL = process.env.NEXT_PUBLIC_SUPABASE_URL!;
export const MAILPIT_URL = process.env.MAILPIT_URL ?? "http://127.0.0.1:54324";
export const PASSWORD = "Sup3rSecret!";

export function admin() {
  return createClient(SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY!, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

export function uniqueEmail(tag: string) {
  return `e2e-${tag}-${Date.now()}-${Math.random().toString(36).slice(2, 7)}@example.com`;
}

/** Create a confirmed, onboarded user directly (fast path for tests not about signup). */
export async function createUser(tag: string, opts: { onboarded?: boolean; name?: string } = {}) {
  const email = uniqueEmail(tag);
  const { data, error } = await admin().auth.admin.createUser({
    email,
    password: PASSWORD,
    email_confirm: true,
    user_metadata: { full_name: opts.name ?? "Test Maker" },
  });
  if (error) throw error;
  if (opts.onboarded !== false) {
    const { error: e2 } = await admin().from("profiles").update({ onboarded_at: new Date().toISOString() }).eq("id", data.user.id);
    if (e2) throw e2;
  }
  return { email, id: data.user.id };
}

export async function login(page: Page, email: string, password = PASSWORD) {
  await page.goto("/login");
  await page.getByLabel("Email").fill(email);
  await page.getByLabel("Password", { exact: true }).fill(password);
  await page.getByRole("button", { name: "Sign in" }).click();
  await page.waitForURL("**/dashboard");
}

/** Poll Mailpit for the newest email to `to` and return the first link matching `pattern`. */
export async function getEmailLink(to: string, pattern: RegExp, timeoutMs = 20_000): Promise<string> {
  const deadline = Date.now() + timeoutMs;
  while (Date.now() < deadline) {
    const res = await fetch(`${MAILPIT_URL}/api/v1/search?query=${encodeURIComponent(`to:"${to}"`)}`);
    if (res.ok) {
      const body = (await res.json()) as { messages: { ID: string }[] };
      if (body.messages?.length) {
        const msg = await (await fetch(`${MAILPIT_URL}/api/v1/message/${body.messages[0].ID}`)).json();
        const hrefs = [...String(msg.HTML).matchAll(/href="([^"]+)"/g)].map((m) => m[1].replace(/&amp;/g, "&"));
        const link = hrefs.find((h) => pattern.test(h));
        if (link) return link;
      }
    }
    await new Promise((r) => setTimeout(r, 500));
  }
  throw new Error(`No email to ${to} with link ${pattern}`);
}

export async function createProjectViaUi(page: Page, prompt: string) {
  await page.goto("/create");
  await page.getByLabel("Describe the app you want to build").fill(prompt);
  await page.getByRole("button", { name: /Build/ }).click();
  await page.waitForURL(/\/projects\/[0-9a-f-]{36}$/);
  await expect(page.getByTestId("project-prompt")).toHaveText(prompt);
  return page.url().split("/").pop()!;
}
