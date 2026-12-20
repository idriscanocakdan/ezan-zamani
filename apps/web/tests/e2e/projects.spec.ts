import { expect, test } from "@playwright/test";
import { admin, createAppFromIdea, createUser, CTA, login } from "./helpers";

test("the CTA turns an idea into an app with an honest workspace", async ({ page }) => {
  const { email } = await createUser("workspace");
  await login(page, email);
  const id = await createAppFromIdea(page, "Bana bir emlak uygulaması yap. İlanlar ve randevular olsun");

  await expect(page.getByTestId("project-name")).toHaveText("Emlak uygulaması");
  // Progress shows only what really happened: the idea is recorded, nothing else is claimed.
  const tracker = page.getByTestId("stage-tracker");
  await expect(tracker.locator("li")).toHaveCount(8);
  await expect(tracker.locator('[data-stage="idea"]')).toHaveAttribute("data-state", "done");
  await expect(tracker.locator('[data-state="done"]')).toHaveCount(1);
  await expect(tracker.locator('[data-stage="plan"]')).toHaveAttribute("aria-current", "step");
  // The AI engine is not configured in this environment: say so instead of faking replies.
  await expect(page.getByTestId("engine-status")).toContainText("Planlama henüz başlamadı");
  await expect(page.getByTestId("message-assistant")).toHaveCount(0);
  await expect(page.getByTestId("preview-empty")).toBeVisible();

  // The database refuses client attempts to fake progress.
  const { data } = await admin().from("projects").select("stage, status").eq("id", id).single();
  expect(data).toEqual({ stage: "idea", status: "draft" });
});

test("rename, duplicate, archive, restore and delete an app", async ({ page }) => {
  const { email } = await createUser("projects");
  await login(page, email);
  await createAppFromIdea(page, "Bir emlak ilan uygulaması oluştur");

  await page.getByRole("button", { name: /için işlemler$/ }).click();
  await page.getByRole("menuitem", { name: "Yeniden adlandır" }).click();
  await page.getByLabel("Uygulama adı").fill("Evbul");
  await page.getByRole("button", { name: "Kaydet" }).click();
  await expect(page.getByTestId("project-name")).toHaveText("Evbul");

  await page.goto("/dashboard");
  await expect(page.getByTestId("project-card")).toHaveCount(1);
  await expect(page.getByTestId("project-card")).toContainText("Evbul");
  await expect(page.getByTestId("project-card")).toContainText("1/8 · Fikir");

  await page.goto("/projects");
  await page.getByRole("button", { name: "Evbul için işlemler" }).click();
  await page.getByRole("menuitem", { name: "Kopyasını oluştur" }).click();
  await expect(page.getByTestId("project-row")).toHaveCount(2);
  await expect(page.getByText("Evbul (kopya)")).toBeVisible();

  await page.getByRole("button", { name: "Evbul (kopya) için işlemler" }).click();
  await page.getByRole("menuitem", { name: "Arşivle" }).click();
  await expect(page.getByTestId("project-row")).toHaveCount(1);
  await page.getByRole("tab", { name: "Arşiv" }).click();
  await expect(page.getByTestId("project-row")).toHaveCount(1);
  await expect(page.getByTestId("project-row")).toContainText("Arşivde");

  await page.getByRole("button", { name: "Evbul (kopya) için işlemler" }).click();
  await page.getByRole("menuitem", { name: "Arşivden çıkar" }).click();
  await expect(page.getByTestId("project-row")).toHaveCount(0);

  await page.getByRole("tab", { name: "Aktif" }).click();
  await page.getByRole("button", { name: "Evbul (kopya) için işlemler" }).click();
  await page.getByRole("menuitem", { name: "Sil" }).click();
  await page.getByRole("button", { name: "Kalıcı olarak sil" }).click();
  await expect(page.getByTestId("project-row")).toHaveCount(1);
});

test("free plan active-app quota is enforced with a clear message", async ({ page }) => {
  const { email } = await createUser("quota");
  await login(page, email);
  for (const n of [1, 2, 3]) await createAppFromIdea(page, `Kota testi uygulaması numara ${n}`);

  await page.goto("/dashboard");
  await page.getByLabel("Uygulama fikrin").fill("Kota testi uygulaması numara 4");
  await page.getByRole("button", { name: CTA }).click();
  await expect(page.getByText(/aktif uygulama sınırına ulaştın/)).toBeVisible();
  await expect(page).toHaveURL(/\/dashboard$/);
});

test("users cannot see or open each other's apps", async ({ browser }) => {
  const alice = await createUser("alice", { name: "Alice" });
  const bob = await createUser("bob", { name: "Bob" });

  const aCtx = await browser.newContext();
  const a = await aCtx.newPage();
  await login(a, alice.email);
  const projectId = await createAppFromIdea(a, "Alice'in gizli günlük uygulaması");

  const bCtx = await browser.newContext();
  const b = await bCtx.newPage();
  await login(b, bob.email);
  await b.goto("/projects");
  await expect(b.getByText("Henüz uygulaman yok")).toBeVisible();
  for (const path of [`/projects/${projectId}`, `/projects/${projectId}/publish`]) {
    const res = await b.goto(path);
    expect(res?.status()).toBe(404);
    await expect(b.getByText("Bu sayfa yok ya da erişim yetkin bulunmuyor.")).toBeVisible();
  }

  await aCtx.close();
  await bCtx.close();
});

test("invalid app ids 404 instead of erroring", async ({ page }) => {
  const { email } = await createUser("badid");
  await login(page, email);
  expect((await page.goto("/projects/not-a-uuid"))?.status()).toBe(404);
  expect((await page.goto("/projects/not-a-uuid/publish"))?.status()).toBe(404);
});
