// Yakıt: kilometre yaptıkça azalır, istasyonda ücretsiz dolar. Bitince çekici en yakın istasyona götürür.
export const DEPO_KM = 12;
// Mağaza sürümünde doldurulacak bağlantılar. null iken ilgili düğme hiç görünmez.
// reklam: async () => true (ödüllü reklam sonuna kadar izlendi) | abone: () => boolean (haftalık/aylık/yıllık sınırsız yakıt)
export const gelir = { reklam: null, abone: () => false };
const KEY = 'yakit';
export class Yakit {
  constructor() { let v = NaN; try { v = parseFloat(localStorage.getItem(KEY)); } catch { /* gizli sekme */ } this.v = v >= 0 && v <= 1 ? v : 1; this.saved = this.v; }
  get bitti() { return this.v <= 0 && !gelir.abone(); }
  use(m) { if (!gelir.abone()) this.v = Math.max(0, this.v - m / (DEPO_KM * 1000)); if (Math.abs(this.v - this.saved) > .01 || (!this.v && this.saved)) this.save(); }
  fill(d) { this.v = Math.min(1, this.v + d); if (this.v === 1) this.save(); }
  save() { this.saved = this.v; try { localStorage.setItem(KEY, this.v.toFixed(3)); } catch { /* gizli sekme */ } }
}
