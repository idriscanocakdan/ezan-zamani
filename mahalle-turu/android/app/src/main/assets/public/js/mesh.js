// Köşe köşe geometri biriktirici.
import * as THREE from 'three';

const c = new THREE.Color();
export class Geo {
  constructor(terrain = null, lift = 0) { this.T = terrain; this.lift = lift; this.p = []; this.n = []; this.c = []; this.u = []; }
  color(hex) { c.set(hex); return [c.r, c.g, c.b]; }
  tri(a, b, d, col, ua = [0, 0], ub = [0, 0], ud = [0, 0], n) {
    if (!n) {
      const x1 = b[0] - a[0], y1 = b[1] - a[1], z1 = b[2] - a[2], x2 = d[0] - a[0], y2 = d[1] - a[1], z2 = d[2] - a[2];
      const nx = y1 * z2 - z1 * y2, ny = z1 * x2 - x1 * z2, nz = x1 * y2 - y1 * x2, l = Math.hypot(nx, ny, nz) || 1;
      n = [nx / l, ny / l, nz / l];
    }
    this.p.push(...a, ...b, ...d);
    this.n.push(...n, ...n, ...n);
    this.c.push(...col, ...col, ...col);
    this.u.push(...ua, ...ub, ...ud);
  }
  quad(a, b, d, e, col, u0 = 0, v0 = 0, u1 = 0, v1 = 0) {
    this.tri(a, b, d, col, [u0, v0], [u1, v0], [u1, v1]);
    this.tri(a, d, e, col, [u0, v0], [u1, v1], [u0, v1]);
  }
  // Yatay üçgen: yönü ne olursa olsun yukarı bakar.
  flat(a, b, d, y, col, s = 8) {
    if ((b[1] - a[1]) * (d[0] - a[0]) - (b[0] - a[0]) * (d[1] - a[1]) < 0) [b, d] = [d, b];
    if (!this.T) return this.tri([a[0], y, a[1]], [b[0], y, b[1]], [d[0], y, d[1]], col, [a[0] / s, a[1] / s], [b[0] / s, b[1] / s], [d[0] / s, d[1] / s], [0, 1, 0]);
    this.T.cut(a, b, d, (...v) => { for (const q of v) { // araziye giydir
      this.p.push(q[0], this.T.y(q[0], q[1]) + this.lift, q[1]); this.n.push(...this.T.normal(q[0], q[1])); this.c.push(...col); this.u.push(q[0] / s, q[1] / s);
    } });
  }
  polygon(ring, holes, y, col, s) {
    const v = r => r.map(p => new THREE.Vector2(p[0], p[1]));
    const all = [ring, ...holes].flat();
    for (const [i, j, k] of THREE.ShapeUtils.triangulateShape(v(ring), holes.map(v))) this.flat(all[i], all[j], all[k], y, col, s);
  }
  // Yol şeridi; uçları yuvarlak, köşeleri gönyeli.
  ribbon(pts, w, col, caps = true, y = 0, s = 8) {
    const h = w / 2, L = [], R = [];
    for (let i = 0; i < pts.length; i++) {
      const a = pts[Math.max(0, i - 1)], b = pts[i], d = pts[Math.min(pts.length - 1, i + 1)];
      let ux = b[0] - a[0], uz = b[1] - a[1], vx = d[0] - b[0], vz = d[1] - b[1];
      const ul = Math.hypot(ux, uz) || 1, vl = Math.hypot(vx, vz) || 1;
      ux /= ul; uz /= ul; vx /= vl; vz /= vl;
      if (i === 0) { ux = vx; uz = vz; } if (i === pts.length - 1) { vx = ux; vz = uz; }
      let nx = -(uz + vz), nz = ux + vx; const nl = Math.hypot(nx, nz) || 1; nx /= nl; nz /= nl;
      const m = h / Math.max(0.5, nx * -uz + nz * ux);
      L.push([b[0] + nx * m, b[1] + nz * m]); R.push([b[0] - nx * m, b[1] - nz * m]);
    }
    for (let i = 0; i + 1 < pts.length; i++) { this.flat(L[i], R[i], R[i + 1], y, col, s); this.flat(L[i], R[i + 1], L[i + 1], y, col, s); }
    if (caps) for (const e of [pts[0], pts[pts.length - 1]]) this.disc(e, h, col, y, s);
  }
  disc(e, r, col, y = 0, s = 8) {
    for (let k = 0; k < 12; k++) {
      const a = k * Math.PI / 6, b = a + Math.PI / 6;
      this.flat(e, [e[0] + Math.cos(a) * r, e[1] + Math.sin(a) * r], [e[0] + Math.cos(b) * r, e[1] + Math.sin(b) * r], y, col, s);
    }
  }
  // Üç.js hazır geometrisini renklendirip ekler.
  add(g, hex, x = 0, y = 0, z = 0, rx = 0, ry = 0, rz = 0) {
    const col = this.color(hex);
    g = g.index ? g.toNonIndexed() : g;
    g.applyMatrix4(new THREE.Matrix4().compose(new THREE.Vector3(x, y, z), new THREE.Quaternion().setFromEuler(new THREE.Euler(rx, ry, rz)), new THREE.Vector3(1, 1, 1)));
    const P = g.attributes.position.array, N = g.attributes.normal.array;
    for (let i = 0; i < P.length; i += 3) {
      this.p.push(P[i], P[i + 1], P[i + 2]); this.n.push(N[i], N[i + 1], N[i + 2]); this.c.push(...col); this.u.push(0, 0);
    }
    g.dispose();
    return this;
  }
  get empty() { return !this.p.length; }
  build() {
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.Float32BufferAttribute(this.p, 3));
    g.setAttribute('normal', new THREE.Float32BufferAttribute(this.n, 3));
    g.setAttribute('color', new THREE.Float32BufferAttribute(this.c, 3));
    g.setAttribute('uv', new THREE.Float32BufferAttribute(this.u, 2));
    return g;
  }
}
