import assert from 'node:assert/strict';
import { test } from 'node:test';
import { DINI_GUNLER, ramazanGunleri, siradakiGun } from '../src/gunler';
import { enYakinIl, ILLER, sadelestir } from '../src/iller';
import { bildirimPlani, SINIR } from '../src/plan';
import { durum, kalanMetni, kibleAcisi, saat, trGunu, vakitleriHesapla, VAKITLER } from '../src/vakit';

const il = (ad: string) => ILLER.find((i) => i.ad === ad)!;
const dk = (s: string) => Number(s.slice(0, 2)) * 60 + Number(s.slice(3));

// Basında yayımlanan Diyanet kaynaklı 2027 imsakiyeleri (Sabah, CNN Türk, Milliyet).
const RESMI: [string, number, number, string][] = [
  ['Ankara', 2, 8, '06:19 07:43 13:08 15:56 18:22 19:42'],
  ['İstanbul', 2, 8, '06:35 08:01 13:23 16:09 18:36 19:57'],
  ['İstanbul', 3, 8, '05:57 07:21 13:20 16:33 19:09 20:28'],
  ['Erzurum', 2, 8, '05:45 07:10 12:34 15:22 17:48 19:08'],
];

for (const [ad, ay, gun, beklenen] of RESMI) {
  test(`${ad} ${gun}.${ay}.2027 resmî tabloya 2 dakikadan yakın ve oruç için ihtiyatlı`, () => {
    const v = vakitleriHesapla(il(ad), { yil: 2027, ay, gun });
    const fark = VAKITLER.map((k, i) => dk(saat(v[k])) - dk(beklenen.split(' ')[i]));
    assert.ok(fark.every((f) => Math.abs(f) <= 2), `fark: ${fark}`);
    assert.ok(fark[0] <= 0, 'imsak resmî saatten geç olamaz');
    assert.ok(fark[4] >= 0, 'iftar resmî saatten erken olamaz');
  });
}

test('81 il, tekrarsız, Türkiye sınırları içinde', () => {
  assert.equal(ILLER.length, 81);
  assert.equal(new Set(ILLER.map((i) => i.ad)).size, 81);
  assert.ok(ILLER.every((i) => i.enlem > 35.8 && i.enlem < 42.2 && i.boylam > 25.6 && i.boylam < 44.9));
});

test('her ilde yıl boyunca vakitler sıralı', () => {
  for (const k of ILLER) for (let ay = 1; ay <= 12; ay++) {
    const v = vakitleriHesapla(k, { yil: 2027, ay, gun: 15 });
    for (let i = 1; i < 6; i++) assert.ok(v[VAKITLER[i]] > v[VAKITLER[i - 1]], `${k.ad} ${ay}`);
  }
});

test('gece yarısı ve yatsı sonrası doğru sonraki vakit', () => {
  const gece = Date.UTC(2027, 1, 7, 22, 30); // TR 8 Şubat 01:30
  assert.deepEqual(trGunu(gece), { yil: 2027, ay: 2, gun: 8 });
  const a = durum(il('Ankara'), gece);
  assert.deepEqual([a.simdiki, a.sonraki, saat(a.sonrakiMs)], ['yatsi', 'imsak', '06:18']);
  const b = durum(il('Ankara'), Date.UTC(2027, 1, 8, 18, 0)); // TR 21:00
  assert.equal(b.sonraki, 'imsak');
  assert.ok(b.sonrakiMs > b.bugun.yatsi);
});

test('bildirim planı iOS sınırını aşmaz, geçmişe bildirim koymaz, tekrar etmez', () => {
  const simdi = Date.UTC(2027, 1, 8, 12, 0);
  const vakitler = { imsak: true, gunes: true, ogle: true, ikindi: true, aksam: true, yatsi: true };
  const p = bildirimPlani(il('Ankara'), { acik: true, once: 15, vakitler }, {}, simdi);
  assert.equal(p.length, SINIR);
  assert.ok(p.every((x) => x.ms > simdi));
  assert.equal(new Set(p.map((x) => x.ms + x.baslik)).size, p.length);
  assert.match(p[p.length - 1].baslik, /bitmek üzere/);
  assert.deepEqual(bildirimPlani(il('Ankara'), { acik: false, once: 0, vakitler }, {}, simdi), []);
});

test('ince ayar dakikayı kaydırır', () => {
  const g = { yil: 2027, ay: 2, gun: 8 };
  assert.equal(vakitleriHesapla(il('Ankara'), g, { aksam: 2 }).aksam - vakitleriHesapla(il('Ankara'), g).aksam, 120_000);
});

test('Ramazan 8 Şubat - 8 Mart, günler sıralı', () => {
  const r = ramazanGunleri();
  assert.deepEqual([r[0], r[28]], [{ yil: 2027, ay: 2, gun: 8 }, { yil: 2027, ay: 3, gun: 8 }]);
  assert.deepEqual(siradakiGun({ yil: 2026, ay: 12, gun: 26 }), { ad: 'Miraç Kandili', kalan: 9 });
  assert.equal(siradakiGun({ yil: 2027, ay: 3, gun: 10 }), null);
  assert.equal(DINI_GUNLER.length, 5);
});

test('arama, konum, kıble, geri sayım', () => {
  assert.equal(sadelestir('IĞDIR'), sadelestir('ığdır'));
  assert.equal(sadelestir('İstanbul'), 'istanbul');
  assert.equal(enYakinIl(39.92, 32.85)?.ad, 'Ankara');
  assert.equal(enYakinIl(52.52, 13.4), null); // Berlin
  assert.ok(Math.abs(kibleAcisi(il('İstanbul')) - 151.6) < 1);
  assert.equal(kalanMetni(3_661_000), '01:01:01');
});
