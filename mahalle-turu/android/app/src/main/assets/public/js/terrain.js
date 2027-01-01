// Arazi yüksekliği: açık "terrarium" karoları (AWS Terrain Tiles; SRTM, Copernicus/EU-DEM vb. kaynaklı).
// Her şey 15 m'lik üçgen ızgaraya oturur; yollar da aynı üçgenlere kesildiği için zemine tam yapışır.
import * as THREE from 'three';

export const G = 15;
const Z = 13, N = 2 ** Z, S = 256;

export class Terrain {
  constructor(scene, material) {
    this.mat = material; this.scene = scene; this.reset(null);
  }
  reset(proj) {
    this.proj = proj; this.px = new Map(); this.h = new Map(); this.flat = !proj; this.at = null;
    if (this.mesh) { this.scene.remove(this.mesh); this.mesh.geometry.dispose(); this.mesh = null; }
  }

  pixel(x, z) {
    const [lat, lon] = this.proj.latlon(x, z), r = lat * Math.PI / 180;
    return [(lon + 180) / 360 * N * S - .5, (1 - Math.asinh(Math.tan(r)) / Math.PI) / 2 * N * S - .5];
  }

  // Merkezin çevresindeki karoları indirir. İnmezse o gezi düz zeminde sürer.
  async ensure(x, z, r) {
    if (this.flat) return;
    const proj = this.proj, [u0, v0] = this.pixel(x - r, z - r), [u1, v1] = this.pixel(x + r, z + r), jobs = [];
    for (let i = Math.floor((u0 - 6) / S); i <= Math.floor((u1 + 6) / S); i++) for (let j = Math.floor((v0 - 6) / S); j <= Math.floor((v1 + 6) / S); j++) {
      const k = i + ',' + j; if (!this.px.has(k)) this.px.set(k, load(i, j)); jobs.push(this.px.get(k).then ? this.px.get(k).then(d => { if (this.proj === proj) this.px.set(k, d); }) : null);
    }
    try { await Promise.all(jobs); } catch (e) { if (this.proj === proj && !this.h.size) { this.flat = true; console.warn('yükseklik yok', e.message); } else if (this.proj === proj) { for (const [k, v] of this.px) if (v.then) this.px.delete(k); throw e; } }
  }

  raw(u, v) {
    const d = this.px.get(Math.floor(u / S) + ',' + Math.floor(v / S)); if (!d || d.then) return null;
    return d[((v % S) + S) % S * S + ((u % S) + S) % S];
  }

  // Izgara düğümü: çatı gürültüsü yola yansımasın diye ~45 m yarıçapla yumuşatılır.
  node(i, j) {
    if (this.flat) return 0;
    const k = i * 1e6 + j; let h = this.h.get(k); if (h !== undefined) return h;
    const [u, v] = this.pixel(i * G, j * G), iu = Math.floor(u), iv = Math.floor(v); let s = 0, w = 0;
    for (let a = -4; a <= 5; a++) for (let b = -4; b <= 5; b++) {
      const q = this.raw(iu + a, iv + b); if (q === null) continue;
      const g = Math.exp(-((iu + a - u) ** 2 + (iv + b - v) ** 2) / 5); s += Math.max(q, -3) * g; w += g;
    }
    if (!w) return 0;
    h = s / w; this.h.set(k, h); return h;
  }

  y(x, z) {
    if (this.flat) return 0;
    const i = Math.floor(x / G), j = Math.floor(z / G), a = x / G - i, b = z / G - j, h00 = this.node(i, j), h11 = this.node(i + 1, j + 1);
    return a > b ? (() => { const h10 = this.node(i + 1, j); return h00 + (h10 - h00) * a + (h11 - h10) * b; })() : (() => { const h01 = this.node(i, j + 1); return h00 + (h11 - h01) * a + (h01 - h00) * b; })();
  }
  slope(x, z) { const e = 4; return [(this.y(x + e, z) - this.y(x - e, z)) / (2 * e), (this.y(x, z + e) - this.y(x, z - e)) / (2 * e)]; }
  normal(x, z) { const e = G * .6, a = (this.y(x - e, z) - this.y(x + e, z)) / (2 * e), b = (this.y(x, z - e) - this.y(x, z + e)) / (2 * e), l = Math.hypot(a, 1, b); return [a / l, 1 / l, b / l]; }

  // Yatay üçgeni ızgara üçgenlerine böler, her parça için emit([x,z]...) çağırır.
  cut(a, b, c, emit) {
    if (this.flat) return emit(a, b, c);
    const i0 = Math.floor(Math.min(a[0], b[0], c[0]) / G), i1 = Math.floor(Math.max(a[0], b[0], c[0]) / G), j0 = Math.floor(Math.min(a[1], b[1], c[1]) / G), j1 = Math.floor(Math.max(a[1], b[1], c[1]) / G);
    for (let i = i0; i <= i1; i++) {
      let col = clip(clip([a, b, c], 1, 0, -i * G), -1, 0, (i + 1) * G); if (col.length < 3) continue;
      for (let j = j0; j <= j1; j++) {
        const cell = clip(clip(col, 0, 1, -j * G), 0, -1, (j + 1) * G); if (cell.length < 3) continue;
        const d = (j - i) * G;
        for (const p of [clip(cell, 1, -1, d), clip(cell, -1, 1, -d)]) for (let k = 1; k + 1 < p.length; k++) emit(p[0], p[k], p[k + 1]);
      }
    }
  }

  // Arabayla birlikte ilerleyen zemin.
  follow(x, z) {
    const ci = Math.round(x / G / 12) * 12, cj = Math.round(z / G / 12) * 12; if (this.at === ci + ',' + cj) return; this.at = ci + ',' + cj;
    const H = 54, n = 2 * H + 1, P = new Float32Array(n * n * 3), Nn = new Float32Array(n * n * 3), C = new Float32Array(n * n * 3), I = [];
    for (let a = 0; a < n; a++) for (let b = 0; b < n; b++) {
      const i = ci + a - H, j = cj + b - H, q = (a * n + b) * 3, h = this.node(i, j), sea = h < -1;
      P.set([i * G, h, j * G], q);
      const dx = this.node(i - 1, j) - this.node(i + 1, j), dz = this.node(i, j - 1) - this.node(i, j + 1), l = Math.hypot(dx, 2 * G, dz); Nn.set([dx / l, 2 * G / l, dz / l], q);
      C.set(sea ? SEA : LAND, q);
      if (a < n - 1 && b < n - 1) { const v = a * n + b; I.push(v, v + n + 1, v + n, v, v + 1, v + n + 1); }
    }
    const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(P, 3)); g.setAttribute('normal', new THREE.BufferAttribute(Nn, 3)); g.setAttribute('color', new THREE.BufferAttribute(C, 3)); g.setIndex(I);
    if (this.mesh) { this.mesh.geometry.dispose(); this.mesh.geometry = g; } else { this.mesh = new THREE.Mesh(g, this.mat); this.mesh.renderOrder = 0; this.mesh.receiveShadow = true; this.scene.add(this.mesh); }
  }
}
const rgb = h => new THREE.Color(h).toArray(), LAND = rgb('#b5aa98'), SEA = rgb('#4f8fae');

function clip(p, nx, nz, d) { // nx*x + nz*z + d >= 0 tarafını tutar
  const out = [];
  for (let i = 0; i < p.length; i++) {
    const a = p[i], b = p[(i + 1) % p.length], da = nx * a[0] + nz * a[1] + d, db = nx * b[0] + nz * b[1] + d;
    if (da >= 0) out.push(a);
    if ((da > 0 && db < 0) || (da < 0 && db > 0)) { const t = da / (da - db); out.push([a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]); }
  }
  return out;
}

async function load(i, j) {
  const r = await fetch(`https://elevation-tiles-prod.s3.amazonaws.com/terrarium/${Z}/${((i % N) + N) % N}/${j}.png`, { signal: AbortSignal.timeout(15000) });
  if (!r.ok) throw new Error('yükseklik ' + r.status);
  const b = await createImageBitmap(await r.blob(), { premultiplyAlpha: 'none', colorSpaceConversion: 'none' });
  const c = document.createElement('canvas'); c.width = c.height = S; const g = c.getContext('2d', { willReadFrequently: true }); g.drawImage(b, 0, 0);
  const d = g.getImageData(0, 0, S, S).data, o = new Float32Array(S * S);
  for (let k = 0; k < o.length; k++) o[k] = d[k * 4] * 256 + d[k * 4 + 1] + d[k * 4 + 2] / 256 - 32768;
  return o;
}

// Nesneyi eğime yatırır (0 açısı +z yönüne bakar).
export function lay(o, T, x, z, a, lift = 0) {
  const [sx, sz] = T.slope(x, z), f = sx * Math.sin(a) + sz * Math.cos(a), l = sx * Math.cos(a) - sz * Math.sin(a);
  o.rotation.order = 'YXZ'; o.position.set(x, T.y(x, z) + lift, z); o.rotation.set(-Math.atan(f), a, Math.atan(l));
  return f;
}
