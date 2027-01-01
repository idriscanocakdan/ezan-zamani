// Canlı sürüş: konum gönderir, çevredeki oyuncuları çizer. Sunucu yoksa oyun tek kişilik sürer.
import * as THREE from 'three';
import { lay } from './terrain.js';
import { BASE } from './config.js';

const MAX = 40;
export class Live {
  constructor(scene, world, onCount) {
    this.scene = scene; this.world = world; this.onCount = onCount; this.players = new Map(); this.wait = 1000;
    this.meshes = ['carPaint', 'carTrim'].map(k => { const m = new THREE.InstancedMesh(world.geos[k], world.mats.solid, MAX); m.castShadow = true; m.frustumCulled = false; m.renderOrder = 10; m.count = 0; scene.add(m); return m; });
    this.o = new THREE.Object3D(); this.c = new THREE.Color(); this.sendT = 0;
    if (BASE) this.connect();
  }
  get on() { return this.ws?.readyState === 1; }

  connect() {
    let ws; try { ws = new WebSocket(BASE.replace(/^http/, 'ws') + '/canli'); } catch { return; }
    this.ws = ws;
    ws.onopen = () => { this.wait = 1000; if (this.me) this.send(this.me); };
    ws.onmessage = e => { try { this.receive(JSON.parse(e.data)); } catch { /* bozuk ileti */ } };
    ws.onclose = () => { this.clear(); this.wait = Math.min(60000, this.wait * 2); setTimeout(() => this.connect(), this.wait); };
  }
  send(m) { if (this.on) this.ws.send(JSON.stringify(m)); }

  // Aday doğma noktalarını yollar; sunucu boş olan ilkini ayırır ve sırasını döner.
  join(proj, color, spots) {
    this.proj = proj; this.clear();
    const ll = spots.map(s => [...proj.latlon(s.x, s.z).map(v => +v.toFixed(7)), +s.a.toFixed(3)]);
    this.me = { t: 'gir', renk: color, yer: ll };
    if (!this.on) return Promise.resolve(0);
    return new Promise(res => { this.seat = res; setTimeout(() => res(0), 1500); this.send(this.me); });
  }
  leave() { this.me = null; this.send({ t: 'cik' }); this.clear(); }

  receive(m) {
    if (m.t === 'yer') { this.seat?.(m.i); this.seat = null; this.name = m.ad; }
    if (m.t === 'kim' && this.me) this.info(m);
    if (m.t !== 'd' || !this.me) return;
    const seen = new Set();
    for (const [id, lat, lon, a, v, f] of m.l) {
      const p = this.players.get(id); if (!p) continue;
      const [x, z] = this.proj.xz(lat, lon); seen.add(id);
      if (!p.ready || Math.hypot(x - p.x, z - p.z) > 30) Object.assign(p, { x, z, a, ready: true });
      Object.assign(p, { tx: x, tz: z, ta: a, v, f });
    }
    for (const id of this.players.keys()) if (!seen.has(id)) this.drop(id);
    this.onCount(this.players.size + 1);
  }
  info(m) {
    if (this.players.has(m.id) || this.players.size >= MAX) return;
    this.players.set(m.id, { name: m.ad, color: m.renk, tag: tag(m.ad) });
  }
  drop(id) { const p = this.players.get(id); if (!p) return; this.scene.remove(p.tag); p.tag.material.map.dispose(); p.tag.material.dispose(); this.players.delete(id); }
  clear() { for (const id of [...this.players.keys()]) this.drop(id); this.meshes.forEach(m => { m.count = 0; }); this.onCount(0); }

  update(dt, car, flags) {
    this.sendT += dt;
    if (this.sendT > .1 && this.on && this.me) {
      this.sendT = 0; const [lat, lon] = this.proj.latlon(car.x, car.z);
      const at = [+lat.toFixed(7), +lon.toFixed(7), +car.a.toFixed(3)];
      this.send({ t: 'k', k: [...at, +car.speed.toFixed(2), flags] }); this.me.yer = [at]; // kopup dönünce aynı yerden
    }
    let i = 0; const k = Math.min(1, dt * 9);
    for (const p of this.players.values()) {
      if (!p.ready) continue;
      p.tx += Math.sin(p.ta) * p.v * dt; p.tz += Math.cos(p.ta) * p.v * dt;
      p.x += (p.tx - p.x) * k; p.z += (p.tz - p.z) * k; const d = p.ta - p.a; p.a += Math.atan2(Math.sin(d), Math.cos(d)) * k;
      lay(this.o, this.world.terrain, p.x, p.z, p.a, .05); this.o.updateMatrix();
      this.meshes.forEach(m => m.setMatrixAt(i, this.o.matrix)); this.meshes[0].setColorAt(i, this.c.set(p.color));
      if (!p.tag.parent) this.scene.add(p.tag); p.tag.position.set(p.x, this.o.position.y + 2.35, p.z); i++;
    }
    this.meshes.forEach(m => { m.count = i; m.instanceMatrix.needsUpdate = true; }); if (this.meshes[0].instanceColor) this.meshes[0].instanceColor.needsUpdate = true;
  }
}

function tag(text) {
  const c = document.createElement('canvas'); c.width = 512; c.height = 96; const g = c.getContext('2d');
  g.font = '700 50px Overpass, Arial, sans-serif'; const w = Math.min(500, g.measureText(text).width + 44);
  g.fillStyle = '#123a8c'; g.fillRect(256 - w / 2, 8, w, 80); g.fillStyle = '#fff'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(text, 256, 52, 470);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace;
  const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: t, transparent: true, depthWrite: false })); s.scale.set(4.2, .79, 1); s.renderOrder = 20;
  return s;
}
