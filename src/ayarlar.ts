import AsyncStorage from '@react-native-async-storage/async-storage';
import type { Konum } from './iller';
import type { BildirimAyari } from './plan';
import type { InceAyar } from './vakit';

export type Ayarlar = { konum: Konum | null; bildirim: BildirimAyari; inceAyar: InceAyar };

export const VARSAYILAN: Ayarlar = {
  konum: null,
  bildirim: {
    acik: false,
    once: 0,
    vakitler: { imsak: true, gunes: false, ogle: true, ikindi: true, aksam: true, yatsi: true },
  },
  inceAyar: {},
};

const ANAHTAR = 'ayarlar-v1';

export async function ayarlariOku(): Promise<Ayarlar> {
  try {
    const ham = await AsyncStorage.getItem(ANAHTAR);
    return ham ? { ...VARSAYILAN, ...JSON.parse(ham) } : VARSAYILAN;
  } catch {
    return VARSAYILAN;
  }
}

export async function ayarlariYaz(a: Ayarlar): Promise<void> {
  await AsyncStorage.setItem(ANAHTAR, JSON.stringify(a));
}
