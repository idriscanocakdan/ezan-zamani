import { expect, test } from "@playwright/test";
import { CTA, createUser, login } from "./helpers";

test("home is one idea box and one primary action", async ({ page }) => {
  const { email } = await createUser("home", { name: "Ayşe Yılmaz" });
  await login(page, email);
  await expect(page.getByText("Merhaba Ayşe")).toBeVisible();
  await expect(page.getByRole("heading", { level: 1, name: /Bugün hangi uygulamayı yapalım/ })).toBeVisible();
  const cta = page.getByRole("button", { name: CTA });
  await expect(cta).toHaveCount(1);
  await expect(cta).toBeDisabled();
  // Nothing technical is asked.
  await expect(page.getByRole("radio")).toHaveCount(0);
  await expect(page.getByRole("combobox")).toHaveCount(0);
  await page.getByRole("button", { name: /restoran uygulaması/ }).click();
  await expect(page.getByLabel("Uygulama fikrin")).toHaveValue(/restoran uygulaması/);
  await expect(cta).toBeEnabled();
  await expect(page.getByTestId("usage-line")).toHaveText("100 kredi · 0/3 aktif uygulama · 0 yayında");
});

test("every navigation section renders for a signed-in user", async ({ page }) => {
  const { email } = await createUser("nav");
  await login(page, email);
  const sections: [string, RegExp][] = [
    ["Uygulamalarım", /Uygulamalarım/],
    ["Şablonlar", /Şablonlar/],
    ["Keşfet", /Keşfet/],
    ["Krediler", /Krediler/],
    ["Abonelik", /Abonelik/],
    ["Ayarlar", /Ayarlar/],
    ["Yardım", /Yardım/],
    ["Ana sayfa", /Bugün hangi uygulamayı yapalım/],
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
  await expect(page.getByTestId("plan-free")).toContainText("Mevcut planın");
  await expect(page.getByTestId("plan-pro")).toContainText("Ayda 2.000 kredi");
  await expect(page.getByTestId("plan-business")).toContainText("Ekip çalışması");
});

test("profile name can be updated in settings", async ({ page }) => {
  const { email } = await createUser("settings");
  await login(page, email);
  await page.goto("/settings");
  await page.getByLabel("Ad soyad").fill("Grace Hopper");
  await page.getByRole("button", { name: "Değişiklikleri kaydet" }).click();
  await expect(page.getByText("Profil kaydedildi.")).toBeVisible();
  await page.goto("/dashboard");
  await expect(page.getByText("Merhaba Grace")).toBeVisible();
});

test("theme toggle switches to dark mode and persists", async ({ page }) => {
  const { email } = await createUser("theme");
  await login(page, email);
  await page.goto("/settings");
  await page.getByRole("radio", { name: "Koyu" }).click();
  await expect(page.locator("html")).toHaveClass(/dark/);
  await page.reload();
  await expect(page.locator("html")).toHaveClass(/dark/);
});

test.describe("mobile", () => {
  test.use({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true });

  test("bottom tab bar and drawer navigation work without horizontal overflow", async ({ page }) => {
    const { email } = await createUser("mobile");
    await login(page, email);
    for (const path of ["/", "/dashboard", "/projects", "/credits", "/subscription", "/help"]) {
      await page.goto(path);
      const overflow = await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth);
      expect(overflow, `horizontal overflow on ${path}`).toBeLessThanOrEqual(0);
    }
    await page.goto("/dashboard");
    await expect(page.getByRole("button", { name: CTA })).toBeVisible();
    const tabs = page.getByRole("navigation", { name: "Alt menü" });
    await expect(tabs).toBeVisible();
    await tabs.getByRole("link", { name: "Uygulamalar" }).click();
    await expect(page.getByRole("heading", { level: 1, name: "Uygulamalarım" })).toBeVisible();

    await page.getByRole("button", { name: "Menüyü aç" }).click();
    const drawer = page.getByRole("dialog", { name: "Menü" });
    await drawer.getByRole("link", { name: "Krediler", exact: true }).click();
    await expect(page.getByRole("heading", { level: 1, name: "Krediler" })).toBeVisible();
    await expect(drawer).toBeHidden();
  });
});
