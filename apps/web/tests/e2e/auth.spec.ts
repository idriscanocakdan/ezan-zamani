import { expect, test } from "@playwright/test";
import { createUser, getEmailLink, login, PASSWORD, uniqueEmail } from "./helpers";

test("signup → email verification → onboarding → dashboard with signup credits", async ({ page }) => {
  const email = uniqueEmail("signup");
  await page.goto("/signup");
  await page.getByLabel("Full name").fill("Ada Lovelace");
  await page.getByLabel("Email").fill(email);
  await page.getByLabel("Password").fill(PASSWORD);
  await page.getByRole("button", { name: "Create account" }).click();
  await expect(page.getByTestId("signup-success")).toContainText(email);

  // Unverified users cannot sign in.
  await page.goto("/login");
  await page.getByLabel("Email").fill(email);
  await page.getByLabel("Password", { exact: true }).fill(PASSWORD);
  await page.getByRole("button", { name: "Sign in" }).click();
  await expect(page.getByText(/verify your email first/)).toBeVisible();

  // Real verification email from local Supabase (Mailpit).
  const link = await getEmailLink(email, /\/auth\/confirm\?token_hash=/);
  await page.goto(link);
  await page.waitForURL("**/onboarding");
  await expect(page.getByLabel("What should we call you?")).toHaveValue("Ada Lovelace");
  await page.getByRole("button", { name: "Enter NOVA" }).click();

  await page.waitForURL("**/dashboard");
  await expect(page.getByRole("heading", { name: /What do you want to build/ })).toBeVisible();
  await expect(page.getByText(/Good (morning|afternoon|evening), Ada/)).toBeVisible();
  await expect(page.getByTestId("stat-credits")).toHaveText("100");
  await expect(page.getByTestId("stat-active")).toHaveText("0 / 3");
  await expect(page.getByText("No projects yet")).toBeVisible();

  await page.goto("/credits");
  await expect(page.getByTestId("credit-balance")).toHaveText("100");
  await expect(page.getByTestId("credit-tx")).toHaveCount(1);
  await expect(page.getByTestId("credit-tx")).toContainText("Welcome bonus");
});

test("signup validation errors are shown inline", async ({ page }) => {
  await page.goto("/signup");
  await page.getByLabel("Full name").fill("X");
  await page.getByLabel("Email").fill("not-an-email");
  await page.getByLabel("Password").fill("short");
  await page.getByRole("button", { name: "Create account" }).click();
  await expect(page.getByText("Enter a valid email address")).toBeVisible();
  await expect(page.getByText("Use at least 8 characters")).toBeVisible();
});

test("wrong password is rejected without revealing account existence", async ({ page }) => {
  const { email } = await createUser("badpw");
  await page.goto("/login");
  await page.getByLabel("Email").fill(email);
  await page.getByLabel("Password", { exact: true }).fill("WrongPass123");
  await page.getByRole("button", { name: "Sign in" }).click();
  await expect(page.getByText("Invalid email or password.", { exact: true })).toBeVisible();
});

test("password reset via email link", async ({ page }) => {
  const { email } = await createUser("reset");
  await page.goto("/forgot-password");
  await page.getByLabel("Email").fill(email);
  await page.getByRole("button", { name: "Send reset link" }).click();
  await expect(page.getByText(/reset link is on its way/)).toBeVisible();

  const link = await getEmailLink(email, /type=recovery/);
  await page.goto(link);
  await page.waitForURL("**/reset-password");
  await page.getByLabel("New password", { exact: true }).fill("BrandNew123");
  await page.getByLabel("Confirm new password").fill("BrandNew123");
  await page.getByRole("button", { name: "Update password" }).click();
  await page.waitForURL("**/dashboard?password=updated");
  await expect(page.getByText("Your password was updated.")).toBeVisible();

  await page.getByRole("button", { name: "Sign out" }).first().click();
  await page.waitForURL("**/login");
  await login(page, email, "BrandNew123");
});

test("protected routes redirect anonymous users and keep a safe next param", async ({ page }) => {
  await page.goto("/projects");
  await expect(page).toHaveURL(/\/login\?next=%2Fprojects$/);

  const { email } = await createUser("next");
  await page.getByLabel("Email").fill(email);
  await page.getByLabel("Password", { exact: true }).fill(PASSWORD);
  await page.getByRole("button", { name: "Sign in" }).click();
  await page.waitForURL("**/projects");
});

test("open redirects via ?next are blocked", async ({ page }) => {
  const { email } = await createUser("openredir");
  await page.goto("/login?next=//evil.example.com");
  await page.getByLabel("Email").fill(email);
  await page.getByLabel("Password", { exact: true }).fill(PASSWORD);
  await page.getByRole("button", { name: "Sign in" }).click();
  await page.waitForURL("**/dashboard");
  expect(new URL(page.url()).host).toBe("localhost:3000");
});

test("tampered verification links are rejected", async ({ page }) => {
  await page.goto("/auth/confirm?token_hash=forged&type=email&next=/dashboard");
  await expect(page).toHaveURL(/\/login\?error=/);
});

test("signed-in users are sent away from auth pages; not-onboarded users go to onboarding", async ({ page }) => {
  const { email } = await createUser("onb", { onboarded: false });
  await page.goto("/login");
  await page.getByLabel("Email").fill(email);
  await page.getByLabel("Password", { exact: true }).fill(PASSWORD);
  await page.getByRole("button", { name: "Sign in" }).click();
  await page.waitForURL("**/onboarding");
  await page.goto("/signup");
  await page.waitForURL("**/onboarding"); // → /dashboard → /onboarding
});
