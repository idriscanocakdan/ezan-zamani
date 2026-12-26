import { gunEkle, gunFarki, type Gun } from './vakit';

/** Basında yer alan Diyanet 2027 takvimine göre. Yeni yıl açıklanınca güncellenmeli. */
export const RAMAZAN = { yil: 2027, ilkGun: { yil: 2027, ay: 2, gun: 8 } as Gun, gunSayisi: 29 };

export const DINI_GUNLER: { ad: string; tarih: Gun }[] = [
  { ad: 'Miraç Kandili', tarih: { yil: 2027, ay: 1, gun: 4 } },
  { ad: 'Berat Kandili', tarih: { yil: 2027, ay: 1, gun: 22 } },
  { ad: 'Ramazan', tarih: RAMAZAN.ilkGun },
  { ad: 'Kadir Gecesi', tarih: { yil: 2027, ay: 3, gun: 5 } },
  { ad: 'Ramazan Bayramı', tarih: { yil: 2027, ay: 3, gun: 9 } },
];

export function ramazanGunleri(): Gun[] {
  return Array.from({ length: RAMAZAN.gunSayisi }, (_, i) => gunEkle(RAMAZAN.ilkGun, i));
}

export function siradakiGun(bugun: Gun): { ad: string; kalan: number } | null {
  const g = DINI_GUNLER.find((d) => gunFarki(bugun, d.tarih) >= 0);
  return g ? { ad: g.ad, kalan: gunFarki(bugun, g.tarih) } : null;
}

const AYLAR = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
const GUNLER = ['Pazar', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi'];

export function tarihMetni(g: Gun, uzun = true): string {
  const hafta = GUNLER[new Date(Date.UTC(g.yil, g.ay - 1, g.gun)).getUTCDay()];
  return uzun ? `${g.gun} ${AYLAR[g.ay - 1]} ${hafta}` : `${g.gun} ${AYLAR[g.ay - 1]}`;
}
