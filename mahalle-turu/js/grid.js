// Yakındaki yol, duvar ve engelleri hızlı bulmak için ızgara.
export class Grid {
  constructor(size) { this.s = size; this.m = new Map(); }
  add(item, x0, z0, x1, z1) {
    const s = this.s;
    for (let i = Math.floor(Math.min(x0, x1) / s); i <= Math.floor(Math.max(x0, x1) / s); i++)
      for (let j = Math.floor(Math.min(z0, z1) / s); j <= Math.floor(Math.max(z0, z1) / s); j++) {
        const k = i + ',' + j; let c = this.m.get(k);
        if (!c) this.m.set(k, c = []);
        c.push(item);
      }
  }
  near(x, z, r) {
    const s = this.s, out = new Set();
    for (let i = Math.floor((x - r) / s); i <= Math.floor((x + r) / s); i++)
      for (let j = Math.floor((z - r) / s); j <= Math.floor((z + r) / s); j++) {
        const c = this.m.get(i + ',' + j);
        if (c) for (const it of c) out.add(it);
      }
    return out;
  }
  removeOwner(o) {
    for (const [k, c] of this.m) {
      const f = c.filter(i => i.owner !== o);
      if (f.length) this.m.set(k, f); else this.m.delete(k);
    }
  }
}

export function closest(x, z, s) {
  const dx = s.bx - s.ax, dz = s.bz - s.az;
  const t = Math.max(0, Math.min(1, ((x - s.ax) * dx + (z - s.az) * dz) / (dx * dx + dz * dz || 1)));
  const px = s.ax + dx * t, pz = s.az + dz * t;
  return { px, pz, t, d: Math.hypot(x - px, z - pz) };
}

export function rng(seed) {
  let a = seed >>> 0;
  return () => {
    a = a + 0x6D2B79F5 | 0;
    let t = Math.imul(a ^ a >>> 15, 1 | a);
    t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t;
    return ((t ^ t >>> 14) >>> 0) / 4294967296;
  };
}
