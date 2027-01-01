// Haftalık mahalle sıralaması. Puanı yalnızca sunucunun verdiği ödüller getirir, satın alınamaz.
// Kişisel bilgi tutulmaz: cihazın ürettiği gizli anahtarın özeti ve sunucunun dağıttığı takma ad saklanır.
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync, renameSync } from 'node:fs';
export const UNVAN = ['Mahallenin Kralı', 'Mahallenin Kraliçesi', 'Mahallenin Efsanesi'];
export const ozet = s => createHash('sha256').update('mahalle' + s).digest('hex').slice(0, 24);
// Hafta pazartesi 00.00'da (Türkiye saati) başlar. 1970-01-05 pazartesiydi.
const GUN = 864e5, TR = 3 * 36e5;
export const hafta = (now = Date.now()) => Math.floor((now + TR - 4 * GUN) / (7 * GUN));
export const bitis = (now = Date.now()) => (hafta(now) + 1) * 7 * GUN + 4 * GUN - TR;

export function mahalleBul(yerler) {
  const { ust, yer } = yerler, kova = new Map();
  for (const y of yer) if (y[1] >= 2) { const k = Math.floor(y[3] / 500) + ',' + Math.floor(y[4] / 500); if (!kova.has(k)) kova.set(k, []); kova.get(k).push(y); }
  return ([la, lo]) => {
    const a = la * 1e4, b = lo * 1e4, c = Math.cos(la * Math.PI / 180); let en = Infinity, s = null;
    for (let i = -3; i <= 3; i++) for (let j = -3; j <= 3; j++) for (const y of kova.get((Math.floor(a / 500) + i) + ',' + (Math.floor(b / 500) + j)) || []) { const m = Math.hypot(y[3] - a, (y[4] - b) * c) + (y[1] === 2 ? 300 : 0); // semt ve mahalle, ilçe merkezinden önce gelir
      if (m < en) { en = m; s = y; } }
    return s && { ad: s[0], ust: ust[s[2]], no: [s[0], s[2], s[3], s[4]].join('|') };
  };
}
export class Sira {
  constructor(dosya, bul) { this.dosya = dosya; this.bul = bul; this.h = hafta(); this.m = new Map(); this.kral = new Map(); this.kirli = false; try { const d = JSON.parse(readFileSync(dosya, 'utf8')); if (d.h === this.h) { this.m = new Map(d.m.map(([k, l]) => [k, new Map(l)])); for (const k of this.m.keys()) this.tac(k); } } catch { /* ilk açılış */ } }
  yeni(now) { if (hafta(now) !== this.h) { this.h = hafta(now); this.m.clear(); this.kral.clear(); this.kirli = true; } }
  liste(no) { return [...(this.m.get(no) || [])].sort((a, b) => b[1].puan - a[1].puan || a[1].t - b[1].t); }
  tac(no) { for (const [k, v] of this.kral) if (v === no) this.kral.delete(k); const b = this.liste(no)[0]; if (b) this.kral.set(b[0], no); }
  ekle(kim, ad, unvan, konum, puan, now = Date.now()) {
    this.yeni(now); const y = kim && this.bul(konum); if (!y) return false;
    if (!this.m.has(y.no)) this.m.set(y.no, new Map()); const l = this.m.get(y.no), e = l.get(kim) || { puan: 0 };
    const once = [...this.kral.entries()].join(); l.set(kim, { ad, unvan, puan: e.puan + puan, t: now }); this.tac(y.no); this.kirli = true;
    return once !== [...this.kral.entries()].join(); // taç el değiştirdi
  }
  goster(kim, konum, now = Date.now()) {
    this.yeni(now); const y = this.bul(konum), l = y ? this.liste(y.no) : [], i = l.findIndex(e => e[0] === kim);
    return { t: 'sira', yer: y?.ad || '', ust: y?.ust || '', bitis: Math.round(bitis(now) / 1000), l: l.slice(0, 8).map(([k, v], n) => ({ ad: v.ad, puan: v.puan, ...(n === 0 && { unvan: UNVAN[v.unvan] || UNVAN[2] }), ...(k === kim && { ben: 1 }) })), sira: i + 1, puan: i < 0 ? 0 : l[i][1].puan };
  }
  kaydet() { if (!this.kirli) return; this.kirli = false; const g = this.dosya + '.yeni'; writeFileSync(g, JSON.stringify({ h: this.h, m: [...this.m].map(([k, l]) => [k, [...l]]) })); renameSync(g, this.dosya); }
}
