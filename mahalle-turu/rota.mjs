// Yol tarifi: Overture yol ağı üzerinde en hızlı rota.
import { query } from './overture.mjs';
const HIZ = { motorway: 27, trunk: 22, primary: 15, secondary: 13, tertiary: 11, unclassified: 8, residential: 7.5, living_street: 5, service: 4 };
const KX = la => 111320 * Math.cos(la * Math.PI / 180), KZ = 110574;
const uz = (a, b) => Math.hypot((a[0] - b[0]) * KX(a[1]), (a[1] - b[1]) * KZ);

export function graph(rows) {
  const n = new Map(), seg = [];
  const al = p => { const k = p[0].toFixed(7) + ',' + p[1].toFixed(7); let v = n.get(k); if (!v) n.set(k, v = { p, k: [] }); return v; };
  for (const r of rows) {
    const h = HIZ[r.class]; if (r.subtype !== 'road' || !h) continue;
    let ileri = true, geri = true;
    for (const a of r.access_restrictions || []) if (!a.between && a.access_type === 'denied' && !a.when?.mode && !a.when?.vehicle && !a.when?.during) { if (a.when?.heading === 'backward') geri = false; if (a.when?.heading === 'forward') ileri = false; }
    if (!ileri && !geri) continue;
    const c = r.geometry.type === 'LineString' ? [r.geometry.coordinates] : r.geometry.coordinates, ad = r.names?.primary || '';
    for (const l of c) for (let i = 1; i < l.length; i++) {
      const a = al(l[i - 1]), b = al(l[i]), t = uz(a.p, b.p) / h;
      if (ileri) a.k.push({ b, t, ad }); if (geri) b.k.push({ b: a, t, ad }); seg.push([a, b, ad, h]);
    }
  }
  return seg;
}
function bagla(seg, q, son) { // noktayı en yakın yola iliştirir
  let en = Infinity, s, o; const kx = KX(q[1]);
  for (const g of seg) {
    const ax = (g[0].p[0] - q[0]) * kx, ay = (g[0].p[1] - q[1]) * KZ, dx = (g[1].p[0] - g[0].p[0]) * kx, dy = (g[1].p[1] - g[0].p[1]) * KZ;
    const t = Math.max(0, Math.min(1, -(ax * dx + ay * dy) / (dx * dx + dy * dy || 1))), d = Math.hypot(ax + dx * t, ay + dy * t);
    if (d < en) { en = d; s = g; o = [g[0].p[0] + (g[1].p[0] - g[0].p[0]) * t, g[0].p[1] + (g[1].p[1] - g[0].p[1]) * t]; }
  }
  if (en > 400) return null;
  const v = { p: o, k: [], s };
  const git = (a, b) => a.k.some(k => k.b === b);
  if (son) { if (git(s[0], s[1])) s[0].k.push({ b: v, t: uz(s[0].p, o) / s[3], ad: s[2] }); if (git(s[1], s[0])) s[1].k.push({ b: v, t: uz(s[1].p, o) / s[3], ad: s[2] }); }
  else { if (git(s[0], s[1])) v.k.push({ b: s[1], t: uz(o, s[1].p) / s[3], ad: s[2] }); if (git(s[1], s[0])) v.k.push({ b: s[0], t: uz(o, s[0].p) / s[3], ad: s[2] }); }
  return v;
}
export function solve(seg, from, to) {
  const a = bagla(seg, from, false), z = bagla(seg, to, true); if (!a || !z) return null;
  if (a.s === z.s) { const g = (x, y) => x.k.some(k => k.b === y), ileri = uz(a.s[0].p, a.p) <= uz(a.s[0].p, z.p); if (ileri ? g(a.s[0], a.s[1]) : g(a.s[1], a.s[0])) a.k.push({ b: z, t: uz(a.p, z.p) / a.s[3], ad: a.s[2] }); }
  const f = new Map([[a, 0]]), g = new Map(), bit = new Set(), Y = [[0, a]];
  const it = e => { Y.push(e); let i = Y.length - 1; while (i && Y[(i - 1) >> 1][0] > Y[i][0]) { const j = (i - 1) >> 1; [Y[i], Y[j]] = [Y[j], Y[i]]; i = j; } };
  const cek = () => { const t = Y[0], s = Y.pop(); if (Y.length) { Y[0] = s; for (let i = 0; ;) { let j = 2 * i + 1; if (j >= Y.length) break; if (j + 1 < Y.length && Y[j + 1][0] < Y[j][0]) j++; if (Y[i][0] <= Y[j][0]) break; [Y[i], Y[j]] = [Y[j], Y[i]]; i = j; } } return t; };
  while (Y.length) {
    const v = cek()[1]; if (v === z) break; if (bit.has(v)) continue; bit.add(v);
    for (const k of v.k) { const t = f.get(v) + k.t; if (t < (f.get(k.b) ?? Infinity)) { f.set(k.b, t); g.set(k.b, [v, k.ad]); it([t + uz(k.b.p, z.p) / 27, k.b]); } }
  }
  if (!g.has(z)) return null;
  const yol = [], ad = []; for (let v = z; v; v = g.get(v)?.[0]) { yol.unshift(v.p); if (g.has(v)) ad.unshift(g.get(v)[1]); }
  for (let i = yol.length - 1; i > 0 && yol.length > 2; i--) if (uz(yol[i], yol[i - 1]) < .05) { yol.splice(i, 1); ad.splice(i === yol.length ? i - 1 : i, 1); }
  // dönüşler: kavşakta belirgin açı değişimi
  const donus = []; let top = 0; const kx = KX(yol[0][1]);
  const yon = (p, q) => Math.atan2((q[0] - p[0]) * kx, (q[1] - p[1]) * KZ);
  const ileriden = (i, s) => { let j = i, d = 0; while (j + s >= 0 && j + s < yol.length && d < 14) { d += uz(yol[j], yol[j + s]); j += s; } return yol[j]; };
  for (let i = 1; i < yol.length; i++) {
    top += uz(yol[i - 1], yol[i]); if (i === yol.length - 1) break;
    let d = yon(yol[i], ileriden(i, 1)) - yon(ileriden(i, -1), yol[i]); d = Math.atan2(Math.sin(d), Math.cos(d));
    const ham = Math.abs(Math.atan2(Math.sin(yon(yol[i], yol[i + 1]) - yon(yol[i - 1], yol[i])), Math.cos(yon(yol[i], yol[i + 1]) - yon(yol[i - 1], yol[i]))));
    if (Math.abs(d) < .6 || ham < .35) continue;
    if (donus.length && top - donus.at(-1).m < 12) continue;
    if (ad[i] === ad[i - 1] && ham < .9) continue;
    donus.push({ i, m: Math.round(top), yon: Math.abs(d) > 2.6 ? 'u' : d > 0 ? 'sag' : 'sol', ad: ad[i] || '' });
  }
  return { metre: Math.round(top), saniye: Math.round(f.get(z)), yol: yol.map(p => [+p[1].toFixed(6), +p[0].toFixed(6)]), donus };
}
export async function route(from, to) { // [boylam, enlem]
  if (uz(from, to) > 30000) return { hata: 'uzak' };
  const e = .012 + Math.max(Math.abs(from[0] - to[0]), Math.abs(from[1] - to[1])) * .25;
  const r = await query('yol', [Math.min(from[0], to[0]) - e, Math.min(from[1], to[1]) - e, Math.max(from[0], to[0]) + e, Math.max(from[1], to[1]) + e]);
  return solve(graph(r), from, to) || { hata: 'yol yok' };
}
