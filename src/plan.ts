import type { Konum } from './iller';
import { gunEkle, saat, trGunu, vakitleriHesapla, VAKIT_ADI, VAKITLER, type InceAyar, type Vakit } from './vakit';

export type BildirimAyari = { acik: boolean; vakitler: Record<Vakit, boolean>; once: number };
export type Planli = { ms: number; baslik: string; metin: string };

/** iOS en fazla 64 bekleyen bildirim tutar; pay bırakıyoruz. */
export const SINIR = 60;

/** Önümüzdeki bildirimler. Sonuncusu, planın sürmesi için uygulamayı açtırır. */
export function bildirimPlani(konum: Konum, b: BildirimAyari, ayar: InceAyar, simdi: number): Planli[] {
  if (!b.acik) return [];
  const secili = VAKITLER.filter((v) => b.vakitler[v]);
  if (secili.length === 0) return [];
  const plan: Planli[] = [];
  const bugun = trGunu(simdi);
  // Tek vakit seçiliyken de en fazla 30 gün ileri git.
  for (let i = 0; i < 30; i++) {
    const v = vakitleriHesapla(konum, gunEkle(bugun, i), ayar);
    for (const ad of secili) {
      if (b.once > 0) {
        plan.push({ ms: v[ad] - b.once * 60_000, baslik: `${VAKIT_ADI[ad]} vaktine ${b.once} dakika`, metin: `${konum.ad}, ${saat(v[ad])}` });
      }
      plan.push({ ms: v[ad], baslik: `${VAKIT_ADI[ad]} vakti`, metin: `${konum.ad}, ${saat(v[ad])}` });
    }
  }
  const secilen = plan.filter((p) => p.ms > simdi).sort((a, c) => a.ms - c.ms).slice(0, SINIR - 1);
  const son = secilen[secilen.length - 1];
  return [...secilen, { ms: son.ms + 60_000, baslik: 'Bildirimlerin bitmek üzere', metin: 'Sürmesi için uygulamayı bir kez aç.' }];
}
