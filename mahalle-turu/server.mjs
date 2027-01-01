// Oyunu sunar, oyuncuları buluşturur, harita isteklerini önbellekler. Çalıştırma: npm start
import http from 'node:http';
import { readFile, writeFile, mkdir, stat } from 'node:fs/promises';
import { readFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import path from 'node:path';
import { WebSocketServer } from 'ws';
import { gzipSync } from 'node:zlib';
import { buildQuery } from './js/geo.js';
import { buildTile, findStreet } from './karo.mjs';
import { route } from './rota.mjs';
import { weather } from './hava.mjs';
import { Sira, mahalleBul, ozet, UNVAN } from './sira.mjs';
import { isAl, yardim, birak, bitir, ihlal, tik, bayrak, oneriler } from './meslek.mjs';
import { hit, TR, renew, query } from './overture.mjs';

const ROOT = import.meta.dirname, CACHE = process.env.ONBELLEK || path.join(ROOT, '.cache');
const TYPES = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8', '.json': 'application/json; charset=utf-8' };
const files = new Map();
const UA = 'mahalle-turu/1.0', OVERPASS = ['https://overpass-api.de/api/interpreter', 'https://overpass.kumi.systems/api/interpreter', 'https://overpass.private.coffee/api/interpreter'];
const MAX_PLAYERS = +process.env.OYUNCU || 300, MAX_PER_IP = 20, SEE = 700, GAP = 12;

// ---------- harita aracısı
const flying = new Map();
function cached(kind, key, days, get) {
  const file = path.join(CACHE, kind + '-' + createHash('sha1').update(key).digest('hex') + '.json');
  if (flying.has(file)) return flying.get(file);
  const job = (async () => {
    const s = await stat(file).catch(() => null);
    if (s && Date.now() - s.mtimeMs < days * 864e5) return readFile(file, 'utf8');
    try { const v = await get(); await mkdir(CACHE, { recursive: true }); await writeFile(file, v); return v; }
    catch (e) { if (s) return readFile(file, 'utf8'); throw e; } // eski kopya hiç yoktan iyidir
  })().finally(() => flying.delete(file));
  flying.set(file, job); return job;
}
async function tile(box) {
  const [s, w, n, e] = box.map(Number);
  if (hit([w, s, e, n], TR)) try { return JSON.stringify(await buildTile(s, w, n, e)); } catch (x) { console.warn('overture', x.message); if (/40[34]/.test(x.message)) renew().catch(() => {}); }
  return overpass(box);
}
async function overpass(box) {
  const ask = async url => {
    const r = await fetch(url, { method: 'POST', body: new URLSearchParams({ data: buildQuery(box) }), headers: { 'User-Agent': UA }, signal: AbortSignal.timeout(25000) });
    if (!r.ok) throw new Error('overpass ' + r.status);
    const t = await r.text(), j = JSON.parse(t); if (j.remark) throw new Error(j.remark); return t;
  };
  let err; for (const u of OVERPASS) try { return await ask(u); } catch (e) { err = e; }
  throw err;
}
let gate = Promise.resolve(); // Nominatim kuralı: saniyede en çok 1 istek
function nominatim(q) {
  const run = gate.then(async () => {
    const r = await fetch('https://nominatim.openstreetmap.org/search?format=jsonv2&limit=6&accept-language=tr&q=' + encodeURIComponent(q), { headers: { 'User-Agent': UA }, signal: AbortSignal.timeout(12000) });
    if (!r.ok) throw new Error('nominatim ' + r.status); return r.text();
  });
  gate = run.catch(() => {}).then(() => new Promise(s => setTimeout(s, 1100))); return run;
}

const hits = new Map(); setInterval(() => hits.clear(), 60000).unref();
const ipOf = q => (process.env.PROXY_ARKASINDA && q.headers['x-forwarded-for']?.split(',').pop().trim()) || q.socket.remoteAddress;

export const server = http.createServer(async (q, r) => {
  const send = (c, b, h = {}) => { r.writeHead(c, { 'X-Content-Type-Options': 'nosniff', ...h }); r.end(b); };
  try {
    const u = new URL(q.url, 'http://x');
    if (q.method !== 'GET') return send(405, '');
    if (u.pathname.startsWith('/api/')) {
      const h = { 'Access-Control-Allow-Origin': '*', 'Content-Type': 'application/json; charset=utf-8' }, ip = ipOf(q);
      hits.set(ip, (hits.get(ip) || 0) + 1); if (hits.get(ip) > 120) return send(429, '[]', h);
      try {
        if (u.pathname === '/api/ara') {
          const s = (u.searchParams.get('q') || '').trim().toLocaleLowerCase('tr').slice(0, 120); if (!s) return send(400, '[]', h);
          return send(200, await cached('ara', s, 30, () => nominatim(s)), h);
        }
        if (u.pathname === '/api/sokak') {
          const s = (u.searchParams.get('q') || '').trim().slice(0, 80), la = +u.searchParams.get('lat'), lo = +u.searchParams.get('lon');
          if (s.length < 2 || !hit([lo, la, lo, la], TR)) return send(400, '[]', h);
          return send(200, await cached('sokak', [s, la.toFixed(2), lo.toFixed(2)].join(), 30, async () => JSON.stringify(await findStreet(s, la, lo))), h);
        }
        if (u.pathname === '/api/rota') {
          const b = (u.searchParams.get('noktalar') || '').split(',').map(Number); // enlem,boylam,enlem,boylam
          if (b.length !== 4 || !b.every(isFinite) || !hit([b[1], b[0], b[1], b[0]], TR) || !hit([b[3], b[2], b[3], b[2]], TR)) return send(400, '{}', h);
          return send(200, JSON.stringify(await route([b[1], b[0]], [b[3], b[2]])), h);
        }
        if (u.pathname === '/api/radyo') return send(200, await readFile(path.join(ROOT, 'veri/radyo.json')), { ...h, 'Cache-Control': 'max-age=600' }); // anlaşmalı kanallar: [{ad, sponsor, parcalar: [mp3 adresi]}]
        if (u.pathname === '/api/isler') {
          const la = +u.searchParams.get('lat'), lo = +u.searchParams.get('lon'), e = .06;
          if (!hit([lo, la, lo, la], TR)) return send(400, '[]', h);
          return send(200, JSON.stringify(oneriler(await query('yol', [lo - e * 1.3, la - e, lo + e * 1.3, la + e]), [la, lo])), { ...h, 'Cache-Control': 'no-store' });
        }
        if (u.pathname === '/api/hava') {
          const la = +u.searchParams.get('lat'), lo = +u.searchParams.get('lon');
          if (!hit([lo, la, lo, la], TR)) return send(400, '{}', h);
          return send(200, await weather(la, lo), { ...h, 'Cache-Control': 'max-age=600' });
        }
        if (u.pathname === '/api/karo') {
          const b = (u.searchParams.get('kutu') || '').split(',').map(Number);
          if (b.length !== 4 || !b.every(isFinite) || b[0] >= b[2] || b[1] >= b[3] || b[2] - b[0] > .007 || b[3] - b[1] > .03 || Math.abs(b[0]) > 75) return send(400, '{}', h);
          const box = b.map(v => v.toFixed(6));
          return send(200, await cached('karo', 'v8' + box, 30, () => tile(box)), h);
        }
      } catch (e) { console.warn(u.pathname, e.message); return send(502, '{}', h); }
      return send(404, '{}', h);
    }
    const p = u.pathname === '/' ? '/index.html' : path.posix.normalize(decodeURIComponent(u.pathname));
    if (!/^\/(index\.html|gizlilik\.html|style\.css|veri\/(turkiye|yerler)\.json|(js|vendor)\/[\w.-]+\.js)$/.test(p)) return send(404, 'Bulunamadı');
    const z = /gzip/.test(q.headers['accept-encoding'] || ''); let f = files.get(p);
    if (!f || process.env.NODE_ENV !== 'production') { const b = await readFile(path.join(ROOT, p)); files.set(p, f = { b, z: null }); }
    if (z) f.z ||= gzipSync(f.b);
    send(200, z ? f.z : f.b, { 'Content-Type': TYPES[path.extname(p)], 'Cache-Control': 'no-cache', Vary: 'Accept-Encoding', ...(z ? { 'Content-Encoding': 'gzip' } : {}) });
  } catch { send(404, 'Bulunamadı'); }
});

// ---------- oyuncular
// Serbest metin takma ad yok: adlar buradan dağıtılır, böylece küfür ve kişisel bilgi sorunu doğmaz.
const A = ['Hızlı', 'Sakin', 'Neşeli', 'Uykusuz', 'Kibar', 'Usta', 'Şanslı', 'Meraklı', 'Acemi', 'Keyifli'], B = ['Serçe', 'Martı', 'Kedi', 'Şoför', 'Kaptan', 'Leylek', 'Tilki', 'Yolcu', 'Kirpi', 'Balıkçı'];
const pick = l => l[Math.floor(Math.random() * l.length)];
const players = new Map(); let ids = 0;
const meters = (a, b) => Math.hypot((a[0] - b[0]) * 110574, (a[1] - b[1]) * 111320 * Math.cos(a[0] * Math.PI / 180));
const okPos = k => Array.isArray(k) && k.length <= 5 && k.length >= 3 && k.every(Number.isFinite) && Math.abs(k[0]) < 85 && Math.abs(k[1]) <= 180 && Math.abs(k[2]) < 1e5;

const gorunum = (p, m) => { if (/^#[0-9a-f]{6}$/.test(m.renk)) p.renk = m.renk; if (Number.isInteger(m.arac) && m.arac >= 0 && m.arac < 5) p.arac = m.arac; if ([0, 1, 2].includes(m.unvan)) p.unvan = m.unvan; };
const sira = new Sira(process.env.SIRA || path.join(CACHE, 'sira.json'), mahalleBul(JSON.parse(readFileSync(path.join(ROOT, 'veri/yerler.json'), 'utf8'))));
setInterval(() => sira.kaydet(), 15000).unref(); for (const s of ['SIGTERM', 'SIGINT']) process.once(s, () => { sira.kaydet(); process.exit(0); });
const puan = (p, n) => { if (sira.ekle(p.kim, p.ad, p.unvan, p.k, n)) for (const o of players.values()) o.known.clear(); }; // taç değişti: isimler yenilensin
const tanit = (p, m) => { if (p.kim || typeof m.kimlik !== 'string' || !/^[0-9a-f]{32}$/.test(m.kimlik)) return; p.kim = ozet(m.kimlik); const n = parseInt(p.kim.slice(0, 8), 16); p.ad = `${A[n % A.length]} ${B[Math.floor(n / 16) % B.length]} ${10 + Math.floor(n / 256) % 990}`; };
const wss = new WebSocketServer({ server, path: '/canli', maxPayload: 4096 });
wss.on('connection', (ws, q) => {
  const ip = ipOf(q);
  if (players.size >= MAX_PLAYERS || [...players.values()].filter(p => p.ip === ip).length >= MAX_PER_IP) return ws.close(1013);
  const me = { id: ++ids, ws, ip, ad: `${pick(A)} ${pick(B)} ${10 + Math.floor(Math.random() * 90)}`, renk: '#f4f4f1', arac: 0, unvan: 2, kim: '', puan: n => puan(me, n), k: null, known: new Set(), n: 0, alive: true };
  players.set(me.id, me);
  ws.on('pong', () => { me.alive = true; }); ws.on('error', () => {}); ws.on('close', () => players.delete(me.id));
  ws.on('message', d => {
    if (++me.n > 60) return ws.close(1008); // saniyede 60 ileti
    let m; try { m = JSON.parse(d); } catch { return; }
    if (m?.t === 'gir' && Array.isArray(m.yer)) {
      const l = m.yer.slice(0, 40).filter(okPos); if (!l.length) return;
      tanit(me, m); gorunum(me, m);
      const others = [...players.values()].filter(p => p !== me && p.k);
      const far = s => Math.min(Infinity, ...others.map(p => meters(s, p.k)));
      let i = l.findIndex(s => far(s) >= GAP);
      if (i < 0) i = l.reduce((b, s, j) => far(s) > far(l[b]) ? j : b, 0);
      me.k = [...l[i].slice(0, 3), 0, 0]; me.known.clear(); for (const p of others) p.known.delete(me.id);
      ws.send(JSON.stringify({ t: 'yer', i, ad: me.ad }));
    } else if (m?.t === 'k' && me.k && okPos(m.k) && m.k.length === 5) me.k = m.k;
    else if (m?.t === 'gorunum') { gorunum(me, m); for (const p of players.values()) p.known.delete(me.id); }
    else if (m?.t === 'sira' && me.k) ws.send(JSON.stringify(sira.goster(me.kim, me.k)));
    else if (m?.t === 'cik') { me.k = null; birak(me); yardim(me, ''); }
    else if (m?.t === 'is') isAl(me, m); else if (m?.t === 'yardim') yardim(me, m.ne); else if (m?.t === 'is-bitir') bitir(me); else if (m?.t === 'is-birak') birak(me); else if (m?.t === 'ihlal') ihlal(me, !!m.agir);
  });
});
setInterval(() => {
  const on = [...players.values()].filter(p => p.k);
  for (const p of on) {
    if (p.ws.readyState !== 1 || p.ws.bufferedAmount > 65536) continue;
    const near = on.map(o => [o, o === p ? Infinity : meters(p.k, o.k)]).filter(e => e[1] < SEE).sort((a, b) => a[1] - b[1]).slice(0, 40).map(e => e[0]), now = new Set(near.map(o => o.id));
    for (const o of near) if (!p.known.has(o.id)) p.ws.send(JSON.stringify({ t: 'kim', id: o.id, ad: o.ad, renk: o.renk, arac: o.arac, ...(sira.kral.has(o.kim) && { tac: UNVAN[o.unvan] }) }));
    p.known = now; p.ws.send(JSON.stringify({ t: 'd', l: near.map(o => [o.id, ...o.k.slice(0, 4), bayrak(o)]) }));
  }
}, 100).unref();
setInterval(() => tik(players.values(), .5), 500).unref();
setInterval(() => { for (const p of players.values()) p.n = 0; }, 1000).unref();
setInterval(() => { for (const p of players.values()) { if (!p.alive) { p.ws.terminate(); continue; } p.alive = false; p.ws.ping(); } }, 20000).unref();

if (process.argv[1] === import.meta.filename) { const port = +process.env.PORT || 8080; server.listen(port, () => console.log('Mahalle Turu: http://localhost:' + port)); }
