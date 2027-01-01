// App Store Connect: `kayit` uygulama kaydını denetler, `bekle` yüklenen sürüm işlenene kadar bekler ve iç teste açar.
// Günlükler herkese açık olabilir: kişi adı, e-posta ve anahtar yazdırılmaz.
import { createPrivateKey, sign } from 'node:crypto';
import { readFileSync } from 'node:fs';
const KIMLIK = process.env.KIMLIK, YAPI = process.env.YAPI;
const hata = (s) => { console.log(`::error::${s}`); process.exit(1); };
const b64 = (x) => Buffer.from(JSON.stringify(x)).toString('base64url');
export function jeton(pem, kid, iss, t = Math.floor(Date.now() / 1000)) {
  const g = `${b64({ alg: 'ES256', kid, typ: 'JWT' })}.${b64({ iss, iat: t, exp: t + 900, aud: 'appstoreconnect-v1' })}`;
  return `${g}.${sign('sha256', Buffer.from(g), { key: createPrivateKey(pem), dsaEncoding: 'ieee-p1363' }).toString('base64url')}`;
}
async function apple(yol, govde) {
  let pem; try { pem = readFileSync(process.env.ASC_P8, 'utf8').trim(); createPrivateKey(pem); } catch { hata('ASC_KEY_P8 okunamadı: .p8 dosyasının tamamı, BEGIN ve END satırlarıyla yapıştırılmalı'); }
  for (let i = 0; ; i++) {
    const r = await fetch(`https://api.appstoreconnect.apple.com/v1/${yol}`, { method: govde ? 'POST' : 'GET', body: govde && JSON.stringify(govde),
      headers: { Authorization: `Bearer ${jeton(pem, process.env.ASC_KEY_ID.trim(), process.env.ASC_ISSUER_ID.trim())}`, 'Content-Type': 'application/json' } }).catch(() => null);
    if ((!r || r.status >= 500 || r.status === 429) && i < 4) { await new Promise((z) => setTimeout(z, 5000 * (i + 1))); continue; }
    if (!r) hata('Apple sunucusuna ulaşılamadı');
    if (r.status === 401) hata('Apple anahtarı kabul etmedi: ASC_KEY_ID, ASC_ISSUER_ID ve ASC_KEY_P8 aynı anahtara ait olmalı');
    const j = await r.json().catch(() => ({}));
    return { ok: r.ok, kod: r.status, j, neden: (j.errors || []).map((e) => `${e.code}: ${e.title}`).join('; ') };
  }
}
async function uygulama() {
  const r = await apple(`apps?filter[bundleId]=${KIMLIK}&limit=5`);
  if (!r.ok) hata(`Uygulamalar okunamadı (${r.kod}) ${r.neden}`);
  return r.j.data.find((a) => a.attributes.bundleId === KIMLIK);
}
async function kayit() {
  if (await uygulama()) { console.log('Uygulama kaydı var'); return; }
  const r = await apple(`bundleIds?filter[identifier]=${KIMLIK}&limit=20`);
  if (r.ok && !r.j.data.some((b) => b.attributes.identifier === KIMLIK)) {
    const y = await apple('bundleIds', { data: { type: 'bundleIds', attributes: { identifier: KIMLIK, name: 'Unye', platform: 'IOS' } } });
    if (!y.ok) hata(`Uygulama kimliği açılamadı (${y.kod}) ${y.neden}`);
    console.log('Uygulama kimliği Apple hesabına kaydedildi');
  }
  hata(`App Store Connect'te uygulama kaydı yok: Apps > + > New App, Bundle ID olarak ${KIMLIK} seçilmeli`);
}
async function bekle() {
  const u = await uygulama();
  let s;
  for (let i = 0; i < 60; i++) {
    const r = await apple(`builds?filter[app]=${u.id}&filter[version]=${YAPI}&limit=1`);
    s = r.ok && r.j.data[0]; const d = s ? s.attributes.processingState : 'bekleniyor';
    if (i % 4 === 0) console.log(d);
    if (d === 'VALID') break;
    if (['FAILED', 'INVALID'].includes(d)) hata(`Apple sürümü reddetti: ${d}`);
    s = null; await new Promise((z) => setTimeout(z, 30000));
  }
  if (!s) { console.log('::warning::Sürüm yüklendi, Apple hâlâ işliyor'); return; }
  console.log('Sürüm TestFlight\'ta hazır');
  const g = await apple(`apps/${u.id}/betaGroups?limit=50`);
  let ic = g.ok && g.j.data.find((x) => x.attributes.isInternalGroup);
  if (g.ok && !ic) {
    const y = await apple('betaGroups', { data: { type: 'betaGroups', attributes: { name: 'Ekip', isInternalGroup: true, hasAccessToAllBuilds: true }, relationships: { app: { data: { type: 'apps', id: u.id } } } } });
    if (y.ok) ic = y.j.data; else console.log(`::warning::İç test grubu açılamadı ${y.neden}`);
  }
  if (!ic) return;
  const k = await apple('users?filter[roles]=ACCOUNT_HOLDER&limit=1'); const s0 = k.ok && k.j.data[0]?.attributes;
  const t = s0 && await apple('betaTesters', { data: { type: 'betaTesters', attributes: { email: s0.username, firstName: s0.firstName, lastName: s0.lastName }, relationships: { betaGroups: { data: [{ type: 'betaGroups', id: ic.id }] } } } });
  console.log(t && (t.ok || t.kod === 409) ? 'Hesap sahibi iç testte' : '::warning::Hesap sahibi iç teste eklenemedi, TestFlight sekmesinden elle eklenmeli');
}
const is = { kayit, bekle }[process.argv[2]];
if (is) await is();
