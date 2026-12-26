import { useColorScheme } from 'react-native';
import type { Vakit } from './vakit';

/** Üst panel, içinde bulunulan vaktin gökyüzü rengini alır. Hepsi beyaz yazıyla okunur. */
export const GOK: Record<Vakit, string> = {
  imsak: '#33427A', gunes: '#A84F2B', ogle: '#1C6A86', ikindi: '#7D5F1A', aksam: '#8A2F3D', yatsi: '#18223F',
};

const ACIK = { zemin: '#F3F4F6', yuzey: '#FFFFFF', yazi: '#171B26', soluk: '#5A6072', cizgi: '#DDE0E7' };
const KOYU: typeof ACIK = { zemin: '#0E1118', yuzey: '#181C26', yazi: '#EDEFF5', soluk: '#A0A7B8', cizgi: '#2A3040' };

export function useTema() {
  return useColorScheme() === 'dark' ? KOYU : ACIK;
}
