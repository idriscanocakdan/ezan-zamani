// Karo karo mahalle kurar: yollar, binalar, ağaçlar, tabelalar ve çarpışma verisi.
import * as THREE from 'three';
import { Geo } from './mesh.js';
import { Grid, closest, rng } from './grid.js';
import { TILE, parseOSM, inside } from './geo.js';
import { Terrain, lay } from './terrain.js';
import * as M from './models.js';
import * as T from './textures.js';

const PLASTER = ['#ead9b8', '#f0e7d6', '#e3c49a', '#d9a987', '#e9cfc0', '#cfd6d2', '#d8c9a3', '#c98f76', '#f3efe4', '#bccbd1', '#e6d08f', '#d9d4ca'];
const TILES = ['#a4523a', '#b05f43', '#98492f', '#ab6a4c'];
export const PAINTS = ['#f4f4f1', '#f4f4f1', '#c9ced2', '#8d959b', '#26292c', '#9c1f24', '#1f4478', '#5d6f4c', '#cdb38b', '#e0a91b'];
const MAIN = new Set(['primary', 'secondary', 'tertiary', 'trunk', 'pedestrian']);

const yieldFrame = () => new Promise(r => setTimeout(r));

// Zemin katmanları aynı üçgenlere oturur; küçük yükselti ve derinlik kaydırmasıyla titreme olmaz.
function layer(opts, order) {
  const m = new THREE.MeshLambertMaterial({ vertexColors: true, polygonOffset: true, polygonOffsetFactor: -order, polygonOffsetUnits: -order * 6, ...opts });
  m.userData.order = order;
  return m;
}

export class World {
  constructor(scene, load) {
    this.scene = scene; this.load = load;
    this.tiles = new Map();
    this.mats = this.materials();
    const cars = M.parkedCar();
    this.geos = { tree: M.tree(), treeFar: M.tree(0), plane: M.plane(), bench: M.bench(), fountain: M.fountain(), statue: M.statue(), signal: M.signalPole(), station: M.station(), lamp: M.lamp(), heater: M.heater(), carPaint: cars.paint, carTrim: cars.trim };
    this.night = false;
    this.terrain = new Terrain(scene, layer({}, 0));
    this.reset(null);
  }

  materials() {
    const f = [0, 1, 2].map(k => T.facade(k)), gr = [0, 1].map(k => T.ground(k)), asphalt = T.asphalt(), pave = T.paving();
    const wall = t => new THREE.MeshLambertMaterial({ vertexColors: true, map: t.map, emissiveMap: t.glow, emissive: 0xffffff, emissiveIntensity: 0 });
    return {
      green: layer({ map: asphalt }, 1), pave: layer({ map: pave }, 2), curb: layer({}, 2.5), road: layer({ map: asphalt }, 3), paint: layer({}, 4),
      wall: f.map(wall), ground: gr.map(wall),
      solid: new THREE.MeshLambertMaterial({ vertexColors: true }),
      sign: null,
    };
  }

  reset(proj) {
    for (const t of this.tiles.values()) this.dispose(t);
    this.tiles.clear();
    this.terrain.reset(proj && !proj.flat ? proj : null);
    this.proj = proj; this.seen = new Set();
    this.roads = new Grid(40); this.walls = new Grid(12); this.poles = new Grid(12); this.shapes = new Grid(40);
    this.graph = new Map(); // düğüm -> [{road, i}]
    this.epoch = (this.epoch || 0) + 1;
    this.queue = Promise.resolve(); this.failed = new Map();
  }

  key(i, j) { return i + ',' + j; }

  // Araba kenara yaklaştıkça komşu karoları sıraya koyar, uzaktakileri bırakır.
  update(x, z, onState) {
    if (!this.proj) return;
    const near = 270, want = [];
    for (let i = Math.round((x - near) / TILE); i <= Math.round((x + near) / TILE); i++)
      for (let j = Math.round((z - near) / TILE); j <= Math.round((z + near) / TILE); j++) want.push([i, j]);
    for (const [i, j] of want) {
      const k = this.key(i, j);
      if (!this.tiles.has(k) && !(this.failed.get(k) > performance.now())) this.request(i, j, onState).catch(() => {});
    }
    for (const [k, t] of this.tiles) if (t.ready && Math.hypot(t.i * TILE - x, t.j * TILE - z) > TILE * 2.1) { this.dispose(t); this.tiles.delete(k); }
  }

  request(i, j, onState = () => {}) {
    const k = this.key(i, j), epoch = this.epoch, t = { i, j, k, ids: [], meshes: [], ready: false };
    this.tiles.set(k, t);
    onState('load');
    const job = this.queue.then(async () => {
      if (epoch !== this.epoch) return;
      try {
        const [json] = await Promise.all([this.load(this.proj, i, j), this.terrain.ensure(i * TILE, j * TILE, 1250)]);
        if (epoch !== this.epoch) return;
        await this.build(t, json, epoch);
        t.ready = true; onState('ready');
      } catch (e) {
        if (epoch !== this.epoch) return;
        this.dispose(t); this.tiles.delete(k);
        this.failed.set(k, performance.now() + 30000);
        onState('error', e);
        throw e;
      }
    });
    this.queue = job.catch(() => {});
    return job;
  }

  dispose(t) {
    for (const m of t.meshes) { this.scene.remove(m); if (!m.isInstancedMesh) m.geometry.dispose(); else m.dispose(); if (m.userData.own) { m.material.map.dispose(); m.material.dispose(); } }
    t.ids.forEach(i => this.seen.delete(i));
    t.dead = true;
    if (!this.roads) return;
    for (const g of [this.roads, this.walls, this.poles, this.shapes]) g.removeOwner(t);
    for (const [n, l] of this.graph) { const f = l.filter(e => e.road.owner !== t); f.length ? this.graph.set(n, f) : this.graph.delete(n); }
  }

  mesh(t, geo, mat, { cast = false, receive = true, own = false } = {}) {
    if (geo.empty) return;
    const m = new THREE.Mesh(geo.build(), mat);
    m.renderOrder = mat.userData.order || 10; m.castShadow = cast; m.receiveShadow = receive; m.userData.own = own;
    m.matrixAutoUpdate = false;
    this.scene.add(m); t.meshes.push(m); m.userData.cell = m.boundingSphere;
    return m;
  }

  // Uzaktaki ağaçlar sadeleşir, küçük eşya (araba, bank, direk) hiç çizilmez.
  lod(x, z) {
    const g = this.geos;
    for (const t of this.tiles.values()) for (const m of t.meshes) {
      const s = m.userData.cell; if (!s) continue; const d = Math.hypot(s.center.x - x, s.center.z - z) - s.radius;
      if (m.geometry === g.tree || m.geometry === g.treeFar) m.geometry = d > 60 ? g.treeFar : g.tree; else if (m.geometry !== g.plane && m.geometry !== g.station) m.visible = d < 220;
    }
  }

  // Örnekler 100 m'lik parçalara bölünür ki görüş dışındakiler çizilmesin.
  instances(t, geo, mat, list, colors) {
    const cells = new Map();
    for (const e of list) { const k = Math.floor(e.x / 100) + ',' + Math.floor(e.z / 100); cells.has(k) ? cells.get(k).push(e) : cells.set(k, [e]); }
    for (const l of cells.values()) this.instanceCell(t, geo, mat, l, colors);
  }

  instanceCell(t, geo, mat, list, colors) {
    const m = new THREE.InstancedMesh(geo, mat, list.length), o = new THREE.Object3D(), c = new THREE.Color();
    list.forEach((e, i) => {
      if (e.lay) lay(o, this.terrain, e.x, e.z, e.r, .05); else { o.position.set(e.x, e.y ?? this.terrain.y(e.x, e.z), e.z); o.rotation.set(0, e.r || 0, 0); } o.scale.setScalar(e.s || 1); o.updateMatrix();
      m.setMatrixAt(i, o.matrix); if (colors) m.setColorAt(i, c.set(e.color));
    });
    m.computeBoundingSphere();
    m.renderOrder = 10; m.castShadow = true; m.receiveShadow = true;
    this.scene.add(m); t.meshes.push(m);
  }

  nearestRoad(x, z, r, ok = () => true) {
    let best = null;
    for (const s of this.roads.near(x, z, r)) {
      if (!ok(s.road)) continue;
      const c = closest(x, z, s);
      if (c.d <= r && (!best || c.d < best.d)) best = { ...c, seg: s, road: s.road };
    }
    return best;
  }

  onRoad(x, z, pad) {
    for (const s of this.roads.near(x, z, 9)) if (!s.road.walk && closest(x, z, s).d < s.road.width / 2 + pad) return true;
    return false;
  }
  inBuilding(x, z) {
    for (const b of this.shapes.near(x, z, 1)) if (inside(x, z, b.outer)) return true;
    return false;
  }

  async build(t, json, epoch) {
    const all = parseOSM(json, this.proj), D = parseOSM(json, this.proj, this.seen);
    t.ids = D.ids; t.data = D;
    // --- yol ağı
    for (const r of D.roads) {
      r.owner = t;
      for (let i = 0; i < r.pts.length; i++) {
        if (!r.walk && r.nodes[i]) { let l = this.graph.get(r.nodes[i]); if (!l) this.graph.set(r.nodes[i], l = []); l.push({ road: r, i }); }
        if (i) { const [a, b] = [r.pts[i - 1], r.pts[i]]; this.roads.add({ owner: t, road: r, i: i - 1, ax: a[0], az: a[1], bx: b[0], bz: b[1] }, a[0], a[1], b[0], b[1]); }
      }
    }
    for (const b of D.buildings) this.addShape(t, b);
    this.infill(t, D, all);
    this.buildGround(t, D);
    await yieldFrame(); if (epoch !== this.epoch) return;
    this.buildHouses(t, D);
    await yieldFrame(); if (epoch !== this.epoch) return;
    this.buildProps(t, D);
    t.path = this.mapPaths(D);
  }

  addShape(t, b) {
    b.owner = t;
    const xs = b.outer.map(p => p[0]), zs = b.outer.map(p => p[1]);
    this.shapes.add(b, Math.min(...xs), Math.min(...zs), Math.max(...xs), Math.max(...zs));
  }

  // OpenStreetMap'te Türkiye'nin pek çok mahallesinde binalar eksik. Haritada boş görünen
  // yol kenarlarını tahminî binalarla doldurur; gerçek bina, yol, park, okul vb. üstüne koymaz.
  infill(t, D, all) { // all: komşu karoyla paylaşılanlar dahil; sonuç yükleme sırasına bağlı olmasın
    const H = TILE / 2, x0 = t.i * TILE, z0 = t.j * TILE, roads = new Set(), own = new Set(all.roads.map(r => r.id));
    let len = 0;
    for (const s of this.roads.near(x0, z0, H)) if (own.has(s.road.id) && /^(primary|secondary|tertiary|residential|living_street|pedestrian)$/.test(s.road.kind)) { roads.add(s.road); len += Math.hypot(s.bx - s.ax, s.bz - s.az); }
    t.real = all.buildings.length; t.guess = 0;
    if (len < 2500) return; // kırsal: boşluk gerçekten boşluktur
    const keep = [...all.clear, ...all.plazas, ...all.greens.filter(g => !(g.cover && g.kind !== 'wood')).map(g => g.ring), ...all.waters.map(g => g.ring)];
    const free = (x, z) => {
      if (Math.abs(x - x0) > H - 7 || Math.abs(z - z0) > H - 7 || this.inBuilding(x, z)) return false;
      for (const s of this.roads.near(x, z, 9)) if (own.has(s.road.id) && closest(x, z, s).d < s.road.width / 2 + (s.road.walk ? .4 : 2.3)) return false;
      for (const l of all.rails) for (let i = 1; i < l.length; i++) if (closest(x, z, { ax: l[i - 1][0], az: l[i - 1][1], bx: l[i][0], bz: l[i][1] }).d < 4) return false;
      return !keep.some(r => inside(x, z, r));
    };
    for (const r of [...roads].sort((a, b) => b.width - a.width || a.id - b.id)) for (const side of [-1, 1]) {
      const R = rng(r.id % 1e9 + side); let busy = -1, pos = 0;
      walk(r.pts, 2, 3, (x, z, ux, uz) => {
        pos += 2; if (pos < busy) return;
        const w = 10 + Math.floor(R() * 4) * 2, d = 10 + R() * 5, off = side * (r.width / 2 + 3), nx = -uz * side, nz = ux * side;
        const at = (a, b) => [x - uz * off + ux * a + nx * b, z + ux * off + uz * a + nz * b];
        for (let a = 0; a <= 4; a++) for (let b = 0; b <= 4; b++) if (!free(...at(w * a / 4, d * b / 4))) return;
        const outer = [at(0, 0), at(w, 0), at(w, d), at(0, d)]; if (side < 0) outer.reverse();
        if ([...this.shapes.near(x + nx * 8, z + nz * 8, 12)].some(o => o.outer.some(p => inside(p[0], p[1], outer)))) return;
        const b = { id: Math.floor(R() * 2e9), outer, holes: [], area: w * d, mosque: false, name: '', kind: 'apartments', height: 0, levels: MAIN.has(r.kind) ? 4 + Math.floor(R() * 3) : 2 + Math.floor(R() * 4), shop: false, guess: true };
        D.buildings.push(b); this.addShape(t, b); t.guess++; busy = pos + w + (R() < .15 ? 4 : .3);
      });
    }
  }

  buildGround(t, D) {
    const [green, pave, curb, road, paint] = [.01, .02, .03, .04, .05].map(l => new Geo(this.terrain, l));
    const G = green.color('#7f9b55'), PK = green.color('#87a65a'), WT = green.color('#5d93ab'), PV = pave.color('#b9aea2'), PZ = pave.color('#c6bbab'), CB = curb.color('#d3d0c8');
    const AS = road.color('#86878a'), AS2 = road.color('#929294'), WH = paint.color('#eceae2'), RL = paint.color('#7c8083'), GR = paint.color('#77787a');
    const TONE = { park: PK, garden: PK, farmland: green.color('#b9a866'), orchard: green.color('#8f9f57'), meadow: green.color('#93a65e'), scrub: green.color('#8b9a5f'), wood: green.color('#6d8a4a'), forest: green.color('#6d8a4a') };
    for (const g of [...D.greens].sort((a, b) => b.cover - a.cover)) green.polygon(g.ring, [], 0, TONE[g.kind] || G); // önce uydu örtüsü, üstüne parklar
    for (const w of D.waters) green.polygon(w.ring, [], 0, WT);
    for (const p of D.plazas) pave.polygon(p, [], 0, D.squares.includes(p) ? pave.color('#d9cbb2') : PZ, 3);
    for (const r of D.roads) {
      if (r.walk) { pave.ribbon(r.pts, r.width, PZ, true, 0, 4); continue; }
      if (r.kind !== 'service' && r.width >= 5) { pave.ribbon(r.pts, r.width + 5, PV, true, 0, 4); curb.ribbon(r.pts, r.width + .5, CB); }
      road.ribbon(r.pts, r.width, r.kind === 'service' ? AS2 : AS);
    }
    for (const r of D.roads) if (!r.walk) this.markings(paint, r, D, WH);
    for (const l of D.rails) paint.ribbon(l, 2.3, GR, false);
    for (const l of D.rails) for (const s of [-.72, .72]) paint.ribbon(offsetLine(l, s), .11, RL, false);
    this.mesh(t, green, this.mats.green); this.mesh(t, pave, this.mats.pave); this.mesh(t, curb, this.mats.curb);
    this.mesh(t, road, this.mats.road); this.mesh(t, paint, this.mats.paint);
  }

  junction(node) { const l = this.graph.get(node); return l && (l.length > 2 || (l.length === 2 && l.some(e => e.i > 0 && e.i < e.road.pts.length - 1))); }

  markings(g, r, D, col) {
    if (r.kind === 'service' || r.kind === 'living_street') return;
    const J = r.pts.filter((_, i) => this.junction(r.nodes[i]));
    const clear = (x, z, d) => J.every(p => Math.hypot(p[0] - x, p[1] - z) > d);
    const wide = r.width >= 8, lines = [];
    const lanes = r.lanes || Math.max(1, Math.round(r.width / 3.4));
    if (r.oneway) for (let k = 1; k < lanes; k++) lines.push(-r.width / 2 + r.width * k / lanes);
    else if (wide) { lines.push(0); if (lanes >= 4) lines.push(-r.width / 4, r.width / 4); }
    walk(r.pts, 7, 2, (x, z, ux, uz) => {
      if (!clear(x, z, r.width * .8 + 3)) return;
      for (const o of lines) { const a = [x - uz * o, z + ux * o]; g.ribbon([[a[0] - ux * 1.5, a[1] - uz * 1.5], [a[0] + ux * 1.5, a[1] + uz * 1.5]], .14, col, false); }
    });
    r.nodes.forEach((n, i) => {
      if (!D.crossings.has(n)) return;
      // Kavşağın ortasındaki geçidi her kolun ağzına, yol üstündekini yerine çizer.
      const at = this.junction(n) ? r.width / 2 + 6 : 0;
      for (const d of at ? [-1, 1] : [1]) {
        const p = r.pts[i], q = r.pts[i + d] || (at ? null : r.pts[i - d]); if (!q) continue;
        const l = Math.hypot(q[0] - p[0], q[1] - p[1]) || 1, ux = (q[0] - p[0]) / l, uz = (q[1] - p[1]) / l;
        if (at > l) continue;
        const x = p[0] + ux * at, z = p[1] + uz * at;
        for (let o = -r.width / 2 + .5; o < r.width / 2 - .2; o += 1) g.ribbon([[x - uz * o - ux * 1.4, z + ux * o - uz * 1.4], [x - uz * o + ux * 1.4, z + ux * o + uz * 1.4]], .5, col, false);
      }
    });
  }

  buildHouses(t, D) {
    const walls = [new Geo(), new Geo(), new Geo()], ground = [new Geo(), new Geo()], solid = new Geo();
    const heaters = [], signs = [];
    t.edges = [];
    for (const b of D.buildings) {
      const R = rng(b.id % 2147483647), col = solid.color(b.wall || PLASTER[Math.floor(R() * PLASTER.length)]);
      const seed = [Math.floor(R() * 4), Math.floor(R() * 4)];
      let lv = b.levels || (b.area < 45 ? 1 : b.area < 130 ? 2 + Math.floor(R() * 2) : b.area > 2500 ? 3 : 3 + Math.floor(R() * 4));
      if (!b.levels && /^(house|detached|garage|hut|shed|kiosk)$/.test(b.kind)) lv = b.kind === 'house' || b.kind === 'detached' ? 2 : 1;
      let H = b.height || (b.mosque ? 8 : lv * 3 + .4);
      H = Math.min(Math.max(H, 2.6), 220);
      const kind = b.mosque ? 1 : /office|commercial|retail|hotel/.test(b.kind) || H > 40 ? 2 : R() < .6 ? 0 : 1;
      // Yamaçta bina en yüksek köşesine göre oturur, aşağı kalan yüz temel duvarıyla kapanır.
      const ys = b.outer.map(p => this.terrain.y(p[0], p[1])), y0 = b.y = Math.max(...ys), low = Math.min(...ys) - .4;
      const G = Math.min(H, 3.4), pass = b.pass = this.crossesRoad(b);
      const rings = [b.outer, ...b.holes];
      let front = null;
      rings.forEach((ring, ri) => ring.forEach((a, i) => {
        const c = ring[(i + 1) % ring.length], dx = c[0] - a[0], dz = c[1] - a[1], L = Math.hypot(dx, dz), nx = dz / L, nz = -dx / L;
        if (!pass) this.walls.add({ owner: t, ax: a[0], az: a[1], bx: c[0], bz: c[1] }, a[0], a[1], c[0], c[1]);
        const mx = (a[0] + c[0]) / 2, mz = (a[1] + c[1]) / 2;
        let shop = false;
        if (!ri && L > 4 && !b.mosque) {
          const e = { ax: a[0], az: a[1], bx: c[0], bz: c[1], nx, nz, L, H, b }; t.edges.push(e);
          const n = this.nearestRoad(mx + nx * 3, mz + nz * 3, 11, r => MAIN.has(r.kind));
          shop = !!n || b.shop || D.pois.some(p => Math.hypot(p.x - mx, p.z - mz) < L / 2 + 2);
          if (L > 7 && (!front || L > front.L)) front = { a, dx: dx / L, dz: dz / L, nx, nz, L };
        }
        const q = (g, h0, h1, u0, v0, u1, v1, cl) => g.quad([c[0], y0 + h0, c[1]], [a[0], y0 + h0, a[1]], [a[0], y0 + h1, a[1]], [c[0], y0 + h1, c[1]], cl, u1, v0, u0, v1);
        if (y0 - low > .45) q(solid, low - y0, 0, 0, 0, 0, 0, solid.color('#9d968a'));
        if (b.mosque) { q(walls[1], 0, H, .01, .02, .012, .03, solid.color('#ddd3be')); return; }
        const units = Math.max(1, Math.round(L / 3.4)), gu = L < 2 ? [.002, .004] : [seed[0] / 4, (seed[0] + units) / 4];
        q(ground[shop ? 0 : 1], 0, G, gu[0], 0, gu[1], 1, shop ? solid.color('#f2efe8') : col);
        if (H > G + .3) {
          const fl = Math.max(1, Math.round((H - G) / 3)), bays = Math.max(1, Math.round(L / 3));
          const u = L < 1.6 ? [.002, .02] : [(seed[0] + i) / 4, (seed[0] + i + bays) / 4];
          q(walls[kind], G, H, u[0], seed[1] / 4, u[1], (seed[1] + fl) / 4, col);
        }
      }));
      // Sokağa bakan cephede balkon sırası
      if (front && kind === 0 && H > 8 && R() < .7) {
        const fl = Math.round((H - G) / 3), n = Math.max(1, Math.floor(front.L / 8)), w = 2.7, rail = solid.color(R() < .5 ? '#eeeae0' : '#5d6468'), slab = solid.color('#cfc8bb');
        for (let k = 0; k < n; k++) for (let f = 0; f < Math.min(fl, 12); f++) {
          const s = front.L * (k + .5) / n - w / 2, y = G + f * 3;
          const P = (o, d, h) => [front.a[0] + front.dx * (s + o) + front.nx * d, y0 + y + h, front.a[1] + front.dz * (s + o) + front.nz * d];
          slabBox(solid, P, w, 1.15, -.02, .14, slab); slabBox(solid, P, w, 1.15, .14, .95, rail);
        }
      }
      this.roof(solid, b, y0 + H, H, R, heaters);
    }
    // Gerçek dükkân adları en yakın cepheye asılır.
    const used = new Set();
    const mix = p => Math.abs(Math.sin(p.x * 12.9 + p.z * 78.2)); // tabela sınırı dolarsa hepsi aynı köşede toplanmasın
    for (const p of [...D.pois].sort((a, b) => mix(a) - mix(b))) {
      if (signs.length >= T.SIGNS - Math.min(24, D.places.length)) break;
      let best = null;
      for (const e of t.edges) {
        const c = closest(p.x, p.z, e), rd = c.d < 14 && this.nearestRoad((e.ax + e.bx) / 2 + e.nx * 4, (e.az + e.bz) / 2 + e.nz * 4, 14, r => r.kind !== 'service');
        const score = c.d + (rd ? rd.d * .5 : 20);
        if (c.d < 14 && (!best || score < best.score)) best = { e, t: c.t, score };
      }
      if (!best) continue;
      const w = Math.min(4.6, best.e.L * .9), slot = best.e.b.id + ':' + best.e.ax.toFixed(0) + ':' + Math.round(best.t * best.e.L / 5);
      if (used.has(slot)) continue; used.add(slot);
      signs.push({ ...best, w, name: p.name });
    }
    walls.forEach((g, i) => this.mesh(t, g, this.mats.wall[i], { cast: true }));
    ground.forEach((g, i) => this.mesh(t, g, this.mats.ground[i], { cast: true }));
    const solid2 = new Geo();
    this.mesh(t, solid, this.mats.solid, { cast: true });
    this.instances(t, this.geos.heater, this.mats.solid, heaters);
    const boards = this.boards(t, [...D.fuel.slice(0, 6), ...D.places], solid2);
    if (signs.length || boards.length) {
      const g = new Geo(), W = [1, 1, 1];
      signs.forEach((s, i) => {
        const e = s.e, m = Math.max(s.w / 2, Math.min(e.L - s.w / 2, s.t * e.L)), dx = (e.bx - e.ax) / e.L, dz = (e.bz - e.az) / e.L;
        const h = s.w / 8, y = 2.65 + e.b.y, P = (o, yy) => [e.ax + dx * (m + o) + e.nx * .16, yy, e.az + dz * (m + o) + e.nz * .16];
        const u = (i % 4) / 4, v = 1 - (Math.floor(i / 4) + 1) / 24;
        g.quad(P(s.w / 2, y), P(-s.w / 2, y), P(-s.w / 2, y + h), P(s.w / 2, y + h), W, u, v, u + .25, v + 1 / 24);
      });
      boards.forEach((s, k) => {
        const i = signs.length + k, u = (i % 4) / 4, v = 1 - (Math.floor(i / 4) + 1) / 24, fx = Math.sin(s.a), fz = Math.cos(s.a);
        for (const d of [1, -1]) { // iki yüzlü: yola dik durur
          const P = (o, y) => [s.px + fz * o * d + fx * .06 * d, s.y + y, s.pz - fx * o * d + fz * .06 * d];
          g.quad(P(-1.6, 2.9), P(1.6, 2.9), P(1.6, 3.3), P(-1.6, 3.3), W, u, v, u + .25, v + 1 / 24);
        }
      });
      this.mesh(t, solid2, this.mats.solid, { cast: true });
      const map = T.signAtlas([...signs, ...boards]);
      this.mesh(t, g, new THREE.MeshLambertMaterial({ vertexColors: true, map, emissiveMap: map, emissive: 0xffffff, emissiveIntensity: this.night ? .7 : .08 }), { own: true });
    }
  }

  // Hastane, polis, okul gibi yerlerin yol kenarındaki direkli tabelası.
  boards(t, places, g) {
    const out = [];
    for (const p of places) {
      if (out.length >= 24 || out.some(o => o.name === p.name && Math.hypot(o.x - p.x, o.z - p.z) < 60)) continue;
      const n = this.nearestRoad(p.x, p.z, 150, r => !r.walk); if (!n) continue;
      const s = n.seg, l = Math.hypot(s.bx - s.ax, s.bz - s.az), ux = (s.bx - s.ax) / l, uz = (s.bz - s.az) / l;
      let d = Math.sign((p.x - n.px) * -uz + (p.z - n.pz) * ux) || 1, spot = null;
      for (let k = 0; k < 24 && !spot; k++) { // kavşağa ya da binaya denk gelirse yol boyunca kaydır
        const o = (k % 2 ? 1 : -1) * Math.ceil(k / 2) * 3, c = n.road.width / 2 + 1.9, x = n.px + ux * o - uz * c * d, z = n.pz + uz * o + ux * c * d;
        if (!this.onRoad(x, z, 1.5) && !this.inBuilding(x, z)) spot = [x, z];
      }
      if (!spot) continue;
      const [px, pz] = spot, y = this.terrain.y(px, pz), a = Math.atan2(ux, uz);
      g.add(new THREE.CylinderGeometry(.06, .06, 3.3, 6), '#5b6165', px, y + 1.65, pz).add(new THREE.BoxGeometry(3.3, .5, .08), '#e8e8e4', px, y + 3.1, pz, 0, a);
      this.poles.add({ owner: t, x: px, z: pz, r: .12 }, px, pz, px, pz); out.push({ ...p, px, pz, y, a });
    }
    return out;
  }

  crossesRoad(b) {
    const xs = b.outer.map(p => p[0]), zs = b.outer.map(p => p[1]);
    const cx = (Math.min(...xs) + Math.max(...xs)) / 2, cz = (Math.min(...zs) + Math.max(...zs)) / 2, r = Math.max(Math.max(...xs) - cx, Math.max(...zs) - cz) + 1;
    for (const s of this.roads.near(cx, cz, r)) {
      if (s.road.walk) continue;
      const n = Math.max(1, Math.ceil(Math.hypot(s.bx - s.ax, s.bz - s.az) / 2));
      for (let k = 0; k <= n; k++) if (inside(s.ax + (s.bx - s.ax) * k / n, s.az + (s.bz - s.az) * k / n, b.outer)) return true;
    }
    return false;
  }

  roof(g, b, H, tall, R, heaters) { // H mutlak, tall binanın kendi yüksekliği
    const p = b.outer, red = g.color(b.roof || TILES[Math.floor(R() * 4)]);
    const cx = p.reduce((s, q) => s + q[0], 0) / p.length, cz = p.reduce((s, q) => s + q[1], 0) / p.length;
    if (b.mosque) {
      g.polygon(p, b.holes, H, g.color('#a9a596'));
      const r = Math.min(Math.sqrt(b.area) * .36, 14);
      if (inside(cx, cz, p)) M.dome(g, cx, H, cz, r);
      const c = p[0], l = Math.hypot(c[0] - cx, c[1] - cz) || 1, mx = c[0] + (c[0] - cx) / l * .4, mz = c[1] + (c[1] - cz) / l * .4;
      if (!this.onRoad(mx, mz, 2)) { M.minaret(g, mx, b.y - 1, mz, Math.max(24, tall * 2.6)); this.poles.add({ owner: b.owner, x: mx, z: mz, r: 1.6 }, mx, mz, mx, mz); }
      return;
    }
    if (p.length === 4 && !b.holes.length && b.area < 700 && tall < 26) {
      const len = i => Math.hypot(p[(i + 1) % 4][0] - p[i][0], p[(i + 1) % 4][1] - p[i][1]);
      const o = len(0) + len(2) >= len(1) + len(3) ? 0 : 1, q = [0, 1, 2, 3].map(i => {
        const v = p[(i + o) % 4], l = Math.hypot(v[0] - cx, v[1] - cz); return [v[0] + (v[0] - cx) / l * .6, v[1] + (v[1] - cz) / l * .6];
      });
      const mid = (a, c) => [(a[0] + c[0]) / 2, (a[1] + c[1]) / 2], m1 = mid(q[3], q[0]), m2 = mid(q[1], q[2]);
      const L = Math.hypot(m2[0] - m1[0], m2[1] - m1[1]), w = (len(1 - o) + len(3 - o)) / 2 || 1, k = Math.min(.46, w / 2 / L), h = Math.min(w * .21, 3.2);
      const r1 = [m1[0] + (m2[0] - m1[0]) * k, m1[1] + (m2[1] - m1[1]) * k], r2 = [m2[0] + (m1[0] - m2[0]) * k, m2[1] + (m1[1] - m2[1]) * k];
      const lo = v => [v[0], H - .05, v[1]], hi = v => [v[0], H + h, v[1]];
      // Dış halka A>0 yönlü: yukarı bakması için ters sırayla örülür.
      g.quad(lo(q[1]), lo(q[0]), hi(r1), hi(r2), red); g.quad(lo(q[3]), lo(q[2]), hi(r2), hi(r1), red);
      g.tri(lo(q[2]), lo(q[1]), hi(r2), red); g.tri(lo(q[0]), lo(q[3]), hi(r1), red);
      g.quad(lo(q[0]), lo(q[1]), lo(q[2]), lo(q[3]), g.color('#8d8276'));
      return;
    }
    const top = R() < .5 ? red : g.color('#a7a49c'), edge = g.color('#d6d0c4');
    g.polygon(p, b.holes, H, top);
    if (p.length < 40) p.forEach((a, i) => { const c = p[(i + 1) % p.length]; g.quad([c[0], H, c[1]], [a[0], H, a[1]], [a[0], H + .6, a[1]], [c[0], H + .6, c[1]], edge); g.quad([a[0], H, a[1]], [c[0], H, c[1]], [c[0], H + .6, c[1]], [a[0], H + .6, a[1]], edge); });
    if (b.area < 900 && inside(cx, cz, p)) heaters.push({ x: cx, y: H, z: cz, r: 0 });
  }

  buildProps(t, D) {
    const trees = [], lamps = [], cars = []; let R = rng(t.i * 7919 + t.j * 104729 + 77);
    const pole = (x, z, r) => this.poles.add({ owner: t, x, z, r }, x, z, x, z);
    const planes = [], kit = { bench: [], fountain: [], statue: [], signal: [], station: [] };
    const put = (kind, x, z, r, rad) => { kit[kind].push({ x, z, r }); if (rad) pole(x, z, rad); };
    const clearOf = (x, z, d) => { for (const p of this.poles.near(x, z, d + 2)) if (Math.hypot(p.x - x, p.z - z) < d + p.r) return false; return !this.onRoad(x, z, d * .6) && !this.inBuilding(x, z); };
    const facing = (x, z) => { const n = this.nearestRoad(x, z, 60, r => !r.walk); return n ? Math.atan2(n.px - x, n.pz - z) : 0; };
    for (const f of D.fuel) this.stationAt(t, f, put);
    for (const p of D.props) {
      if (p.kind === 'fountain' && clearOf(p.x, p.z, 2.4)) put('fountain', p.x, p.z, 0, 2.7);
      if (p.kind === 'statue' && clearOf(p.x, p.z, 1.8)) put('statue', p.x, p.z, facing(p.x, p.z), 1.7);
      if (p.kind === 'bench' && clearOf(p.x, p.z, .6)) put('bench', p.x, p.z, facing(p.x, p.z), .5);
      if (p.kind === 'traffic_signals') { const n = this.nearestRoad(p.x, p.z, 25, r => !r.walk); if (n) { const s = n.seg, a = Math.atan2(s.bx - s.ax, s.bz - s.az), o = n.road.width / 2 + .8, x = n.px - Math.cos(a) * o, z = n.pz + Math.sin(a) * o; if (!this.onRoad(x, z, .3)) put('signal', x, z, a + Math.PI, .15); } }
    }
    // Meydan: kaydında bank yoksa kenarına bank dizilir, ortası boş kalır.
    for (const q of D.squares) {
      const cx = q.reduce((s, p) => s + p[0], 0) / q.length, cz = q.reduce((s, p) => s + p[1], 0) / q.length;
      walk([...q, q[0]], 13, 6, (x, z, ux, uz) => { let nx = -uz, nz = ux; if (!inside(x + nx * 2, z + nz * 2, q)) { nx = -nx; nz = -nz; } const px = x + nx * 2.2, pz = z + nz * 2.2; if (kit.bench.length < 60 && inside(px, pz, q) && clearOf(px, pz, 1)) put('bench', px, pz, Math.atan2(cx - px, cz - pz), .5); });
    }
    const tree = (x, z, h = 0, src = 1) => {
      if (trees.length > 1100 || this.onRoad(x, z, .5) || this.inBuilding(x, z)) return;
      for (const p of this.poles.near(x, z, 2)) if (Math.hypot(p.x - x, p.z - z) < 2) return;
      if (src === 2 || h >= 17) { planes.push({ x, z, r: R() * 6.3, s: h ? Math.min(1.7, Math.max(.8, h / 14)) : 1.25 }); pole(x, z, .95); return; } // çınar
      trees.push({ x, z, r: R() * 6.3, s: h ? Math.min(3, Math.max(.7, h / 5.6)) : .8 + R() * .55 }); pole(x, z, .25);
    };
    [...D.trees].sort((a, b) => b[3] - a[3] || b[2] - a[2]).forEach(p => tree(...p));
    // Gerçek ağaç haritası varsa rastgele ağaç dikilmez.
    if (!D.real) for (const g of D.greens) {
      if (g.kind === 'pitch' || g.kind === 'meadow') continue;
      const xs = g.ring.map(p => p[0]), zs = g.ring.map(p => p[1]), x0 = Math.min(...xs), z0 = Math.min(...zs), w = Math.max(...xs) - x0, d = Math.max(...zs) - z0;
      const n = Math.min(160, w * d / (g.kind === 'grass' ? 170 : 85));
      for (let i = 0; i < n; i++) { const x = x0 + R() * w, z = z0 + R() * d; if (inside(x, z, g.ring)) tree(x, z); }
    }
    for (const r of D.roads) {
      if (r.walk || r.kind === 'service' || r.kind.startsWith('motorway')) continue;
      R = rng(r.id % 1e9 + 5); // park eden arabalar her oyuncuda aynı
      const J = r.pts.filter((_, i) => this.junction(r.nodes[i])), clear = (x, z, d) => J.every(p => Math.hypot(p[0] - x, p[1] - z) > d);
      let side = 1;
      walk(r.pts, 27, 9, (x, z, ux, uz) => {
        side = -side; const o = side * (r.width / 2 + .7), px = x - uz * o, pz = z + ux * o;
        if (this.onRoad(px, pz, .3) || this.inBuilding(px, pz)) return;
        lamps.push({ x: px, z: pz, r: Math.atan2(uz * side, -ux * side) }); pole(px, pz, .15);
      });
      if (!D.real) walk(r.pts, 12, 5, (x, z, ux, uz) => { for (const s of [-1, 1]) if (R() < (MAIN.has(r.kind) ? .5 : .16)) { const o = s * (r.width / 2 + 1.3); tree(x - uz * o, z + ux * o); } });
      if (r.width >= 5.8 && /residential|unclassified|living_street/.test(r.kind)) {
        const s = r.id % 2 ? 1 : -1;
        walk(r.pts, 5.6, 4, (x, z, ux, uz) => {
          if (R() > .42 || !clear(x, z, 12)) return;
          const o = s * (r.width / 2 - .15), px = x - uz * o, pz = z + ux * o, d = s > 0 ? 1 : -1;
          if (this.inBuilding(px, pz) || this.inBuilding(px - uz * s * .9, pz + ux * s * .9)) return;
          for (const p of this.poles.near(px, pz, 3)) if (Math.hypot(p.x - px, p.z - pz) < 2.4) return;
          cars.push({ x: px, z: pz, r: Math.atan2(ux * d, uz * d), lay: true, color: PAINTS[Math.floor(R() * PAINTS.length)] });
          pole(px + ux * 1.2, pz + uz * 1.2, .85); pole(px - ux * 1.2, pz - uz * 1.2, .85);
        });
      }
    }
    this.instances(t, this.geos.tree, this.mats.solid, trees); this.instances(t, this.geos.plane, this.mats.solid, planes);
    for (const k in kit) this.instances(t, this.geos[k], this.mats.solid, kit[k]);
    this.instances(t, this.geos.lamp, this.mats.solid, lamps);
    this.instances(t, this.geos.carPaint, this.mats.solid, cars, true);
    this.instances(t, this.geos.carTrim, this.mats.solid, cars);
    // Gece: lamba başı ışığı ve yere düşen ışık halkası
    const pool = new Geo(), W = [1, 1, 1];
    for (const l of lamps) {
      const x = l.x + Math.sin(l.r) * 1.75, z = l.z + Math.cos(l.r) * 1.75, r = 8.5;
      const q = (a, b) => [x + a, this.terrain.y(x + a, z + b) + .08, z + b], h = this.terrain.y(l.x, l.z) + 6.46;
      for (const [a, b] of [[-r, -r], [0, -r], [-r, 0], [0, 0]]) { const u = a < 0 ? 0 : .5, v = b < 0 ? 1 : .5; pool.quad(q(a, b + r), q(a + r, b + r), q(a + r, b), q(a, b), W, u, v - .5, u + .5, v); }
      pool.quad([x - .3, h, z + .3], [x - .3, h, z - .3], [x + .3, h, z - .3], [x + .3, h, z + .3], W, .5, .5, .5, .5);
    }
    this.mats.pool ||= poolMaterial();
    const m = this.mesh(t, pool, this.mats.pool, { receive: false });
    if (m) { m.visible = this.night; t.pool = m; }
  }

  // İstasyon yol kenarında boş yer arar; bulamazsa kaldırıma yalnızca dolum noktası konur.
  stationAt(t, f, put) {
    const n = this.nearestRoad(f.x, f.z, 120, r => !r.walk); if (!n) return;
    const s = n.seg, l = Math.hypot(s.bx - s.ax, s.bz - s.az), ux = (s.bx - s.ax) / l, uz = (s.bz - s.az) / l, d = Math.sign((f.x - n.px) * -uz + (f.z - n.pz) * ux) || 1, c = n.road.width / 2 + 7;
    Object.assign(f, { px: n.px, pz: n.pz, ok: true });
    for (let k = 0; k < 30; k++) for (const e of [d, -d]) {
      const o = (k % 2 ? 1 : -1) * Math.ceil(k / 2) * 4, x = n.px + ux * o - uz * c * e, z = n.pz + uz * o + ux * c * e; let ok = true;
      for (let a = -6; a <= 6 && ok; a += 3) for (let b = -4; b <= 4 && ok; b += 2) { const px = x + ux * a - uz * b, pz = z + uz * a + ux * b; if (this.onRoad(px, pz, .5) || this.inBuilding(px, pz)) ok = false; }
      if (!ok) continue;
      put('station', x, z, Math.atan2(uz * e, -ux * e)); for (const a of [-4, -2, 2, 4]) this.poles.add({ owner: t, x: x + ux * a, z: z + uz * a, r: .5 }, x + ux * a, z + uz * a, x + ux * a, z + uz * a);
      Object.assign(f, { px: n.px + ux * o, pz: n.pz + uz * o }); return;
    }
  }
  nearestFuel(x, z) {
    let b = null; for (const t of this.tiles.values()) for (const f of t.path ? t.data.fuel : []) if (f.ok) { const d = Math.hypot(f.px - x, f.pz - z); if (!b || d < b.d) b = { f, d }; } return b;
  }

  setNight(on) {
    this.night = on;
    [...this.mats.wall, ...this.mats.ground].forEach(m => { m.emissiveIntensity = on ? .85 : 0; });
    for (const t of this.tiles.values()) { if (t.pool) t.pool.visible = on; t.meshes.forEach(m => { if (m.userData.own) m.material.emissiveIntensity = on ? .7 : .08; }); }
  }

  mapPaths(D) {
    const line = l => { const p = new Path2D(); l.forEach(r => r.pts.forEach((q, i) => i ? p.lineTo(q[0], q[1]) : p.moveTo(q[0], q[1]))); return p; };
    const poly = l => { const p = new Path2D(); l.forEach(r => { r.forEach((q, i) => i ? p.lineTo(q[0], q[1]) : p.moveTo(q[0], q[1])); p.closePath(); }); return p; };
    const drive = D.roads.filter(r => !r.walk);
    return {
      green: poly(D.greens.map(g => g.ring)), water: poly(D.waters.map(g => g.ring)), house: poly(D.buildings.map(b => b.outer)),
      walk: line(D.roads.filter(r => r.walk)), minor: line(drive.filter(r => !MAIN.has(r.kind))), major: line(drive.filter(r => MAIN.has(r.kind))),
    };
  }
}

function poolMaterial() {
  const c = document.createElement('canvas'); c.width = c.height = 64; const g = c.getContext('2d'), q = g.createRadialGradient(32, 32, 0, 32, 32, 32);
  q.addColorStop(0, 'rgba(255,205,130,.75)'); q.addColorStop(.4, 'rgba(255,190,110,.3)'); q.addColorStop(1, 'rgba(255,180,90,0)');
  g.fillStyle = q; g.fillRect(0, 0, 64, 64);
  const m = new THREE.MeshBasicMaterial({ map: new THREE.CanvasTexture(c), transparent: true, blending: THREE.AdditiveBlending, depthWrite: false });
  m.polygonOffset = true; m.polygonOffsetFactor = -2; m.polygonOffsetUnits = -2; m.userData.order = 11;
  return m;
}

function slabBox(g, P, w, d, y0, y1, col) {
  g.quad(P(w, d, y0), P(0, d, y0), P(0, d, y1), P(w, d, y1), col);
  g.quad(P(0, d, y0), P(0, 0, y0), P(0, 0, y1), P(0, d, y1), col);
  g.quad(P(w, 0, y0), P(w, d, y0), P(w, d, y1), P(w, 0, y1), col);
  g.quad(P(0, d, y1), P(0, 0, y1), P(w, 0, y1), P(w, d, y1), col);
  g.quad(P(0, 0, y0), P(0, d, y0), P(w, d, y0), P(w, 0, y0), col);
}

function offsetLine(pts, o) {
  return pts.map((p, i) => { const a = pts[Math.max(0, i - 1)], b = pts[Math.min(pts.length - 1, i + 1)], l = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1; return [p[0] - (b[1] - a[1]) / l * o, p[1] + (b[0] - a[0]) / l * o]; });
}

// Çizgi boyunca eşit aralıkla yürür.
export function walk(pts, step, start, fn) {
  let next = start, s = 0;
  for (let i = 1; i < pts.length; i++) {
    const [ax, az] = pts[i - 1], [bx, bz] = pts[i], l = Math.hypot(bx - ax, bz - az), ux = (bx - ax) / l, uz = (bz - az) / l;
    while (next <= s + l) { const d = next - s; fn(ax + ux * d, az + uz * d, ux, uz); next += step; }
    s += l;
  }
}
