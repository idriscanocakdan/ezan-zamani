// Oyuncunun arabası: sürüş, kayma ve çarpışma.
import * as THREE from 'three';
import { carBody, wheel } from './models.js';
import { lay } from './terrain.js';
import { closest } from './grid.js';
import { inside } from './geo.js';

const clamp = (v, a, b) => Math.max(a, Math.min(b, v));

export class Car {
  constructor(scene, terrain) {
    this.T = terrain;
    const { paint, trim } = carBody();
    this.paint = new THREE.MeshStandardMaterial({ vertexColors: true, color: '#f4f4f1', roughness: .38, metalness: .05, envMapIntensity: .5 });
    const tm = new THREE.MeshStandardMaterial({ vertexColors: true, roughness: .3, metalness: .1, envMapIntensity: .8 });
    this.root = new THREE.Group(); this.body = new THREE.Group(); this.root.add(this.body);
    for (const m of [new THREE.Mesh(paint.build(), this.paint), new THREE.Mesh(trim.build(), tm)]) { m.castShadow = true; m.receiveShadow = true; m.renderOrder = 10; this.body.add(m); }
    const wg = wheel(), wm = new THREE.MeshLambertMaterial({ vertexColors: true });
    this.wheels = [[-.75, 1.3], [.75, 1.3], [-.75, -1.28], [.75, -1.28]].map(([x, z]) => {
      const h = new THREE.Group(), m = new THREE.Mesh(wg, wm); m.castShadow = true; m.renderOrder = 10; h.position.set(x, .31, z); h.add(m); this.root.add(h); return { h, m };
    });
    const lamp = (hex, x, y, z, w, h) => { const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ color: hex, side: THREE.DoubleSide })); m.position.set(x, y, z); m.visible = false; m.renderOrder = 11; this.body.add(m); return m; };
    this.stop = [lamp('#ff2a1f', .5, .75, -2.145, .24, .19), lamp('#ff2a1f', -.5, .75, -2.145, .24, .19)];
    this.head = [lamp('#fffbe6', .58, .72, 2.09, .34, .17), lamp('#fffbe6', -.58, .72, 2.09, .34, .17)];
    this.sig = { L: [lamp('#ffa21a', .7, .75, -2.15, .15, .19), lamp('#ffa21a', .785, .72, 2.08, .07, .17)], R: [lamp('#ffa21a', -.7, .75, -2.15, .15, .19), lamp('#ffa21a', -.785, .72, 2.08, .07, .17)] };
    this.beam = new THREE.SpotLight(0xfff1cf, 0, 60, .52, .6, 1.2);
    this.beam.position.set(0, .8, 2); this.beam.target.position.set(0, -.3, 16); this.body.add(this.beam, this.beam.target);
    scene.add(this.root);
    this.place(0, 0, 0);
  }

  place(x, z, a) { Object.assign(this, { x, z, a, vx: 0, vz: 0, steer: 0, yaw: 0, spin: 0, pitch: 0, roll: 0, hit: 0, slip: 0, speed: 0, safe: null }); this.pose(0); }

  // in: {gas, brake, left, right, hand, drift}
  step(dt, inp, world, others) {
    const n = Math.ceil(dt / .009); this.hit = 0;
    for (let i = 0; i < n; i++) this.sub(dt / n, inp, world, others);
    this.pose(dt);
  }

  sub(dt, inp, world, others) {
    const fx = Math.sin(this.a), fz = Math.cos(this.a), rx = -fz, rz = fx;
    let vf = this.vx * fx + this.vz * fz, vr = this.vx * rx + this.vz * rz;
    const v0 = vf;
    if (inp.gas && !this.empty) vf += (vf < -.3 ? 9 : 5.4 * (1 - clamp(vf / 41, 0, 1))) * dt;
    if (inp.brake) vf = vf > .4 ? Math.max(0, vf - 10.5 * dt) : Math.max(-8, vf - 3.6 * dt);
    if (inp.hand) vf -= Math.sign(vf) * Math.min(Math.abs(vf), 7 * dt);
    vf -= vf * (.0009 * Math.abs(vf) + (inp.gas ? .01 : .12)) * dt * 3;
    // Yokuş: el freni, fren ve durağan sürtünme arabayı tutar; dik yokuşta boşta kayar.
    const [gx, gz] = this.T.slope(this.x, this.z), hill = -(gx * fx + gz * fz) * 8;
    if (!inp.hand && !(inp.brake && Math.abs(vf) < .4) && (Math.abs(vf) > .15 || Math.abs(hill) > .6 || inp.gas)) vf += hill * dt;
    else if (!inp.gas && !inp.brake && Math.abs(vf) < .15) vf = 0;
    const want = ((inp.right ? 1 : 0) - (inp.left ? 1 : 0)) * .58 / (1 + Math.abs(vf) / 10);
    this.steer += clamp(want - this.steer, -2.2 * dt, 2.2 * dt);
    const loose = inp.drift && Math.abs(vf) > 4;
    let yaw = -vf * Math.tan(this.steer) / 2.55; // sağa dönüş açıyı azaltır
    const lim = (loose ? 13 : 8.5) / Math.max(1, Math.abs(vf));
    yaw = clamp(yaw * (loose ? 1.7 : 1), -lim, lim);
    this.yaw += (yaw - this.yaw) * Math.min(1, (loose ? 5 : 11) * dt);
    this.a += this.yaw * dt;
    const grip = (loose ? 3.6 : inp.hand ? 5 : 15) * dt;
    vr -= clamp(vr, -grip, grip);
    if (loose && inp.gas && !this.empty) vf += 1.5 * dt;
    this.slip = Math.abs(vr); this.acc = (vf - v0) / dt; this.speed = vf;
    this.vx = fx * vf + rx * vr; this.vz = fz * vf + rz * vr;
    this.x += this.vx * dt; this.z += this.vz * dt;
    this.collide(world, others);
    // Köşe sıkışmasında duvardan geçtiyse son sağlam noktaya döner.
    for (const b of world.shapes.near(this.x, this.z, 1)) if (!b.pass && inside(this.x, this.z, b.outer)) {
      if (this.safe) { [this.x, this.z] = this.safe; this.vx = this.vz = 0; } return;
    }
    this.safe = [this.x, this.z];
  }

  collide(world, others) {
    const fx = Math.sin(this.a), fz = Math.cos(this.a);
    for (const o of [1.32, 0, -1.32]) {
      const r = .84;
      const push = (px, pz, min, ovx = 0, ovz = 0, soft) => {
        const cx = this.x + fx * o, cz = this.z + fz * o;
        let nx = cx - px, nz = cz - pz; const d = Math.hypot(nx, nz);
        if (d >= min || d < 1e-6) return;
        nx /= d; nz /= d;
        this.x += nx * (min - d); this.z += nz * (min - d);
        const vn = (this.vx - ovx) * nx + (this.vz - ovz) * nz;
        if (vn < 0) {
          this.vx -= nx * vn * 1.22; this.vz -= nz * vn * 1.22; this.hit = Math.max(this.hit, -vn);
          this.a += clamp((fz * nx - fx * nz) * o * -vn * .012, -.05, .05);
          if (soft) soft(-vn);
        }
      };
      const cx = this.x + fx * o, cz = this.z + fz * o;
      for (const s of world.walls.near(cx, cz, r)) { const c = closest(this.x + fx * o, this.z + fz * o, s); push(c.px, c.pz, r); }
      for (const p of world.poles.near(cx, cz, 2.6)) push(p.x, p.z, r + p.r);
      for (const k of others) if (Math.abs(k.x - cx) < 6 && Math.abs(k.z - cz) < 6) for (const q of [1.2, -1.2])
        push(k.x + Math.sin(k.a) * q, k.z + Math.cos(k.a) * q, r + .84, Math.sin(k.a) * k.v, Math.cos(k.a) * k.v, () => { k.v = 0; k.wait = 2.5; });
    }
  }

  pose(dt) {
    lay(this.root, this.T, this.x, this.z, this.a, .05);
    this.spin += this.speed * dt / .31;
    const k = Math.min(1, 7 * dt);
    this.pitch += (clamp((this.acc || 0) * -.0055, -.05, .05) - this.pitch) * k;
    this.roll += (clamp(this.yaw * this.speed * -.006, -.06, .06) - this.roll) * k;
    this.body.rotation.set(this.pitch, 0, this.roll);
    this.wheels.forEach((w, i) => { w.h.rotation.y = i < 2 ? -this.steer * 1.1 : 0; w.m.rotation.x = this.spin; });
  }

  lights({ stop, head, left, right, night }) {
    this.stop.forEach(m => { m.visible = stop || head; m.material.color.set(stop ? '#ff3a2c' : '#a3140f'); });
    this.head.forEach(m => { m.visible = head; });
    this.sig.L.forEach(m => { m.visible = left; }); this.sig.R.forEach(m => { m.visible = right; });
    this.beam.intensity = head ? (night ? 160 : 25) : 0;
  }
}
