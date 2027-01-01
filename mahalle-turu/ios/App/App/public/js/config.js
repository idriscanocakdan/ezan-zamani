// Canlı sunucunun adresi, ör. 'https://oyun.example.com'. Boşsa sayfanın geldiği sunucu kullanılır.
// Mağaza uygulamasında mutlaka doldurulmalı: uygulama içinde "aynı sunucu" diye bir şey yok.
export const SERVER = '';
const app = !!globalThis.Capacitor?.isNativePlatform?.();
export const BASE = SERVER || (app || !globalThis.location ? '' : location.origin);
