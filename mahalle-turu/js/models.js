// Araba, ağaç, lamba, minare: hepsi kodla çizilir, dışarıdan model yok.
import * as THREE from 'three';
import { Geo } from './mesh.js';

const box = (x, y, z) => new THREE.BoxGeometry(x, y, z);
const cyl = (a, b, h, n = 8) => new THREE.CylinderGeometry(a, b, h, n);

// Yandan profil (z, y) noktalarını x ekseninde genişletir; üst kenarı daraltabilir.
function loft(g, prof, w, col, narrow = () => 0) {
  const n = prof.length;
  const V = (p, s) => [s * (w / 2 - narrow(p[1])), p[1], p[0]];
  for (let i = 0; i < n; i++) {
    const a = prof[i], b = prof[(i + 1) % n];
    g.quad(V(a, -1), V(a, 1), V(b, 1), V(b, -1), col);
  }
  const tri = THREE.ShapeUtils.triangulateShape(prof.map(p => new THREE.Vector2(p[0], p[1])), []);
  for (const [i, j, k] of tri) {
    g.tri(V(prof[i], 1), V(prof[k], 1), V(prof[j], 1), col);
    g.tri(V(prof[i], -1), V(prof[j], -1), V(prof[k], -1), col);
  }
}

// Boyanan parçalar beyazdır; renk örnek/malzeme renginden gelir.
export function carBody() {
  const paint = new Geo(), trim = new Geo();
  const W = [1, 1, 1];
  // Gövde: köşeli, üç hacimli sedan. Saat yönü tersine (z, y).
  loft(paint, [[-2.08, .42], [2.02, .42], [2.08, .62], [2.04, .84], [.92, .93], [-1.22, .95], [-2.1, .92], [-2.12, .6]], 1.66, W, y => y > .8 ? .05 : y < .5 ? .06 : 0);
  // Tavan ve direkler
  loft(paint, [[.28, 1.36], [.2, 1.41], [-.92, 1.41], [-1.02, 1.36]], 1.3, W, y => y > 1.38 ? .06 : 0);
  for (const s of [-1, 1]) for (const [z0, z1, t] of [[.9, .27, .035], [-.36, -.36, .045], [-1.36, -1.0, .06]]) {
    const a = [s * .775, .92, z0], b = [s * .635, 1.38, z1];
    for (const o of [[0, 1], [1, 0]]) {
      const dx = o[0] * t, dz = o[1] * t;
      const q = [[a[0] - dx, a[1], a[2] - dz], [a[0] + dx, a[1], a[2] + dz], [b[0] + dx, b[1], b[2] + dz], [b[0] - dx, b[1], b[2] - dz]];
      paint.quad(q[0], q[1], q[2], q[3], W); paint.quad(q[1], q[0], q[3], q[2], W);
    }
  }
  // Camlar
  loft(trim, [[-1.34, .92], [.88, .92], [.26, 1.37], [-1.0, 1.37]], 1.54, trim.color('#1d2a33'), y => y > 1 ? .13 : 0);
  // Tamponlar, ızgara, çıta, plaka
  trim.add(box(1.7, .16, .16), '#2b2e31', 0, .5, 2.08).add(box(1.7, .16, .16), '#2b2e31', 0, .5, -2.12);
  trim.add(box(1.62, .03, .03), '#c9cdd0', 0, .6, 2.12).add(box(1.62, .03, .03), '#c9cdd0', 0, .6, -2.16);
  trim.add(box(.78, .17, .03), '#17191b', 0, .72, 2.07);
  for (const y of [.68, .72, .76]) trim.add(box(.76, .012, .03), '#a9aeb2', 0, y, 2.08);
  trim.add(box(.5, .11, .02), '#f4f4f0', 0, .73, -2.13).add(box(.05, .11, .022), '#1c4fb8', -.0 + .225, .73, -2.131);
  trim.add(box(.5, .11, .02), '#f4f4f0', 0, .5, 2.17);
  for (const s of [-1, 1]) {
    trim.add(box(.035, .05, 3.6), '#33373a', s * .83, .66, 0);
    trim.add(box(.34, .17, .04), '#fdf6dc', s * .58, .72, 2.06).add(box(.07, .17, .05), '#ff9a2b', s * .785, .72, 2.045);
    trim.add(box(.24, .19, .04), '#c4161c', s * .5, .75, -2.115).add(box(.15, .19, .045), '#ff8a1f', s * .7, .75, -2.115);
    trim.add(box(.16, .11, .1), '#202325', s * .86, .99, .66);
    trim.add(box(.02, .03, .14), '#17191b', s * .82, .86, -.25);
    for (const z of [1.3, -1.28]) trim.add(cyl(.36, .36, .06, 16), '#131416', s * .81, .4, z, 0, 0, Math.PI / 2);
  }
  trim.add(cyl(.03, .03, .16, 6), '#777777', -.5, .36, -2.15, Math.PI / 2);
  return { paint, trim };
}

export function wheel() {
  const g = new Geo();
  g.add(cyl(.31, .31, .2, 18), '#18191b', 0, 0, 0, 0, 0, Math.PI / 2);
  g.add(cyl(.19, .19, .215, 12), '#b9bec2', 0, 0, 0, 0, 0, Math.PI / 2);
  g.add(cyl(.06, .06, .23, 6), '#3a3d40', 0, 0, 0, 0, 0, Math.PI / 2);
  for (let k = 0; k < 4; k++) g.add(box(.22, .05, .3), '#7d8286', 0, 0, 0, k * Math.PI / 4);
  return g.build();
}

export function parkedCar() {
  const { paint, trim } = carBody();
  for (const s of [-1, 1]) for (const z of [1.3, -1.28]) trim.add(cyl(.31, .31, .2, 10), '#18191b', s * .75, .31, z, 0, 0, Math.PI / 2).add(cyl(.18, .18, .215, 8), '#b9bec2', s * .75, .31, z, 0, 0, Math.PI / 2);
  return { paint: paint.build(), trim: trim.build() };
}

export function tree(detail = 1) { // 0: uzaktan görünen sade ağaç
  const g = new Geo();
  g.add(cyl(.11, .19, 2.6, 7), '#6d5744', 0, 1.3, 0);
  for (const [r, x, y, z, c] of [[1.5, 0, 3.9, 0, '#5c8a3a'], [1.15, .95, 3.4, .35, '#4f7d33'], [1.1, -.85, 3.5, -.5, '#6a9a42'], [.95, .1, 4.9, .3, '#76a84b'], [.9, -.4, 3.3, .9, '#527f35']]) {
    const s = new THREE.IcosahedronGeometry(r, detail), p = s.attributes.position;
    for (let i = 0; i < p.count; i++) {
      const k = 1 + .13 * Math.sin(p.getX(i) * 9 + p.getY(i) * 7 + p.getZ(i) * 11);
      p.setXYZ(i, p.getX(i) * k, p.getY(i) * k * .88, p.getZ(i) * k);
    }
    s.computeVertexNormals();
    g.add(s, c, x, y, z);
  }
  return g.build();
}

export function lamp() {
  const g = new Geo();
  g.add(cyl(.06, .1, 6.6, 7), '#5b6165', 0, 3.3, 0).add(box(.07, .07, 1.7), '#5b6165', 0, 6.55, .8).add(box(.26, .1, .6), '#6c7378', 0, 6.54, 1.75);
  return g.build();
}

export function heater() { // çatı üstü güneş enerjisi
  const g = new Geo();
  g.add(box(1.8, .05, 1.5), '#26384f', 0, .55, .3, .62).add(cyl(.28, .28, 1.9, 10), '#d9dcdd', 0, 1.15, -.42, 0, 0, Math.PI / 2);
  for (const s of [-1, 1]) g.add(box(.06, 1, .06), '#8a8f92', s * .7, .5, -.42);
  return g.build();
}

export function minaret(g, x, y, z, h) {
  const st = '#d8d1c0', lead = '#6f7f88';
  g.add(cyl(1.35, 1.6, 6, 10), st, x, y + 3, z).add(cyl(.95, 1.1, h - 6, 10), st, x, y + 6 + (h - 6) / 2, z);
  g.add(cyl(1.75, 1.05, .9, 12), st, x, y + h * .72, z).add(cyl(1.75, 1.75, .8, 12), '#c8c0ad', x, y + h * .72 + .8, z);
  g.add(new THREE.ConeGeometry(1.15, 5.5, 10), lead, x, y + h + 2.7, z).add(cyl(.05, .05, 1.4, 5), '#d8b24a', x, y + h + 6, z);
}
export function dome(g, x, y, z, r) {
  g.add(cyl(r * 1.03, r * 1.03, r * .3, 20), '#d8d1c0', x, y + r * .15, z);
  g.add(new THREE.SphereGeometry(r, 24, 10, 0, Math.PI * 2, 0, Math.PI / 2), '#6f7f88', x, y + r * .3, z);
  g.add(cyl(.06, .06, 1.6, 5), '#d8b24a', x, y + r * 1.3 + .7, z);
}

// Anıt çınar: kalın gövde, yere yakın dallar, geniş taç.
export function plane() {
  const g = new Geo();
  g.add(cyl(.55, .95, 4.2, 10), '#a3937c', 0, 2.1, 0);
  for (let k = 0; k < 6; k++) { const a = k * 1.05; g.add(cyl(.16, .34, 4.6, 6), '#95856e', Math.cos(a) * 1.5, 5.4, Math.sin(a) * 1.5, Math.sin(a) * .75, 0, -Math.cos(a) * .75); }
  const blob = (r, x, y, z, c) => { const s = new THREE.IcosahedronGeometry(r, 1), p = s.attributes.position; for (let i = 0; i < p.count; i++) { const k = 1 + .12 * Math.sin(p.getX(i) * 4 + p.getY(i) * 5 + p.getZ(i) * 6); p.setXYZ(i, p.getX(i) * k, p.getY(i) * k * .78, p.getZ(i) * k); } s.computeVertexNormals(); g.add(s, c, x, y, z); };
  for (let k = 0; k < 7; k++) { const a = k * .9; blob(2.7, Math.cos(a) * 3.9, 7.6 + (k % 3) * .7, Math.sin(a) * 3.9, ['#5f8f3c', '#6f9f45', '#547f35'][k % 3]); }
  blob(3.6, 0, 10.2, 0, '#78a94d'); blob(2.6, 1.5, 12.2, -.8, '#82b155');
  return g.build();
}
export function bench() { const g = new Geo(); g.add(box(1.7, .07, .45), '#8a5c34', 0, .45, 0).add(box(1.7, .4, .06), '#8a5c34', 0, .78, -.22); for (const s of [-.7, .7]) g.add(box(.07, .45, .42), '#3a3d40', s, .22, 0); return g.build(); }
export function fountain() {
  const g = new Geo(), st = '#cfc8b8'; g.add(cyl(2.6, 2.8, .6, 16), st, 0, .3, 0).add(cyl(2.3, 2.3, .06, 16), '#6fb0cc', 0, .62, 0).add(cyl(.28, .4, 1.5, 10), st, 0, 1.1, 0).add(cyl(1.05, .45, .3, 14), st, 0, 1.9, 0).add(cyl(.92, .92, .05, 14), '#8cc6de', 0, 2.06, 0).add(cyl(.05, .09, .7, 6), '#d9f0f8', 0, 2.35, 0); return g.build();
}
export function statue() { // belirli bir heykeli taklit etmeyen soyut anıt
  const g = new Geo(); g.add(box(3.2, .3, 3.2), '#bdb6a8', 0, .15, 0).add(box(2.4, .3, 2.4), '#c9c2b4', 0, .45, 0).add(box(1.3, 2, 1.3), '#d6d0c3', 0, 1.6, 0).add(new THREE.ConeGeometry(.5, 3, 4), '#6d5a3c', 0, 4.1, 0, 0, .78); return g.build();
}
export function signalPole() { const g = new Geo(); g.add(cyl(.06, .08, 3.4, 7), '#3b4043', 0, 1.7, 0).add(box(.3, .85, .24), '#1d2022', 0, 3.1, .05); [['#d4261f', 3.37], ['#e0a417', 3.1], ['#2b9b4a', 2.83]].forEach(([c, y]) => g.add(cyl(.09, .09, .04, 10), c, 0, y, .18, Math.PI / 2)); return g.build(); }
export function station() { // yola bakan yüz +z
  const g = new Geo(); g.add(box(11, .5, 7), '#f2f2ee', 0, 4.9, 0).add(box(11.1, .22, 7.1), '#0b6b4f', 0, 4.75, 0);
  for (const s of [-4, 4]) g.add(box(.35, 4.6, .35), '#d9dcdc', s, 2.3, 0);
  for (const s of [-2, 2]) g.add(box(2.4, .18, 1), '#c9c6bf', s, .09, 0).add(box(.8, 1.6, .5), '#f4f4f1', s, .95, 0).add(box(.82, .4, .52), '#0b6b4f', s, 1.55, 0).add(box(.4, .25, .54), '#23303a', s, 1.1, 0);
  return g.build();
}
