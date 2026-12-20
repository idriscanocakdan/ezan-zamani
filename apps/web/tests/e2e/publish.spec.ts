import { expect, test } from "@playwright/test";
import { admin, createAppFromIdea, createUser, login, makePng } from "./helpers";

test("publish screen: readiness is computed from verified records only", async ({ page }) => {
  const { email } = await createUser("publish");
  await login(page, email);
  const id = await createAppFromIdea(page, "Bir alışkanlık takip uygulaması yap");
  await page.getByRole("link", { name: "Yayınla" }).click();
  await page.waitForURL(`**/projects/${id}/publish`);

  // A brand-new app is ready for nothing, and submitting is impossible.
  await expect(page.getByTestId("readiness-count")).toHaveText("0/9");
  await expect(page.getByTestId("submit-to-stores")).toBeDisabled();
  await expect(page.getByTestId("account-apple")).toContainText("Bağlı değil");
  await expect(page.getByTestId("account-google")).toContainText("Bağlı değil");
  await expect(page.getByTestId("builds-empty")).toBeVisible();
  await expect(page.getByTestId("submissions-empty")).toBeVisible();
  await expect(page.getByText("Yayında", { exact: true })).toHaveCount(0);

  // App identity: validated with field-level errors, then saved.
  const identity = page.getByTestId("identity-form");
  await identity.getByLabel("iOS bundle kimliği").fill("aliskanlik");
  await identity.getByRole("button", { name: "Kimliği kaydet" }).click();
  await expect(identity.getByText("Örnek biçim: com.sirketin.uygulama")).toBeVisible();
  await identity.getByLabel("Uygulama adı").fill("Alışkanlık");
  await identity.getByLabel("iOS bundle kimliği").fill("com.aliskanlik.app");
  await identity.getByLabel("Android paket adı").fill("com.aliskanlik.app");
  await identity.getByRole("button", { name: "Kimliği kaydet" }).click();
  await expect(page.getByText("Kaydedildi.")).toBeVisible();
  await page.reload();
  await expect(page.getByTestId("ready-identity")).toHaveAttribute("data-ok", "true");
  await expect(page.getByTestId("readiness-count")).toHaveText("1/9");

  // Store listing: store limits and https are enforced.
  const listing = page.getByTestId("listing-form");
  await listing.getByLabel("Destek adresi").fill("http://ornek.com");
  await listing.getByRole("button", { name: "Mağaza bilgilerini kaydet" }).click();
  await expect(listing.getByText("Destek adresi https:// ile başlayan geçerli bir adres olmalı")).toBeVisible();
  await listing.getByLabel("Alt başlık (App Store)").fill("Her gün biraz daha iyi");
  await listing.getByLabel("Kategori").fill("Sağlık ve Fitness");
  await listing.getByLabel("Kısa açıklama (Google Play)").fill("Alışkanlıklarını seri ve hatırlatıcılarla takip et");
  await listing.getByLabel("Açıklama", { exact: true }).fill("Alışkanlıklarını takip et, serilerini koru.");
  await listing.getByLabel("Anahtar kelimeler (App Store)").fill("alışkanlık,seri,hatırlatıcı");
  await listing.getByLabel("Destek adresi").fill("https://ornek.com/destek");
  await listing.getByLabel("Gizlilik politikası adresi").fill("https://ornek.com/gizlilik");
  await listing.getByRole("button", { name: "Mağaza bilgilerini kaydet" }).click();
  await expect(page.getByText("Kaydedildi.")).toBeVisible();
  await page.reload();
  await expect(page.getByTestId("ready-listing")).toHaveAttribute("data-ok", "true");

  // Icon: a real 512×512 PNG is rejected by the server after reading its header.
  await page.getByTestId("upload-icon").setInputFiles({ name: "icon.png", mimeType: "image/png", buffer: makePng(512, 512) });
  await expect(page.getByText("İkon 1024×1024 piksel olmalı (yüklenen: 512×512).")).toBeVisible();
  await expect(page.getByTestId("asset-icon")).toHaveCount(0);

  // A file that merely claims to be a PNG is rejected too.
  await page.getByTestId("upload-icon").setInputFiles({ name: "fake.png", mimeType: "image/png", buffer: Buffer.from("<svg/>") });
  await expect(page.getByText("Dosya geçerli bir PNG veya JPEG görseli değil.")).toBeVisible();

  // A real 1024×1024 PNG is accepted.
  await page.getByTestId("upload-icon").setInputFiles({ name: "icon.png", mimeType: "image/png", buffer: makePng(1024, 1024) });
  await expect(page.getByTestId("asset-icon")).toHaveCount(1);
  await expect(page.getByTestId("ready-icon")).toHaveAttribute("data-ok", "true");

  // Screenshots: two real phone-sized images.
  for (const n of [1, 2]) {
    await page.getByTestId("upload-phone_screenshot").setInputFiles({ name: `s${n}.png`, mimeType: "image/png", buffer: makePng(1080, 1920) });
    await expect(page.getByTestId("asset-screenshot")).toHaveCount(n);
  }
  await expect(page.getByTestId("ready-screenshots")).toHaveAttribute("data-ok", "true");

  // Everything the user can do alone is done (4/9) — the rest needs verified accounts,
  // signing, real builds and a passed TEST stage, so submitting stays locked.
  await expect(page.getByTestId("readiness-count")).toHaveText("4/9");
  await expect(page.getByTestId("submit-to-stores")).toBeDisabled();
  for (const key of ["test", "apple", "google", "signing", "builds"]) {
    await expect(page.getByTestId(`ready-${key}`)).toHaveAttribute("data-ok", "false");
  }

  // Rejected uploads left no files behind; accepted ones are recorded with real dimensions.
  const { data: assets } = await admin().from("store_assets").select("kind, width, height").eq("project_id", id).order("kind");
  expect(assets).toEqual([
    { kind: "icon", width: 1024, height: 1024 },
    { kind: "phone_screenshot", width: 1080, height: 1920 },
    { kind: "phone_screenshot", width: 1080, height: 1920 },
  ]);
  const { data: user } = await admin().from("projects").select("owner_id").eq("id", id).single();
  const { data: files } = await admin().storage.from("project-assets").list(`${user!.owner_id}/${id}/store`);
  expect(files?.length).toBe(3);
});
