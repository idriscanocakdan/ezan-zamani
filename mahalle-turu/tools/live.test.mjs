import test from 'node:test';
import assert from 'node:assert/strict';
import { server } from '../server.mjs';
import { searchSteps, parseCoords } from '../js/geo.js';

await new Promise(r => server.listen(0, r));
const port = server.address().port;
function client() {
  const ws = new WebSocket(`ws://localhost:${port}/canli`), log = [];
  ws.onmessage = e => log.push(JSON.parse(e.data));
  const until = async f => { for (let i = 0; i < 100; i++) { const m = log.findLast(f); if (m) return m; await new Promise(r => setTimeout(r, 20)); } throw new Error('ileti gelmedi'); };
  return { ws, log, until, open: new Promise(r => { ws.onopen = r; }), send: m => ws.send(JSON.stringify(m)) };
}
const yer = [0, 1, 2, 3].map(i => [41.1262 + i * .0002, 37.2854, 0]); // ~22 m arayla

test('aynı yeri seçen üç oyuncu ayrı noktalarda doğar ve birbirini görür', async () => {
  const c = [client(), client(), client()], seats = []; await Promise.all(c.map(x => x.open));
  c.forEach(x => x.send({ t: 'gir', renk: '#9c1f24', yer }));
  for (const x of c) seats.push((await x.until(m => m.t === 'yer')).i);
  assert.deepEqual(seats.sort(), [0, 1, 2]);
  const d = await c[0].until(m => m.t === 'd' && m.l.length === 2); assert.equal(d.l.length, 2);
  assert.ok((await c[0].until(m => m.t === 'kim')).ad.length > 4);
  c[1].send({ t: 'k', k: [41.13, 37.2854, 1, 5, 0] }); await c[0].until(m => m.t === 'd' && m.l.some(p => p[1] === 41.13));
  c[1].ws.close(); await new Promise(r => setTimeout(r, 300)); assert.equal(c[0].log.at(-1).l.length, 1);
  c.forEach(x => x.ws.close());
});
test('uzaktaki oyuncu görünmez, bozuk veri sunucuyu düşürmez', async () => {
  const a = client(), b = client(); await Promise.all([a.open, b.open]);
  a.send({ t: 'gir', renk: '<x>', yer: [[41.1, 37.2, 0]] }); b.send({ t: 'gir', renk: '#000000', yer: [[39.9, 32.8, 0]] });
  a.ws.send('{bozuk'); a.send(null); a.send({ t: 'k', k: ['x', null] }); a.send({ t: 'gir', yer: [5] });
  await b.until(m => m.t === 'yer'); await new Promise(r => setTimeout(r, 250));
  assert.deepEqual(a.log.at(-1).l, []); a.ws.close(); b.ws.close();
});
test('sunucu yalnızca oyun dosyalarını verir, kutuyu denetler', async () => {
  const g = p => fetch(`http://localhost:${port}${p}`).then(r => r.status);
  assert.equal(await g('/'), 200); assert.equal(await g('/js/main.js'), 200);
  for (const p of ['/server.mjs', '/package.json', '/js/..%2fserver.mjs', '/%2e%2e/README.md', '/js/%00.js']) assert.equal(await g(p), 404, p);
  assert.equal(await g('/api/karo?kutu=40,29,41,30'), 400); assert.equal(await g('/api/karo?kutu=a'), 400);
});
test('arama adımları ve koordinat', () => {
  assert.deepEqual(searchSteps('Ünye Sinandede Sokak').words, ['ünye', 'sinandede']);
  assert.ok(searchSteps('Ünye Sinandede Mah. 5 Sk.').full.includes('ünye sinandede'));
  assert.deepEqual(parseCoords('https://www.google.com/maps/@41.1271,37.2812,17z'), { lat: 41.1271, lon: 37.2812 });
  assert.equal(parseCoords('Ünye'), null);
});
test.after(() => { server.closeAllConnections(); server.close(); });
test('takma ad aynı cihazda sabit kalır, gizli anahtar kimseye gitmez, sıralama yanıtlanır', async () => {
  const a = client(), b = client(), k = 'ab'.repeat(16); await Promise.all([a.open, b.open]);
  a.send({ t: 'gir', kimlik: k, unvan: 1, renk: '#000000', yer }); const ad = (await a.until(m => m.t === 'yer')).ad; a.send({ t: 'sira' });
  const s = await a.until(m => m.t === 'sira'); assert.ok(s.yer && s.bitis > Date.now() / 1000);
  b.send({ t: 'gir', renk: '#000000', yer }); await b.until(m => m.t === 'kim'); assert.ok(!JSON.stringify(b.log).includes(k));
  a.ws.close(); await new Promise(r => setTimeout(r, 200)); const c = client(); await c.open; c.send({ t: 'gir', kimlik: k, yer }); assert.equal((await c.until(m => m.t === 'yer')).ad, ad); b.ws.close(); c.ws.close();
});
