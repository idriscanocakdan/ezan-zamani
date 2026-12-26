import { CalculationMethod, Coordinates, PrayerTimes, Qibla, Rounding } from 'adhan';
import type { Konum } from './iller';

export const VAKITLER = ['imsak', 'gunes', 'ogle', 'ikindi', 'aksam', 'yatsi'] as const;
export type Vakit = (typeof VAKITLER)[number];
export type Gun = { yil: number; ay: number; gun: number };
export type Vakitler = Record<Vakit, number>; // epoch ms, tam dakika
export type InceAyar = Partial<Record<Vakit, number>>; // dakika

export const VAKIT_ADI: Record<Vakit, string> = {
  imsak: 'İmsak', gunes: 'Güneş', ogle: 'Öğle', ikindi: 'İkindi', aksam: 'Akşam', yatsi: 'Yatsı',
};

const DAKIKA = 60_000;
const TR_FARK = 3 * 60 * DAKIKA; // Türkiye yıl boyu UTC+3

export function trGunu(ms: number): Gun {
  const d = new Date(ms + TR_FARK);
  return { yil: d.getUTCFullYear(), ay: d.getUTCMonth() + 1, gun: d.getUTCDate() };
}

export function gunEkle(g: Gun, n: number): Gun {
  const d = new Date(Date.UTC(g.yil, g.ay - 1, g.gun + n));
  return { yil: d.getUTCFullYear(), ay: d.getUTCMonth() + 1, gun: d.getUTCDate() };
}

export function gunFarki(a: Gun, b: Gun): number {
  return Math.round((Date.UTC(b.yil, b.ay - 1, b.gun) - Date.UTC(a.yil, a.ay - 1, a.gun)) / 86_400_000);
}

export function saat(ms: number): string {
  return new Date(ms + TR_FARK).toISOString().slice(11, 16);
}

/**
 * Türkiye yöntemiyle hesaplanan vakitler. Resmî Diyanet verisi DEĞİLDİR; 1-2 dakika sapabilir.
 * Oruç için ihtiyatlı yuvarlanır: imsak aşağı, akşam yukarı, diğerleri en yakın dakikaya.
 */
export function vakitleriHesapla(konum: Konum, g: Gun, ayar: InceAyar = {}): Vakitler {
  const yontem = CalculationMethod.Turkey();
  yontem.rounding = Rounding.None;
  const p = new PrayerTimes(
    new Coordinates(konum.enlem, konum.boylam),
    new Date(g.yil, g.ay - 1, g.gun),
    yontem,
  );
  const yuvarla = (d: Date, f: (n: number) => number, v: Vakit) =>
    (f(d.getTime() / DAKIKA) + (ayar[v] ?? 0)) * DAKIKA;
  return {
    imsak: yuvarla(p.fajr, Math.floor, 'imsak'),
    gunes: yuvarla(p.sunrise, Math.round, 'gunes'),
    ogle: yuvarla(p.dhuhr, Math.round, 'ogle'),
    ikindi: yuvarla(p.asr, Math.round, 'ikindi'),
    aksam: yuvarla(p.maghrib, Math.ceil, 'aksam'),
    yatsi: yuvarla(p.isha, Math.round, 'yatsi'),
  };
}

export type Durum = { bugun: Vakitler; simdiki: Vakit; sonraki: Vakit; sonrakiMs: number };

export function durum(konum: Konum, simdi: number, ayar: InceAyar = {}): Durum {
  const g = trGunu(simdi);
  const bugun = vakitleriHesapla(konum, g, ayar);
  const i = VAKITLER.findIndex((v) => bugun[v] > simdi);
  if (i === -1) {
    const yarin = vakitleriHesapla(konum, gunEkle(g, 1), ayar);
    return { bugun, simdiki: 'yatsi', sonraki: 'imsak', sonrakiMs: yarin.imsak };
  }
  return {
    bugun,
    simdiki: i === 0 ? 'yatsi' : VAKITLER[i - 1],
    sonraki: VAKITLER[i],
    sonrakiMs: bugun[VAKITLER[i]],
  };
}

export function kalanMetni(ms: number): string {
  const sn = Math.max(0, Math.ceil(ms / 1000));
  const iki = (n: number) => String(n).padStart(2, '0');
  return `${iki(Math.floor(sn / 3600))}:${iki(Math.floor((sn % 3600) / 60))}:${iki(sn % 60)}`;
}

/** Gerçek kuzeye göre kıble açısı (derece). */
export function kibleAcisi(k: Konum): number {
  return Qibla(new Coordinates(k.enlem, k.boylam));
}
