import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync } from 'node:fs';
import { Sira, mahalleBul, hafta, bitis } from '../sira.mjs';
const Y = { ust: ['Ünye, Ordu'], yer: [['Ünye', 1, 0, 411262, 372854], ['Burunucu', 3, 0, 411270, 372860], ['Gölevi', 3, 0, 411500, 372300]] };
const A = [41.127, 37.286], B = [41.15, 37.23], dos = () => mkdtempSync('/tmp/sira-') + '/s.json';
test('en yakın mahalleyi bulur, ıssız yerde boş döner', () => { const b = mahalleBul(Y); assert.equal(b(A).ad, 'Burunucu'); assert.equal(b(B).ad, 'Gölevi'); assert.equal(b([38, 33]), null); });
test('birinci değişince taç geçer, mahalleler ayrıdır, kayıt geri yüklenir', () => {
  const d = dos(), s = new Sira(d, mahalleBul(Y)), n = Date.now();
  assert.equal(s.ekle('a', 'A', 1, A, 50, n), true); assert.equal(s.ekle('b', 'B', 0, A, 40, n), false); s.ekle('b', 'B', 0, B, 10, n);
  let g = s.goster('b', A, n); assert.deepEqual([g.sira, g.puan, g.l[0].unvan, g.l[1].unvan], [2, 40, 'Mahallenin Kraliçesi', undefined]);
  assert.equal(s.ekle('b', 'B', 0, A, 20, n), true); g = s.goster('a', A, n); assert.equal(g.l[0].unvan, 'Mahallenin Kralı'); assert.equal(g.sira, 2);
  s.kaydet(); assert.equal(new Sira(d, mahalleBul(Y)).goster('b', A).puan, 60); assert.ok(!/gizli/.test(readFileSync(d, 'utf8')));
});
test('pazartesi Türkiye saatiyle sıfırlanır', () => {
  const p = Date.parse('2027-01-04T00:00:00+03:00'); assert.equal(hafta(p) - hafta(p - 1), 1); assert.equal(bitis(p - 1), p);
  const s = new Sira(dos(), mahalleBul(Y)); s.h = hafta(p - 1); s.ekle('a', 'A', 0, A, 50, p - 1); assert.equal(s.goster('a', A, p).l.length, 0);
});
