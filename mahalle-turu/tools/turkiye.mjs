// Türkiye haritasını ve il/ilçe/mahalle/köy listesini üretir: node tools/turkiye.mjs  (yılda birkaç kez yeter)
import { writeFile, mkdir } from 'node:fs/promises';
import { buildIndex, readGroup, hit, TR } from '../overture.mjs';
const out = new URL('../veri/', import.meta.url); await mkdir(out, { recursive: true });
const ix = (await buildIndex({ alan: 'theme=divisions/type=division_area', yer: 'theme=divisions/type=division' }, console.log)).tur;
const inTR = b => hit([b.xmin, b.ymin, b.xmax, b.ymax], TR);

const simplify = (p, eps) => { // Douglas-Peucker
  const keep = new Uint8Array(p.length); keep[0] = keep[p.length - 1] = 1; const st = [[0, p.length - 1]];
  while (st.length) { const [a, b] = st.pop(); let m = 0, k = 0; const dx = p[b][0] - p[a][0], dy = p[b][1] - p[a][1], l = Math.hypot(dx, dy); for (let i = a + 1; i < b; i++) { const d = l ? Math.abs((p[i][0] - p[a][0]) * dy - (p[i][1] - p[a][1]) * dx) / l : Math.hypot(p[i][0] - p[a][0], p[i][1] - p[a][1]); if (d > m) { m = d; k = i; } } if (m > eps) { keep[k] = 1; st.push([a, k], [k, b]); } }
  return p.filter((_, i) => keep[i]);
};
const size = r => Math.abs(r.reduce((s, a, i) => { const b = r[(i + 1) % r.length]; return s + a[0] * b[1] - b[0] * a[1]; }, 0)) / 2;
const il = [], ilce = [];
for (const g of ix.alan) for (const r of await readGroup(g, ['bbox', 'country', 'subtype', 'class', 'names', 'geometry'])) {
  if (r.country !== 'TR' || !inTR(r.bbox) || r.class !== 'land' || !/^(region|county)$/.test(r.subtype)) continue;
  const reg = r.subtype === 'region', eps = reg ? .008 : .004, ps = (r.geometry.type === 'Polygon' ? [r.geometry.coordinates] : r.geometry.coordinates).map(p => p[0]).filter(p => size(p) > (reg ? .0015 : .0008));
  (reg ? il : ilce).push({ ad: r.names.primary, h: ps.map(p => simplify(p, eps).flatMap(c => [Math.round(c[0] * 1000), Math.round(c[1] * 1000)])) });
}
const yer = [], ust = [], no = new Map(), LV = { region: 0, county: 1, localadmin: 2, locality: 2, macrohood: 3, neighborhood: 3, microhood: 3 }, tally = {};
for (const g of ix.yer) for (const r of await readGroup(g, ['bbox', 'country', 'subtype', 'class', 'names', 'geometry', 'hierarchies', 'population'])) {
  if (r.country !== 'TR' || !(r.subtype in LV) || !r.names?.primary) continue; tally[r.subtype] = (tally[r.subtype] || 0) + 1;
  const h = r.hierarchies?.[0] || [], up = ['county', 'region'].map(s => h.find(q => q.subtype === s)?.name).filter(n => n && n !== r.names.primary).join(', ');
  if (!no.has(up)) { no.set(up, ust.length); ust.push(up); }
  const [x, y] = r.geometry.coordinates; yer.push([r.names.primary, LV[r.subtype], no.get(up), Math.round(y * 1e4), Math.round(x * 1e4)]);
}
yer.sort((a, b) => a[1] - b[1] || a[0].localeCompare(b[0], 'tr'));
await writeFile(new URL('turkiye.json', out), JSON.stringify({ il, ilce })); await writeFile(new URL('yerler.json', out), JSON.stringify({ ust, yer }));
console.log('il', il.length, 'ilçe', ilce.length, 'yer', yer.length, tally);
