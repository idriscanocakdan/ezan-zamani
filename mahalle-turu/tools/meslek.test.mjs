import test from 'node:test';
import assert from 'node:assert/strict';
import { yardim, isAl, bitir, tik, bayrak, oneriler, odul, ihlal } from '../meslek.mjs';
let n = 0;
const kisi = (la, lo = 37) => { const log = []; n++; return { id: n, ip: 'ip' + n, ad: 'k' + n, k: [la, lo, 0, 10, 0], log, ws: { send: s => log.push(JSON.parse(s)) }, son: t => log.findLast(m => m.t === t) }; };
const H = [41.02, 37], T = 1e9, O = odul(2211.48);
const surdur = (l, sn, t) => { for (let i = 0; i < sn * 2; i++) tik(l, .5, t + i * 500); };
test('kargocu varınca ödül alır; varmadan, ışınlanarak ya da iki kez alamaz', () => {
  const k = kisi(41); isAl(k, { rol: 'kargo', hedef: H }, T); bitir(k, T + 200e3); assert.ok(k.son('varmadi'));
  k.k[0] = 41.02; bitir(k, T + 5e3); assert.equal(k.son('odul'), undefined);
  bitir(k, T + 200e3); assert.equal(k.son('odul').kredi, O + Math.round(O * .25)); bitir(k, T + 300e3); assert.equal(k.log.filter(m => m.t === 'odul').length, 1);
});
test('ceza yiyen kargocu temiz sürüş bonusunu kaybeder', () => {
  const k = kisi(41); isAl(k, { rol: 'kargo', hedef: H }, T); ihlal(k, false, T); k.k[0] = 41.02; bitir(k, T + 200e3); assert.equal(k.son('odul').kredi, O); assert.equal(k.son('odul').temiz, 0);
});
test('polis yalnızca ağır ihlal yapanı yakalar', () => {
  const k = kisi(41), p = kisi(41.00005); isAl(p, { rol: 'polis' }, T); surdur([k, p], 10, T); assert.equal(p.son('odul'), undefined);
  ihlal(k, false, T); surdur([k, p], 10, T); assert.equal(p.son('odul'), undefined);
  ihlal(k, true, T + 20e3); assert.equal(bayrak(k, T + 21e3), 16); assert.equal(bayrak(p, T), 8); surdur([k, p], 10, T + 20e3);
  assert.equal(p.log.filter(m => m.t === 'odul').length, 1); assert.equal(k.son('yakalandi').kredi, 50); assert.equal(bayrak(k, T + 31e3), 0);
});
test('uzaklaşan ve 45 saniye kaçan kurtulur, yeni doğan dokunulmaz', () => {
  const k = kisi(41), p = kisi(41.001); isAl(p, { rol: 'polis' }, T); ihlal(k, true, T); surdur([k, p], 60, T); assert.equal(k.son('yakalandi'), undefined); assert.ok(k.son('ara').sn <= 45);
  p.k[0] = 41.00005; k.k[4] = 1; ihlal(k, true, T + 90e3); surdur([k, p], 20, T + 90e3); assert.equal(k.son('yakalandi'), undefined);
});
test('öneriler gerçek ve adı olan sokaklardan gelir', () => {
  const y = (ad, la) => ({ subtype: 'road', class: 'residential', names: ad && { primary: ad }, geometry: { type: 'LineString', coordinates: [[37, la], [37, la], [37, la]] } });
  const o = oneriler([y('Yakın', 41.006), y(null, 41.007), y('Orta', 41.018), y('Uzak', 41.04)], [41, 37]); assert.deepEqual(o.map(x => x.ad), ['Yakın', 'Orta', 'Uzak']); assert.ok(o[2].odul > o[0].odul);
});
test('çekici yalnızca yardım isteyene gider, ikisi de durunca ödül alır', () => {
  const k = kisi(41), c = kisi(41.00005); isAl(c, { rol: 'cekici' }, T); surdur([k, c], 6, T); assert.equal(c.son('odul'), undefined);
  yardim(k, 'bakim'); surdur([k, c], 6, T); assert.equal(c.son('odul'), undefined); yardim(k, 'yakit'); surdur([k, c], 6, T); assert.equal(c.son('odul'), undefined); // hareket hâlinde
  k.k[3] = c.k[3] = 0; surdur([k, c], 10, T); assert.equal(c.log.filter(m => m.t === 'odul').length, 1); assert.equal(k.son('yardim-geldi').ne, 'yakit');
});
