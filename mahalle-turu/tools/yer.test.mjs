import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { prepare, findLocal, nearest, plain } from '../js/yerler.js';
import { clipRing, clipLine, peaks } from '../karo.mjs';
const list = prepare(JSON.parse(await readFile(new URL('../veri/yerler.json', import.meta.url))));
const f = (...w) => findLocal(list, w);

test('81 il, Türkçe harfsiz arama', () => {
  assert.equal(list.filter(p => p.lv === 0).length, 81); assert.equal(plain('Iğdır ŞİŞLİ'), 'igdir sisli');
  assert.equal(f('unye').list[0].name, 'Ünye'); assert.match(f('ünye').list[0].detail, /Ordu/);
  assert.match(f('caferağa', 'kadıköy').list[0].detail, /Kadıköy/); assert.deepEqual(f('moda', 'kadıköy').rest, ['moda']); assert.equal(f('çekirge', 'bursa').list[0].name.startsWith('Çekirge'), true);
});
test('tanınmayan sözcük sokak adı olarak ilçeye kalır', () => {
  const r = f('ünye', 'sinandede'); assert.equal(r.list[0].name, 'Ünye'); assert.deepEqual(r.rest, ['sinandede']);
  assert.equal(f('zzzqqq').list.length, 0);
});
test('haritada dokunulan yere en yakın ilçe', () => assert.equal(nearest(list, 41.12, 37.28, 1, 1).name, 'Ünye'));
test('kırpma ve ağaç tepeleri', () => {
  const r = clipRing([[-5, -5], [5, -5], [5, 5], [-5, 5], [-5, -5]], [0, 0, 1, 1]); assert.ok(r.every(p => p[0] >= 0 && p[0] <= 1 && p[1] >= 0 && p[1] <= 1)); assert.equal(clipRing([[3, 3], [4, 3], [4, 4], [3, 3]], [0, 0, 1, 1]), null);
  const a = new Float32Array(900); a[15 * 30 + 15] = 12; a[15 * 30 + 16] = 11; a[5 * 30 + 5] = 6; assert.deepEqual(peaks(a, 30, 30), [[15, 15, 12], [5, 5, 6]]);
});
test('uzun yol karo sınırında kesilir, komşu parça aynı noktadan başlar', () => {
  const l = [[-3, .2], [.5, .4], [3, .9]], a = clipLine(l, [0, 0, 1, 1]), b = clipLine(l, [1, 0, 2, 1]);
  assert.equal(a.length, 1); assert.equal(a[0][0][0], 0); assert.deepEqual(a[0].at(-1), b[0][0]); assert.deepEqual(a[0][1], [.5, .4]);
  assert.equal(clipLine([[.5, .5], [1.5, .5], [1.5, .8], [.5, .8]], [0, 0, 1, 1]).length, 2); assert.deepEqual(clipLine([[2, 2], [3, 3]], [0, 0, 1, 1]), []);
});
