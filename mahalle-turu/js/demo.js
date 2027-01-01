// Elle kurulmuş küçük bir mahalle: menü arka planı, internetsiz deneme ve testler için.
// Overpass ile aynı biçimde veri üretir, yani oyunun geri kalanı farkı bilmez.
import { rng } from './grid.js';

export const DEMO = { name: 'Deneme Mahallesi', detail: 'Hayalî, internetsiz çalışır', lat: 40.18, lon: 29.06, demo: true };

export function demoData(proj) {
  const el = [], R = rng(16);
  let id = 1;
  const g = (x, z) => { const [lat, lon] = proj.latlon(x, z); return { lat, lon }; };
  const nid = (i, j) => 100000 + (i + 20) * 100 + (j + 20);
  const X = [-280, -190, -100, 0, 95, 185, 280], Z = [-270, -185, -95, 0, 90, 180, 270];
  const bend = (x, z) => [x + Math.sin(z / 90) * 9, z + Math.sin(x / 110) * 11];
  const names = ['Çınar Sokak', 'Fırın Sokak', 'Ihlamur Sokak', 'Cumhuriyet Caddesi', 'Terzi Sokak', 'Okul Sokak', 'Dere Sokak'];
  const names2 = ['Bağ Sokak', 'Yokuş Sokak', 'Kahve Sokak', 'Çarşı Caddesi', 'Güneş Sokak', 'Pınar Sokak', 'Kale Sokak'];
  X.forEach((x, i) => el.push({ type: 'way', id: id++, tags: { highway: i === 3 ? 'secondary' : 'residential', name: names[i] }, nodes: Z.map((_, j) => nid(i, j)), geometry: Z.map(z => g(...bend(x, z))) }));
  Z.forEach((z, j) => el.push({ type: 'way', id: id++, tags: { highway: j === 3 ? 'tertiary' : 'residential', name: names2[j] }, nodes: X.map((_, i) => nid(i, j)), geometry: X.map(x => g(...bend(x, z))) }));
  el.push({ type: 'way', id: id++, tags: { railway: 'tram' }, geometry: Z.map(z => { const [a, b] = bend(0, z); return g(a + 1.8, b); }) });
  [[3, 2], [3, 3], [3, 4], [2, 3], [4, 3]].forEach(([i, j]) => el.push({ type: 'node', id: nid(i, j), ...g(...bend(X[i], Z[j])), tags: { highway: 'crossing' } }));
  const shops = ['supermarket', 'hairdresser', 'bakery', 'tailor', 'stationery', 'butcher', 'florist', 'greengrocer'];
  [['hospital', -60, 40], ['police', 60, -45], ['school', 130, 50]].forEach(([amenity, x, z]) => el.push({ type: 'node', id: 6e6 + id++, ...g(x, z), tags: { amenity } }));
  let sh = 0;
  const poly = (c, tags) => { const q = c.map(p => g(...bend(...p))); q.push(q[0]); el.push({ type: 'way', id: id++, tags, geometry: q }); };
  const box = (x, z, w, d) => [[x, z], [x + w, z], [x + w, z + d], [x, z + d]];
  for (let i = 0; i < 6; i++) for (let j = 0; j < 6; j++) {
    const x0 = X[i] + 11, x1 = X[i + 1] - 11, z0 = Z[j] + 11, z1 = Z[j + 1] - 11;
    if (i === 3 && j === 2) { poly(box(x0, z0, x1 - x0, z1 - z0), { leisure: 'park', name: 'Çınarlı Park' }); continue; }
    if (i === 2 && j === 2) { poly(box(x0 + 16, z0 + 16, 34, 30), { building: 'mosque', name: 'Çınarlı Camii' }); poly(box(x0, z0, x1 - x0, z1 - z0), { landuse: 'grass' }); continue; }
    for (const row of [0, 1]) for (let x = x0; x < x1 - 9;) {
      const w = Math.min(11 + R() * 8, x1 - x), d = 15 + R() * 9, z = row ? z1 - d : z0;
      const main = i === 2 || i === 3;
      poly(box(x, z, w, d), { building: 'apartments', 'building:levels': String(main ? 4 + Math.floor(R() * 4) : 2 + Math.floor(R() * 4)) });
      if (j === 2 || j === 3 || main) { const [a, b] = bend(x + w / 2, row ? z1 - 1 : z0 + 1); el.push({ type: 'node', id: id++ + 5e6, ...g(a, b), tags: { shop: shops[sh++ % 8] } }); }
      x += w + (R() < 0.3 ? 5 : 0.2);
    }
  }
  return { elements: el };
}
