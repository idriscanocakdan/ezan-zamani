// Yol ağında kendi kendine gezen arabalar.
import * as THREE from 'three';
import { lay } from './terrain.js';
import { PAINTS } from './world.js';

const N = 16;
export class Traffic {
  constructor(scene, world) {
    this.world = world; this.cars = [];
    this.meshes = ['carPaint', 'carTrim'].map(k => { const m = new THREE.InstancedMesh(world.geos[k], world.mats.solid, N); m.castShadow = true; m.receiveShadow = true; m.frustumCulled = false; m.renderOrder = 10; m.count = 0; scene.add(m); return m; });
    const c = new THREE.Color(); for (let i = 0; i < N; i++) this.meshes[0].setColorAt(i, c.set(PAINTS[(i * 3 + 1) % PAINTS.length]));
    this.o = new THREE.Object3D(); this.timer = 0;
  }
  clear() { this.cars = []; this.meshes.forEach(m => { m.count = 0; }); }

  spawn(px, pz) {
    const a = Math.random() * 6.283, d = 70 + Math.random() * 130, x = px + Math.sin(a) * d, z = pz + Math.cos(a) * d;
    const n = this.world.nearestRoad(x, z, 40, r => !r.walk && r.kind !== 'service');
    if (!n || Math.hypot(n.px - px, n.pz - pz) < 55 || this.cars.some(c => Math.hypot(c.x - n.px, c.z - n.pz) < 14)) return;
    const dir = n.road.oneway || Math.random() < .5 ? 1 : -1;
    const c = { road: n.road, dir, to: dir > 0 ? n.seg.i + 1 : n.seg.i, cx: n.px, cz: n.pz, v: 6, wait: 0, x: n.px, z: n.pz, a: 0, fresh: true };
    this.cars.push(c); this.move(c, 0);
  }

  next(c) { // hedef düğüme varınca yol seç
    const r = c.road, node = r.nodes[c.to];
    const opts = (this.world.graph.get(node) || []).flatMap(e => {
      const o = [];
      if (e.road.kind === 'service') return o;
      if (e.i < e.road.pts.length - 1) o.push({ road: e.road, dir: 1, to: e.i + 1 });
      if (e.i > 0 && !e.road.oneway) o.push({ road: e.road, dir: -1, to: e.i - 1 });
      return o;
    }).filter(o => !(o.road === r && o.dir === -c.dir));
    const straight = opts.find(o => o.road === r && o.dir === c.dir);
    const pick = straight && Math.random() < .6 ? straight : opts[Math.floor(Math.random() * opts.length)];
    if (pick) Object.assign(c, pick);
    else if (!r.oneway && r.pts[c.to - c.dir]) { c.dir = -c.dir; c.to += c.dir; }
    else c.dead = true;
  }

  move(c, dt) {
    let left = c.v * dt;
    for (let k = 0; k < 6; k++) {
      const p = c.road.pts[c.to]; if (!p) { c.dead = true; return; }
      const dx = p[0] - c.cx, dz = p[1] - c.cz, l = Math.hypot(dx, dz);
      if (l <= left || l < .01) { c.cx = p[0]; c.cz = p[1]; left -= l; this.next(c); if (c.dead) return; continue; }
      c.cx += dx / l * left; c.cz += dz / l * left;
      const lane = c.road.oneway ? 0 : c.road.width * (c.road.width < 7.5 ? .15 : .24), tx = c.cx - dz / l * lane, tz = c.cz + dx / l * lane;
      let da = Math.atan2(dx, dz) - c.a; da = Math.atan2(Math.sin(da), Math.cos(da));
      const s = c.fresh ? 1 : Math.min(1, dt * 4.5); c.fresh = false;
      c.a += da * s; c.x += (tx - c.x) * s; c.z += (tz - c.z) * s; c.turn = Math.abs(da);
      return;
    }
  }

  update(dt, me, horn) {
    this.timer -= dt;
    if (this.timer < 0 && this.cars.length < N) { this.timer = .25; this.spawn(me.x, me.z); }
    for (const c of this.cars) {
      if (c.road.owner.dead || Math.hypot(c.x - me.x, c.z - me.z) > 260) { c.dead = true; continue; }
      let want = c.road.width > 8 ? 11 : 7; if (c.turn > .3) want = 3.5;
      const fx = Math.sin(c.a), fz = Math.cos(c.a);
      for (const o of [me, ...this.cars]) {
        if (o === c) continue;
        const dx = o.x - c.x, dz = o.z - c.z, f = dx * fx + dz * fz, s = Math.abs(dx * -fz + dz * fx);
        if (f > 0 && f < 13 && s < 1.7) want = Math.min(want, Math.max(0, (f - 6) * 1.3));
      }
      // Sıkışan araç oyuncunun önünden çekilmek yerine bir süre bekler, sonra yer değiştirir.
      c.stuck = want < .3 ? (c.stuck || 0) + dt : 0;
      if (c.stuck > 14 && Math.hypot(c.x - me.x, c.z - me.z) > 40) c.dead = true;
      if (c.wait > 0) { c.wait -= dt; want = 0; }
      c.v += Math.max(-9 * dt, Math.min(3 * dt, want - c.v));
      this.move(c, dt);
    }
    this.cars = this.cars.filter(c => !c.dead);
    this.cars.forEach((c, i) => { lay(this.o, this.world.terrain, c.x, c.z, c.a, .05); this.o.updateMatrix(); this.meshes.forEach(m => m.setMatrixAt(i, this.o.matrix)); });
    this.meshes.forEach(m => { m.count = this.cars.length; m.instanceMatrix.needsUpdate = true; });
  }
}
