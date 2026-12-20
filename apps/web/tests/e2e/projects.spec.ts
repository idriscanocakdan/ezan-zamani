import { expect, test } from "@playwright/test";
import { createProjectViaUi, createUser, login } from "./helpers";

test("create, rename, duplicate, archive, restore and delete a project", async ({ page }) => {
  const { email } = await createUser("projects");
  await login(page, email);

  // Create from the dashboard prompt (example chip fills the prompt).
  await page.getByRole("button", { name: /real estate app with listings/ }).click();
  await page.getByRole("radio", { name: "iOS & Android" }).click();
  await page.getByRole("button", { name: /Build/ }).click();
  await page.waitForURL(/\/projects\/[0-9a-f-]{36}$/);
  await expect(page.getByTestId("project-name")).toHaveText("Real estate app with listings");
  await expect(page.getByText("iOS & Android", { exact: true })).toBeVisible();

  // Rename
  await page.getByRole("button", { name: /Actions for/ }).click();
  await page.getByRole("menuitem", { name: "Rename" }).click();
  await page.getByLabel("Project name").fill("Homefinder");
  await page.getByRole("button", { name: "Save" }).click();
  await expect(page.getByTestId("project-name")).toHaveText("Homefinder");

  // Shows on dashboard with updated stats
  await page.goto("/dashboard");
  await expect(page.getByTestId("project-card")).toHaveCount(1);
  await expect(page.getByTestId("project-card")).toContainText("Homefinder");
  await expect(page.getByTestId("stat-active")).toHaveText("1 / 3");

  // Duplicate from list
  await page.goto("/projects");
  await page.getByRole("button", { name: "Actions for Homefinder" }).click();
  await page.getByRole("menuitem", { name: "Duplicate" }).click();
  await expect(page.getByTestId("project-row")).toHaveCount(2);
  await expect(page.getByText("Homefinder (copy)")).toBeVisible();

  // Archive the copy
  await page.getByRole("button", { name: "Actions for Homefinder (copy)" }).click();
  await page.getByRole("menuitem", { name: "Archive" }).click();
  await expect(page.getByTestId("project-row")).toHaveCount(1);
  await page.getByRole("tab", { name: "Archived" }).click();
  await expect(page.getByTestId("project-row")).toHaveCount(1);

  // Restore it
  await page.getByRole("button", { name: "Actions for Homefinder (copy)" }).click();
  await page.getByRole("menuitem", { name: "Restore from archive" }).click();
  await expect(page.getByTestId("project-row")).toHaveCount(0);

  // Delete from list
  await page.getByRole("tab", { name: "Active" }).click();
  await page.getByRole("button", { name: "Actions for Homefinder (copy)" }).click();
  await page.getByRole("menuitem", { name: "Delete" }).click();
  await page.getByRole("button", { name: "Delete", exact: true }).click();
  await expect(page.getByTestId("project-row")).toHaveCount(1);
});

test("free plan active-project quota is enforced with a clear message", async ({ page }) => {
  const { email } = await createUser("quota");
  await login(page, email);
  for (const n of [1, 2, 3]) await createProjectViaUi(page, `Quota test app number ${n}`);

  await page.goto("/create");
  await page.getByLabel("Describe the app you want to build").fill("Quota test app number 4");
  await page.getByRole("button", { name: /Build/ }).click();
  await expect(page.getByText(/active project limit/)).toBeVisible();
  await expect(page).toHaveURL(/\/create$/);
});

test("users cannot see or open each other's projects", async ({ browser }) => {
  const alice = await createUser("alice", { name: "Alice" });
  const bob = await createUser("bob", { name: "Bob" });

  const aCtx = await browser.newContext();
  const a = await aCtx.newPage();
  await login(a, alice.email);
  const projectId = await createProjectViaUi(a, "Alice's private journaling app");

  const bCtx = await browser.newContext();
  const b = await bCtx.newPage();
  await login(b, bob.email);
  await b.goto("/projects");
  await expect(b.getByText("No projects yet")).toBeVisible();
  const res = await b.goto(`/projects/${projectId}`);
  expect(res?.status()).toBe(404);
  await expect(b.getByText(/doesn.t exist, or you don.t have access/)).toBeVisible();

  await aCtx.close();
  await bCtx.close();
});

test("invalid project ids 404 instead of erroring", async ({ page }) => {
  const { email } = await createUser("badid");
  await login(page, email);
  const res = await page.goto("/projects/not-a-uuid");
  expect(res?.status()).toBe(404);
});
