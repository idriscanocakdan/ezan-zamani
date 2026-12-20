import { expect, test } from "@playwright/test";
import { createUser, login } from "./helpers";

test("every navigation section renders for a signed-in user", async ({ page }) => {
  const { email } = await createUser("nav");
  await login(page, email);
  const sections: [string, RegExp][] = [
    ["Create App", /Create a new app/],
    ["My Projects", /My Projects/],
    ["Templates", /Templates/],
    ["Explore", /Explore/],
    ["Credits", /Credits/],
    ["Subscription", /Subscription/],
    ["Settings", /Settings/],
    ["Help Center", /Help Center/],
    ["Home", /What do you want to build/],
  ];
  const nav = page.getByRole("complementary");
  for (const [link, heading] of sections) {
    await nav.getByRole("link", { name: link, exact: true }).click();
    await expect(page.getByRole("heading", { level: 1, name: heading })).toBeVisible();
    await expect(nav.getByRole("link", { name: link, exact: true })).toHaveAttribute("aria-current", "page");
  }
});

test("subscription lists plans from the database and marks the current one", async ({ page }) => {
  const { email } = await createUser("plans");
  await login(page, email);
  await page.goto("/subscription");
  await expect(page.getByTestId("plan-free")).toContainText("Current plan");
  await expect(page.getByTestId("plan-pro")).toContainText("2,000 credits / month");
  await expect(page.getByTestId("plan-business")).toContainText("Team collaboration");
});

test("profile name can be updated in settings", async ({ page }) => {
  const { email } = await createUser("settings");
  await login(page, email);
  await page.goto("/settings");
  await page.getByLabel("Full name").fill("Grace Hopper");
  await page.getByRole("button", { name: "Save changes" }).click();
  await expect(page.getByText("Profile saved.")).toBeVisible();
  await page.goto("/dashboard");
  await expect(page.getByText(/, Grace$/)).toBeVisible();
});

test("theme toggle switches to dark mode and persists", async ({ page }) => {
  const { email } = await createUser("theme");
  await login(page, email);
  await page.goto("/settings");
  await page.getByRole("radio", { name: "Dark" }).click();
  await expect(page.locator("html")).toHaveClass(/dark/);
  await page.reload();
  await expect(page.locator("html")).toHaveClass(/dark/);
});

test.describe("mobile", () => {
  test.use({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true });

  test("bottom tab bar and drawer navigation work", async ({ page }) => {
    const { email } = await createUser("mobile");
    await login(page, email);
    // No horizontal overflow: mobile browsers would zoom out and hide the fixed tab bar.
    for (const path of ["/dashboard", "/projects", "/create", "/credits", "/subscription"]) {
      await page.goto(path);
      const overflow = await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth);
      expect(overflow, `horizontal overflow on ${path}`).toBeLessThanOrEqual(0);
    }
    await page.goto("/dashboard");
    const tabs = page.getByRole("navigation", { name: "Primary" });
    await expect(tabs).toBeVisible();
    await tabs.getByRole("link", { name: "Projects" }).click();
    await expect(page.getByRole("heading", { level: 1, name: "My Projects" })).toBeVisible();

    await page.getByRole("button", { name: "Open menu" }).click();
    const drawer = page.getByRole("dialog", { name: "Menu" });
    await drawer.getByRole("link", { name: "Credits", exact: true }).click();
    await expect(page.getByRole("heading", { level: 1, name: "Credits" })).toBeVisible();
    await expect(drawer).toBeHidden();
  });
});
