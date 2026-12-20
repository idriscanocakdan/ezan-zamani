import { expect, test } from "@playwright/test";
import { CTA, createUser, fillLogin, getEmailLink, login, PASSWORD, uniqueEmail } from "./helpers";

const IDEA = "Kuaförlerin randevularını yönettiği, müşterilerin telefondan randevu alabildiği bir uygulama";

test("idea → signup → email verification → the app is created automatically", async ({ page }) => {
  // 1. Visitor writes the idea on the landing page and presses the single CTA.
  await page.goto("/");
  await expect(page.getByRole("button", { name: CTA })).toBeDisabled();
  await page.getByLabel("Uygulama fikrin").fill(IDEA);
  await page.getByRole("button", { name: CTA }).click();

  // 2. Signup asks only email + password and shows the idea is kept.
  await page.waitForURL("**/signup");
  await expect(page.getByRole("heading", { name: "Uygulaman için son bir adım" })).toBeVisible();
  await expect(page.getByTestId("pending-idea")).toContainText(IDEA);
  await expect(page.getByLabel("Ad soyad")).toHaveCount(0);
  const email = uniqueEmail("signup");
  await page.getByLabel("E-posta").fill(email);
  await page.getByLabel("Şifre").fill(PASSWORD);
  await page.getByRole("button", { name: "Hesap oluştur ve uygulamamı yap" }).click();
  await expect(page.getByTestId("signup-success")).toContainText(email);

  // Unverified users cannot sign in.
  await page.goto("/login");
  await fillLogin(page, email);
  await expect(page.getByText(/Önce e-posta adresini doğrula/)).toBeVisible();

  // 3. Real verification email from local Supabase (Mailpit), opened in a fresh browser
  //    (e.g. on the phone): the idea is carried in the account, not only in a cookie.
  const link = await getEmailLink(email, /\/auth\/confirm\?token_hash=/);
  await page.context().clearCookies();
  await page.goto(link);

  // 4. Lands straight in the app's workspace — no onboarding, no forms.
  await page.waitForURL(/\/projects\/[0-9a-f-]{36}$/);
  await expect(page.getByTestId("project-name")).toHaveText("Kuaförlerin randevularını yönettiği");
  await expect(page.getByTestId("message-user")).toHaveText(new RegExp(IDEA));

  // The pending idea is consumed exactly once: revisiting /start creates nothing new.
  await page.goto("/start");
  await page.waitForURL("**/dashboard");
  await expect(page.getByTestId("project-card")).toHaveCount(1);
  await expect(page.getByTestId("usage-line")).toHaveText("100 kredi · 1/3 aktif uygulama · 0 yayında");

  await page.goto("/credits");
  await expect(page.getByTestId("credit-balance")).toHaveText("100");
  await expect(page.getByTestId("credit-tx")).toHaveCount(1);
  await expect(page.getByTestId("credit-tx")).toContainText("Hoş geldin bonusu");
});

test("signing up without an idea lands on the home screen", async ({ page }) => {
  const email = uniqueEmail("noidea");
  await page.goto("/signup");
  await expect(page.getByRole("heading", { name: "Hesabını oluştur" })).toBeVisible();
  await page.getByLabel("E-posta").fill(email);
  await page.getByLabel("Şifre").fill(PASSWORD);
  await page.getByRole("button", { name: "Hesap oluştur", exact: true }).click();
  await expect(page.getByTestId("signup-success")).toBeVisible();
  await page.goto(await getEmailLink(email, /\/auth\/confirm\?token_hash=/));
  await page.waitForURL("**/dashboard");
  await expect(page.getByRole("heading", { level: 1, name: /Bugün hangi uygulamayı yapalım/ })).toBeVisible();
});

test("signup validation errors are shown inline in Turkish", async ({ page }) => {
  await page.goto("/signup");
  await page.getByLabel("E-posta").fill("eposta-degil");
  await page.getByLabel("Şifre").fill("kisa");
  await page.getByRole("button", { name: "Hesap oluştur", exact: true }).click();
  await expect(page.getByText("Geçerli bir e-posta adresi gir")).toBeVisible();
  await expect(page.getByText("En az 8 karakter kullan")).toBeVisible();
});

test("wrong password is rejected without revealing account existence", async ({ page }) => {
  const { email } = await createUser("badpw");
  await page.goto("/login");
  await fillLogin(page, email, "YanlisSifre123");
  await expect(page.getByText("E-posta veya şifre hatalı.", { exact: true })).toBeVisible();
});

test("password reset via email link", async ({ page }) => {
  const { email } = await createUser("reset");
  await page.goto("/forgot-password");
  await page.getByLabel("E-posta").fill(email);
  await page.getByRole("button", { name: "Sıfırlama bağlantısı gönder" }).click();
  await expect(page.getByText(/şifre sıfırlama bağlantısı yolda/)).toBeVisible();

  await page.goto(await getEmailLink(email, /type=recovery/));
  await page.waitForURL("**/reset-password");
  await page.getByLabel("Yeni şifre", { exact: true }).fill("YepYeni123");
  await page.getByLabel("Yeni şifre (tekrar)").fill("YepYeni123");
  await page.getByRole("button", { name: "Şifreyi güncelle" }).click();
  await page.waitForURL("**/dashboard?password=updated");
  await expect(page.getByText("Şifren güncellendi.")).toBeVisible();

  await page.getByRole("button", { name: "Çıkış yap" }).first().click();
  await page.waitForURL("**/login");
  await login(page, email, "YepYeni123");
});

test("protected routes redirect anonymous users and keep a safe next param", async ({ page }) => {
  await page.goto("/projects");
  await expect(page).toHaveURL(/\/login\?next=%2Fprojects$/);
  const { email } = await createUser("next");
  await fillLogin(page, email);
  await page.waitForURL("**/projects");
});

test("open redirects via ?next are blocked", async ({ page }) => {
  const { email } = await createUser("openredir");
  await page.goto("/login?next=//evil.example.com");
  await fillLogin(page, email);
  await page.waitForURL("**/dashboard");
  expect(new URL(page.url()).host).toBe("localhost:3000");
});

test("tampered verification links are rejected", async ({ page }) => {
  await page.goto("/auth/confirm?token_hash=forged&type=email&next=/dashboard");
  await expect(page).toHaveURL(/\/login\?error=/);
});

test("signed-in users are sent away from auth pages", async ({ page }) => {
  const { email } = await createUser("authpages");
  await login(page, email);
  await page.goto("/signup");
  await page.waitForURL("**/dashboard");
});

test("an idea typed before logging in becomes the app after login", async ({ page }) => {
  const { email } = await createUser("loginidea");
  await page.goto("/");
  await page.getByLabel("Uygulama fikrin").fill("Spor salonu üyelerinin ders rezervasyonu yaptığı uygulama");
  await page.getByRole("button", { name: CTA }).click();
  await page.waitForURL("**/signup");
  await page.getByRole("link", { name: "Giriş yap" }).last().click();
  await page.waitForURL("**/login");
  await expect(page.getByTestId("pending-idea")).toContainText("Spor salonu");
  await fillLogin(page, email);
  // Server action → /start → workspace happens inside the client router (no full "load" event).
  await expect(page).toHaveURL(/\/projects\/[0-9a-f-]{36}$/);
  await expect(page.getByTestId("project-name")).toHaveText("Spor salonu üyelerinin ders rezervasyonu yaptığı");
});
