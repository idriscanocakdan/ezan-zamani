// Meslekler: kargocu teslimat yapar, polis ağır trafik ihlali yapan oyuncunun peşine düşer.
// Ödülü sunucu hesaplar. Kurala uyan oyuncuya polis dokunamaz.
export const KURAL = { sure: 4, mesafe: 14, aranma: 45, ceza: 50, yardim: 60, gorus: 1500, varis: 70, hiz: 45, temiz: .25 };
export const metre = (a, b) => Math.hypot((a[0] - b[0]) * 110574, (a[1] - b[1]) * 111320 * Math.cos(a[0] * Math.PI / 180));
export const odul = m => Math.round(40 + m / 1000 * 45);
const at = (p, m) => { try { p.ws.send(JSON.stringify(m)); } catch { /* kopmuş */ } };

// Çekici yakıtı biten, tamirci bakımı gelen oyuncuya gider. İkisi de yavaşken 4 saniye yan yana durunca yardım tamam.
export const YARDIM = { cekici: 'yakit', tamirci: 'bakim' };
export function yardim(p, ne) { p.yardim = Object.values(YARDIM).includes(ne) ? ne : ''; }
export function isAl(p, m, now = Date.now()) {
  if (!p.k) return;
  if (m.rol === 'kargo') {
    const h = m.hedef; if (!Array.isArray(h) || h.length !== 2 || !h.every(Number.isFinite)) return;
    const d = metre(p.k, h); if (d < 200 || d > 30000) return at(p, { t: 'is', rol: null, neden: 'mesafe' });
    p.is = { rol: 'kargo', h, d, bas: now, deger: odul(d), ihlal: 0 }; at(p, { t: 'is', rol: 'kargo', deger: p.is.deger });
  } else if (YARDIM[m.rol]) { p.is = { rol: m.rol, kim: 0, dolum: 0 }; at(p, { t: 'is', rol: m.rol });
  } else if (m.rol === 'polis') { p.is = { rol: 'polis', kim: 0, dolum: 0 }; at(p, { t: 'is', rol: 'polis' }); }
}
export function birak(p) { p.is = null; }
export function ihlal(p, agir, now = Date.now()) {
  if (!p.k || p.is?.rol === 'polis') return;
  if (p.is) p.is.ihlal++; if (agir) p.aranan = now + KURAL.aranma * 1000;
}
export function bitir(p, now = Date.now()) {
  const s = p.is; if (s?.rol !== 'kargo' || !p.k) return at(p, { t: 'is', rol: null, neden: 'yok' });
  if (metre(p.k, s.h) > KURAL.varis || (now - s.bas) / 1000 < s.d / KURAL.hiz) return at(p, { t: 'varmadi' });
  p.is = null; const temiz = s.ihlal ? 0 : Math.round(s.deger * KURAL.temiz); p.puan?.(s.deger + temiz);
  at(p, { t: 'odul', kredi: s.deger + temiz, neden: 'teslim', temiz });
}
export const bayrak = (p, now = Date.now()) => (p.k[4] & 3) | (p.is?.rol === 'kargo' ? 4 : p.is?.rol === 'polis' ? 8 : 0) | (p.aranan > now ? 16 : 0);

export function tik(players, dt, now = Date.now()) {
  const on = [...players].filter(p => p.k), ar = on.filter(p => p.aranan > now); for (const a of ar) a.tehdit = 0;
  for (const h of on.filter(p => p.is?.rol === 'polis')) {
    const s = h.is, e = ar.filter(k => k !== h && k.ip + k.ad !== h.ip + h.ad).map(k => [k, metre(h.k, k.k)]).filter(x => x[1] < KURAL.gorus).sort((a, b) => a[1] - b[1])[0];
    if (e?.[0].id !== s.kim) s.dolum = 0; s.kim = e?.[0].id || 0;
    if (e) {
      const [k, m] = e;
      if (m < KURAL.mesafe && !((h.k[4] | k.k[4]) & 1)) s.dolum += dt / KURAL.sure; else s.dolum = Math.max(0, s.dolum - dt / KURAL.sure * .6);
      k.tehdit = Math.max(k.tehdit, s.dolum);
      if (s.dolum >= 1) { k.aranan = 0; s.dolum = 0; s.kim = 0; h.yakalama = (h.yakalama || 0) + 1; if (h.yakalama <= 10) h.puan?.(KURAL.ceza); /* anlaşmalı yakalamaya sınır */ at(h, { t: 'odul', kredi: KURAL.ceza, neden: 'polis', kim: k.ad }); at(k, { t: 'yakalandi', kredi: KURAL.ceza, kim: h.ad }); }
    }
    at(h, { t: 'isd', ...(e && { kim: e[0].ad, yer: e[0].k.slice(0, 2), m: Math.round(e[1]) }), dolum: +s.dolum.toFixed(2) });
  }
  for (const h of on) if (YARDIM[h.is?.rol]) {
    const s = h.is, e = on.filter(k => k !== h && k.yardim === YARDIM[s.rol] && k.ip + k.ad !== h.ip + h.ad).map(k => [k, metre(h.k, k.k)]).filter(x => x[1] < 3000).sort((a, b) => a[1] - b[1])[0];
    if (e?.[0].id !== s.kim) s.dolum = 0; s.kim = e?.[0].id || 0;
    if (e) {
      const [k, m] = e, dur = Math.abs(h.k[3]) < 2 && Math.abs(k.k[3]) < 2; s.dolum = m < KURAL.mesafe && dur ? s.dolum + dt / KURAL.sure : 0;
      if (s.dolum >= 1) { const ne = k.yardim; k.yardim = ''; s.dolum = 0; s.kim = 0; h.yakalama = (h.yakalama || 0) + 1; if (h.yakalama <= 10) h.puan?.(KURAL.yardim); at(h, { t: 'odul', kredi: KURAL.yardim, neden: 'yardim', kim: k.ad }); at(k, { t: 'yardim-geldi', ne, kim: h.ad }); }
    }
    at(h, { t: 'isd', ...(e && { kim: e[0].ad, yer: e[0].k.slice(0, 2), m: Math.round(e[1]) }), dolum: +s.dolum.toFixed(2) });
  }
  for (const a of ar) if (a.aranan) at(a, { t: 'ara', sn: Math.ceil((a.aranan - now) / 1000), tehdit: +a.tehdit.toFixed(2) });
}

// Gerçek, adı olan sokaklardan üç teslimat önerisi
const YUK = [['Sıcak ekmek', 'Küçük paket', 'Çiçek buketi', 'Yemek siparişi'], ['Koli', 'Kırılacak eşya', 'Market siparişi', 'Yedek parça'], ['Ev eşyası', 'Büyük koli', 'Fındık çuvalı', 'Beyaz eşya']], HALKA = [[350, 1100], [1300, 2800], [3200, 6500]];
export function oneriler(yollar, yer, r = Math.random) {
  return HALKA.map(([a, b], i) => {
    const l = []; for (const y of yollar) { const n = y.names?.primary; if (y.subtype !== 'road' || !n || !/^(primary|secondary|tertiary|residential|unclassified|living_street)$/.test(y.class)) continue; const c = y.geometry.type === 'LineString' ? y.geometry.coordinates : y.geometry.coordinates[0], p = c[c.length >> 1], m = metre(yer, [p[1], p[0]]); if (m > a && m < b) l.push([n, p, m]); }
    if (!l.length) return null; const [ad, p, m] = l[Math.floor(r() * l.length)];
    return { yuk: YUK[i][Math.floor(r() * 4)], ad, la: +p[1].toFixed(6), lo: +p[0].toFixed(6), m: Math.round(m), odul: odul(m) };
  }).filter(Boolean);
}
