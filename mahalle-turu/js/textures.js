// Cephe, dükkân, asfalt, gökyüzü ve tabela dokuları: tuvale çizilir.
import * as THREE from 'three';
import { rng } from './grid.js';

function cv(w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; return [c, c.getContext('2d')]; }
function tex(c, srgb = true) {
  const t = new THREE.CanvasTexture(c);
  t.wrapS = t.wrapT = THREE.RepeatWrapping; t.anisotropy = 4;
  if (srgb) t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

function speckle(g, w, h, n, R, dark, light) {
  for (let i = 0; i < n; i++) { g.fillStyle = R() < .5 ? dark : light; g.fillRect(R() * w, R() * h, 1 + R() * 2, 1 + R() * 2); }
}

// 4x4 göz: her göz 3 m x 3 m bir pencere aralığı. kind: 0 daire, 1 geniş pencere, 2 ofis
export function facade(kind) {
  const S = 128, [c, g] = cv(S * 4, S * 4), [e, h] = cv(S * 4, S * 4), R = rng(40 + kind);
  g.fillStyle = '#fff'; g.fillRect(0, 0, 512, 512);
  speckle(g, 512, 512, 2600, R, 'rgba(90,80,70,.07)', 'rgba(255,255,255,.3)');
  h.fillStyle = '#000'; h.fillRect(0, 0, 512, 512);
  for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) {
    const x = i * S, y = j * S;
    if (kind !== 2) { g.fillStyle = 'rgba(70,60,50,.16)'; g.fillRect(x, y, S, 4); g.fillStyle = 'rgba(255,255,255,.5)'; g.fillRect(x, y + 4, S, 2); }
    const w = [58, 88, 116][kind], ht = [66, 70, 84][kind], a = x + (S - w) / 2, b = y + [28, 26, 22][kind];
    g.fillStyle = kind === 2 ? '#8b9399' : '#f7f6f1'; g.fillRect(a - 5, b - 5, w + 10, ht + 10);
    const gr = g.createLinearGradient(0, b, 0, b + ht);
    gr.addColorStop(0, '#6f8aa0'); gr.addColorStop(.5, '#3b4d5c'); gr.addColorStop(1, '#27343e');
    g.fillStyle = gr; g.fillRect(a, b, w, ht);
    const r = R();
    if (kind !== 2 && r < .55) { g.fillStyle = ['rgba(238,230,214,.75)', 'rgba(214,196,170,.7)', 'rgba(240,240,240,.7)'][Math.floor(R() * 3)]; r < .3 ? g.fillRect(a, b, w, ht * (.25 + R() * .5)) : (g.fillRect(a, b, w * .24, ht), g.fillRect(a + w * .76, b, w * .24, ht)); }
    g.fillStyle = kind === 2 ? '#8b9399' : '#f7f6f1';
    for (let k = 1; k < [2, 3, 3][kind]; k++) g.fillRect(a + w * k / [2, 3, 3][kind] - 2, b, 4, ht);
    if (kind !== 2) { g.fillStyle = 'rgba(60,50,40,.28)'; g.fillRect(a - 8, b + ht + 7, w + 16, 4); }
    if (kind === 0 && R() < .35) { g.fillStyle = '#e4e6e6'; g.fillRect(x + 100, y + 78, 24, 18); g.strokeStyle = '#8b9092'; g.strokeRect(x + 104, y + 80, 14, 14); }
    if (R() < .42) { h.fillStyle = ['#ffcf82', '#ffe0a8', '#ffb95e', '#dfe9ff'][Math.floor(R() * 4)]; h.fillRect(a, b, w, ht); h.fillStyle = 'rgba(0,0,0,.35)'; h.fillRect(a, b, w, ht * .3); }
  }
  return { map: tex(c), glow: tex(e) };
}

// Zemin kat: 0 dükkân, 1 apartman girişi
export function ground(kind) {
  const [c, g] = cv(1024, 256), [e, h] = cv(1024, 256), R = rng(70 + kind);
  g.fillStyle = '#fff'; g.fillRect(0, 0, 1024, 256); h.fillStyle = '#000'; h.fillRect(0, 0, 1024, 256);
  const pal = ['#b3261e', '#1f4e8c', '#2c6e49', '#d98a1f', '#4a4a4a', '#7a2e5c', '#176b7a', '#a8432b'];
  for (let i = 0; i < 4; i++) {
    const x = i * 256;
    if (kind === 0) {
      g.fillStyle = '#d5d2cb'; g.fillRect(x, 0, 256, 256);
      g.fillStyle = '#2b363d'; g.fillRect(x + 10, 84, 236, 160);
      const q = g.createLinearGradient(x, 90, x + 220, 240); q.addColorStop(0, '#7590a0'); q.addColorStop(.5, '#4a5d69'); q.addColorStop(1, '#31414b');
      g.fillStyle = q; g.fillRect(x + 16, 90, 150, 140); g.fillRect(x + 176, 90, 62, 154);
      for (let k = 0; k < 9; k++) { g.fillStyle = pal[Math.floor(R() * 8)]; g.globalAlpha = .75; g.fillRect(x + 22 + k * 15, 190 - R() * 26, 12, 40); g.globalAlpha = 1; }
      g.fillStyle = pal[(i * 3 + 1) % 8]; g.fillRect(x + 4, 18, 248, 40);
      g.fillStyle = pal[(i * 5 + 2) % 8];
      for (let k = 0; k < 8; k++) { g.fillStyle = k % 2 ? '#f3efe6' : pal[(i * 5 + 2) % 8]; g.fillRect(x + 8 + k * 30, 62, 30, 22); }
      h.fillStyle = '#ffe2ad'; h.fillRect(x + 16, 90, 150, 140); h.fillRect(x + 176, 90, 62, 154);
    } else {
      speckle(g, 1024, 256, 500, R, 'rgba(80,70,60,.08)', 'rgba(255,255,255,.3)');
      g.fillStyle = 'rgba(70,64,58,.35)'; g.fillRect(x, 222, 256, 34);
      g.fillStyle = '#f7f6f1'; g.fillRect(x + 34, 62, 92, 112); g.fillStyle = '#43545f'; g.fillRect(x + 40, 68, 80, 100);
      g.fillStyle = '#f7f6f1'; g.fillRect(x + 78, 68, 4, 100);
      g.strokeStyle = '#2b2b2b'; g.lineWidth = 3; for (let k = 0; k < 8; k++) { g.beginPath(); g.moveTo(x + 42 + k * 11, 66); g.lineTo(x + 42 + k * 11, 170); g.stroke(); }
      if (i % 2) { g.fillStyle = '#5a3b28'; g.fillRect(x + 160, 60, 66, 184); g.fillStyle = '#8fa3af'; g.fillRect(x + 172, 74, 42, 90); h.fillStyle = '#ffd798'; h.fillRect(x + 172, 74, 42, 90); }
      else { g.fillStyle = '#f7f6f1'; g.fillRect(x + 156, 62, 72, 112); g.fillStyle = '#43545f'; g.fillRect(x + 162, 68, 60, 100); }
    }
  }
  return { map: tex(c), glow: tex(e) };
}

export function asphalt() {
  const [c, g] = cv(256, 256), R = rng(5);
  g.fillStyle = '#e9e9e9'; g.fillRect(0, 0, 256, 256); for (let i = 0; i < 26000; i++) { g.fillStyle = R() < .5 ? 'rgba(0,0,0,.09)' : 'rgba(255,255,255,.22)'; g.fillRect(R() * 256, R() * 256, 1, 1); }
  g.strokeStyle = 'rgba(0,0,0,.13)';
  for (let k = 0; k < 4; k++) { g.beginPath(); let x = R() * 256, y = R() * 256; g.moveTo(x, y); for (let i = 0; i < 7; i++) g.lineTo(x += R() * 34 - 17, y += R() * 30 - 8); g.stroke(); }
  return tex(c);
}
export function paving() {
  const [c, g] = cv(256, 256), R = rng(6);
  for (let i = 0; i < 8; i++) for (let j = 0; j < 16; j++) {
    const v = 222 + Math.floor(R() * 32); g.fillStyle = `rgb(${v},${v - 2},${v - 5})`; g.fillRect(i * 32 + (j % 2) * 16, j * 16, 31, 15); if (i === 7 && j % 2) g.fillRect(-16, j * 16, 31, 15);
  }
  return tex(c);
}

export function sky(night) {
  const [c, g] = cv(1024, 512), R = rng(9);
  const q = g.createLinearGradient(0, 0, 0, 262);
  (night ? [[0, '#070c1c'], [.6, '#101a36'], [1, '#2b3350']] : [[0, '#2f78c4'], [.55, '#6fabdf'], [1, '#cfe2ec']]).forEach(s => q.addColorStop(...s));
  g.fillStyle = q; g.fillRect(0, 0, 1024, 512);
  if (night) for (let i = 0; i < 420; i++) { g.fillStyle = `rgba(255,255,255,${R() * .8})`; g.fillRect(R() * 1024, R() * 200, 1, 1); }
  else for (let i = 0; i < 17; i++) {
    const x = 70 + R() * 880, y = 150 + R() * 75, s = .5 + R() * .9;
    for (const [ox, col] of [[5, 'rgba(150,178,204,.2)'], [0, 'rgba(255,255,255,.62)']]) for (let k = 0; k < 24; k++) {
      const u = R() * 2 - 1, r = (7 + R() * 13) * s * (1.15 - Math.abs(u)), px = x + u * 50 * s, py = y + ox - R() * 13 * s * (1 - u * u);
      const z = g.createRadialGradient(px, py, 0, px, py, r); z.addColorStop(0, col); z.addColorStop(1, 'rgba(255,255,255,0)');
      g.fillStyle = z; g.fillRect(px - r, py - r, 2 * r, 2 * r);
    }
  }
  const t = tex(c); t.mapping = THREE.EquirectangularReflectionMapping;
  return t;
}

// Bir karonun dükkân tabelaları tek dokuda: 4 x 24 göz.
export const SIGNS = 96;
export function signAtlas(names) {
  const [c, g] = cv(2048, 1536), pal = ['#b3261e', '#17407f', '#1f5c3d', '#1d1d1f', '#e8a317', '#f3efe6', '#7a2e5c', '#0f6674'];
  names.slice(0, SIGNS).forEach(({ name: n, color }, i) => {
    const x = (i % 4) * 512, y = Math.floor(i / 4) * 64, k = [...n].reduce((a, ch) => a + ch.charCodeAt(0), 0) % 8;
    g.fillStyle = color || pal[k]; g.fillRect(x, y, 512, 64);
    g.fillStyle = !color && (k === 4 || k === 5) ? '#1d1d1f' : '#fff';
    g.font = '700 42px Overpass, Arial, sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle';
    g.fillText(n, x + 256, y + 34, 484);
  });
  return tex(c);
}
