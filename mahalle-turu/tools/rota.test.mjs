import test from 'node:test';
import assert from 'node:assert/strict';
import { graph, solve } from '../rota.mjs';
const y = (ad, c, tek) => ({ subtype: 'road', class: 'residential', names: { primary: ad }, geometry: { type: 'LineString', coordinates: c }, access_restrictions: tek ? [{ access_type: 'denied', when: { heading: 'backward' } }] : null });
const A = [37, 41], B = [37.002, 41], C = [37.002, 41.002], D = [37, 41.002];
test('sağa dönüş ve sokak adı', () => {
  const r = solve(graph([y('Çarşı', [D, C]), y('Liman', [C, B])]), D, B);
  assert.equal(r.donus.length, 1); assert.equal(r.donus[0].yon, 'sag'); assert.equal(r.donus[0].ad, 'Liman'); assert.ok(Math.abs(r.metre - 389) < 4);
});
test('tek yön tersinden girilmez', () => {
  const g = () => graph([y('Kısa', [B, A], true), y('Batı', [A, D]), y('Kuzey', [D, C]), y('Doğu', [C, B])]);
  assert.equal(solve(g(), A, B).yol.length, 4); assert.equal(solve(g(), B, A).yol.length, 2);
});
test('aynı sokakta ve bağlantısız yolda', () => {
  assert.equal(solve(graph([y('Kısa', [A, B])]), [37.0005, 41], [37.0015, 41]).yol.length, 2);
  assert.equal(solve(graph([y('a', [A, B]), y('b', [D, C])]), A, C), null);
});
