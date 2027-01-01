// Türkiye il/ilçe/mahalle/köy listesi: çevrimdışı arama ve seçim haritası bunu kullanır.
export const plain = s => s.toLocaleLowerCase('tr').replace(/ı/g, 'i').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, ' ').trim();
let job = null;
export function yerler() {
  return job ||= fetch('veri/yerler.json').then(r => { if (!r.ok) throw new Error('yer listesi ' + r.status); return r.json(); }).then(prepare).catch(e => { job = null; throw e; });
}
export function prepare({ ust, yer }) {
  const up = ust.map(plain);
  return yer.map(([name, lv, u, la, lo]) => ({ name, lv, detail: ust[u], lat: la / 1e4, lon: lo / 1e4, p: plain(name), u: up[u] }));
}
const show = p => ({ name: p.name, detail: p.detail, lat: p.lat, lon: p.lon, lv: p.lv });

// words: genel sözcükleri (sokak, mahalle...) atılmış arama. rest: listede karşılığı olmayan sözcükler.
export function findLocal(list, words) {
  const w = words.map(plain).filter(Boolean), q = w.join(' '); if (!w.length) return { list: [], rest: [] };
  const word = (t, k) => (' ' + t).includes(' ' + k), hits = [];
  for (const p of list) {
    if (!w.some(k => word(p.p, k)) || !w.every(k => word(p.p, k) || word(p.u, k))) continue;
    hits.push([(p.p === q || p.p === q + ' mahallesi' || w.includes(p.p) ? 0 : 10) + p.lv + (p.p.length > 30 ? 2 : 0), p]);
  }
  hits.sort((a, b) => a[0] - b[0]);
  const seen = new Set(), out = [];
  for (const [, p] of hits) { const k = p.p.replace(/ mahallesi$/, '') + '|' + p.u; if (!seen.has(k)) { seen.add(k); out.push(show(p)); } if (out.length > 7) break; }
  if (out.length) return { list: out, rest: [] };
  // Hepsi birden yoksa en küçük tanınan ilçe/il bulunur, kalanı sokak adı sayılır.
  const area = list.filter(p => p.lv <= 1 && w.some(k => p.p === k)).sort((a, b) => b.lv - a.lv || w.filter(k => word(b.u, k)).length - w.filter(k => word(a.u, k)).length);
  if (!area.length) return { list: [], rest: w };
  const a = area[0]; return { list: [show(a)], rest: w.filter(k => k !== a.p && !word(a.u, k)) };
}
export function nearest(list, lat, lon, min, max) {
  let b = null, d = 9; for (const p of list) { if (p.lv < min || p.lv > max) continue; const q = Math.hypot((p.lon - lon) * .77, p.lat - lat); if (q < d) { d = q; b = p; } } return b && show(b);
}
