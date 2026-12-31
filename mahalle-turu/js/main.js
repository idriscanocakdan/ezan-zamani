import * as THREE from 'three';
import { World, PAINTS } from './world.js';
import { Car } from './car.js';
import { Traffic } from './traffic.js';
import { Sound } from './sound.js';
import { Projection, fetchOverpass, searchPlace, tileBox, TILE } from './geo.js';
import { DEMO, demoData } from './demo.js';
import { PLACES } from './places.js';
import { sky } from './textures.js';

const $ = id => document.getElementById(id);
const store = { get(k) { try { return localStorage.getItem(k); } catch { return null; } }, set(k, v) { try { localStorage.setItem(k, v); } catch { /* gizli sekme */ } } };

// ---------- sahne
const renderer = new THREE.WebGLRenderer({ canvas: $('view'), antialias: true, powerPreference: 'high-performance' });
const coarse = matchMedia('(pointer:coarse)').matches;
let ratio = Math.min(devicePixelRatio, coarse ? 1.75 : 2);
renderer.setPixelRatio(ratio);
renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
const scene = new THREE.Scene(), camera = new THREE.PerspectiveCamera(60, 1, .2, 1000);
const skies = [sky(false), sky(true)];
scene.fog = new THREE.Fog(0xcfe2ec, 150, 560);
const hemi = new THREE.HemisphereLight(0xcfe4f7, 0xa39782, 1.7), sun = new THREE.DirectionalLight(0xfff0d6, 3.1);
sun.castShadow = true; sun.shadow.mapSize.setScalar(coarse ? 1024 : 2048); sun.shadow.bias = -.0006; sun.shadow.normalBias = .04;
Object.assign(sun.shadow.camera, { left: -62, right: 62, top: 62, bottom: -62, near: 10, far: 260 });
scene.add(hemi, sun, sun.target);
const base = new THREE.Mesh(new THREE.PlaneGeometry(2400, 2400).rotateX(-Math.PI / 2), new THREE.MeshLambertMaterial({ color: '#b5aa98', depthTest: false, depthWrite: false }));
base.receiveShadow = true; base.renderOrder = 0; scene.add(base);

let place = null;
async function loadTile(proj, i, j) {
  if (place.demo) return i || j ? { elements: [] } : demoData(proj);
  if (place.tiles && Math.abs(i) <= place.tiles && Math.abs(j) <= place.tiles) {
    const r = await fetch(`data/${place.slug}/${i}_${j}.json`); if (r.ok) return r.json();
  }
  return fetchOverpass(tileBox(proj, i, j));
}
const world = new World(scene, loadTile), car = new Car(scene), traffic = new Traffic(scene, world), sound = new Sound();

// ---------- durum
const inp = { gas: false, brake: false, left: false, right: false, horn: false, drift: false, hand: false };
const st = { mode: 'menu', night: false, light: false, sig: '', cam: 0, ready: false, t: 0 };
const CAMS = [{ d: 6.6, h: 2.75, look: 1.15 }, { d: 11, h: 5, look: 1 }, { hood: true }, { d: 5, h: 34, look: 0 }];
let camA = 0;

function setNight(on) {
  st.night = on; world.setNight(on);
  scene.background = skies[+on]; scene.environment = skies[+on]; scene.environmentIntensity = on ? .25 : .55;
  scene.fog.color.set(on ? '#262e49' : '#cfe2ec');
  hemi.color.set(on ? '#5269a8' : '#cfe4f7'); hemi.groundColor.set(on ? '#2a2b3a' : '#a39782'); hemi.intensity = on ? .95 : 1.7;
  sun.color.set(on ? '#8fa8e8' : '#fff0d6'); sun.intensity = on ? .55 : 3.1;
  if (on) st.light = true; else st.light = false;
  paintTools();
}
function paintTools() {
  const b = k => document.querySelector(`[data-do=${k}]`);
  for (const [k, v] of [['night', st.night], ['light', st.light], ['sound', sound.on], ['hand', inp.hand], ['sigL', st.sig === 'L'], ['sigR', st.sig === 'R']]) { b(k).classList.toggle('on', v); b(k).setAttribute('aria-pressed', v); }
}
let toastT;
function toast(s, ms = 3200) { $('toast').textContent = s; $('toast').classList.add('show'); clearTimeout(toastT); toastT = setTimeout(() => $('toast').classList.remove('show'), ms); }

// ---------- yer değiştirme
function spawn(x, z) {
  const ok = r => !r.walk;
  const n = world.nearestRoad(x, z, 60, r => ok(r) && r.kind !== 'service') || world.nearestRoad(x, z, 420, ok);
  if (!n) return false;
  const s = n.seg, l = Math.hypot(s.bx - s.ax, s.bz - s.az), ux = (s.bx - s.ax) / l, uz = (s.bz - s.az) / l, o = n.road.oneway ? 0 : n.road.width * .22;
  car.place(n.px - uz * o, n.pz + ux * o, Math.atan2(ux, uz)); camA = car.a;
  return true;
}

let trip = 0;
async function go(p) {
  const mine = ++trip;
  place = p; st.ready = false; st.mode = 'load';
  $('results').replaceChildren(); document.activeElement?.blur();
  $('loadName').textContent = p.name; $('loadText').textContent = 'Sokaklar ve binalar indiriliyor. Kalabalık semtlerde yarım dakika sürebilir.'; $('load').hidden = false;
  world.reset(new Projection(p.lat, p.lon)); traffic.clear();
  try {
    await world.request(0, 0);
    if (mine !== trip) return;
    if (!spawn(0, 0)) throw new Error('yol yok');
  } catch (e) {
    if (mine !== trip) return;
    console.warn(e);
    menu();
    toast(e.message === 'yol yok' ? 'Burada araba yolu bulunamadı. Yakındaki bir sokağı dene.' : 'Harita indirilemedi. Bağlantını kontrol edip tekrar dene ya da Deneme Mahallesi ile başla.', 6000);
    return;
  }
  if (!p.demo) { store.set('son', JSON.stringify({ name: p.name, detail: p.detail, lat: p.lat, lon: p.lon, slug: p.slug, tiles: p.tiles })); }
  Object.assign(inp, { hand: false }); st.sig = '';
  $('area').textContent = p.name; $('street').textContent = '';
  $('load').hidden = true; document.body.classList.remove('menu');
  st.mode = 'drive'; st.ready = true; paintTools(); names();
}
async function menu() {
  const mine = ++trip;
  st.mode = 'menu'; st.ready = false; document.body.classList.add('menu'); $('load').hidden = true; $('map').hidden = true; sound.idle();
  place = DEMO; world.reset(new Projection(DEMO.lat, DEMO.lon)); traffic.clear(); drawPlaces();
  await world.request(0, 0).catch(() => {});
  if (mine !== trip) return;
  spawn(2, 34); car.a += Math.PI * (Math.cos(car.a) > 0 ? 0 : 1); st.ready = true;
}

function onTile(s) { if (s === 'error') toast('Çevredeki sokaklar indirilemedi, birazdan tekrar denenecek.'); }

function button(txt, cls, fn) { const b = document.createElement('button'); b.type = 'button'; b.textContent = txt; b.className = cls; b.onclick = () => { sound.start(); fn(); }; return b; }
function drawPlaces() {
  const list = [button('Konumum', 'me', locate)];
  try { const s = JSON.parse(store.get('son')); if (s && isFinite(s.lat) && !PLACES.some(p => p.name === s.name)) list.push(button(s.name, '', () => go(s))); } catch { /* bozuk kayıt */ }
  PLACES.forEach(p => list.push(button(p.name, '', () => go(p))));
  list.push(button(DEMO.name, '', () => go(DEMO)));
  $('places').replaceChildren(...list);
}
function locate() {
  if (!navigator.geolocation) return toast('Bu tarayıcı konum vermiyor. Mahallenin adını yaz.');
  toast('Konumun alınıyor');
  navigator.geolocation.getCurrentPosition(p => go({ name: 'Bulunduğun yer', detail: '', lat: p.coords.latitude, lon: p.coords.longitude }),
    () => toast('Konum alınamadı. Mahallenin adını yaz.'), { enableHighAccuracy: true, timeout: 12000 });
}
$('search').onsubmit = async e => {
  e.preventDefault(); sound.start();
  const q = $('q').value.trim(), box = $('results'), say = s => { const p = document.createElement('p'); p.textContent = s; box.replaceChildren(p); };
  if (!q) return $('q').focus();
  say('Aranıyor');
  try {
    const l = await searchPlace(q);
    if (!l.length) return say('Bulunamadı. İlçe ya da şehir adını da ekle: "Çekirge, Bursa" gibi.');
    box.replaceChildren(...l.map(p => { const b = button('', '', () => go(p)), n = document.createElement('b'), d = document.createElement('span'); n.textContent = p.name; d.textContent = p.detail; b.append(n, d); return b; }));
  } catch { say('Arama servisine ulaşılamadı. Bağlantını kontrol edip tekrar dene.'); }
};
$('cancel').onclick = () => menu();

const pick = c => { car.paint.color.set(c); store.set('renk', c); document.querySelectorAll('#paints button').forEach(b => b.setAttribute('aria-pressed', b.dataset.c === c)); };
const COLORS = [['#f4f4f1', 'Beyaz'], ['#9c1f24', 'Kırmızı'], ['#1f4478', 'Lacivert'], ['#e0a91b', 'Taksi sarısı'], ['#5d6f4c', 'Haki'], ['#26292c', 'Siyah']];
$('paints').append(...COLORS.map(([c, n]) => { const b = button('', '', () => pick(c)), i = document.createElement('i'); b.dataset.c = c; b.setAttribute('aria-label', n); i.style.setProperty('--c', c); b.append(i); return b; }));
pick(COLORS.some(c => c[0] === store.get('renk')) ? store.get('renk') : COLORS[0][0]);

// ---------- kumanda
const DO = {
  cam() { st.cam = (st.cam + 1) % CAMS.length; }, light() { st.light = !st.light; }, night() { setNight(!st.night); }, sound() { sound.toggle(); }, exit: menu,
  hand() { inp.hand = !inp.hand; }, sigL() { st.sig = st.sig === 'L' ? '' : 'L'; }, sigR() { st.sig = st.sig === 'R' ? '' : 'R'; },
  zin() { big.k = Math.min(6, big.k * 1.5); drawBig(); }, zout() { big.k = Math.max(.25, big.k / 1.5); drawBig(); }, mapx() { closeMap(); },
};
document.querySelectorAll('[data-do]').forEach(b => b.addEventListener('click', () => { sound.start(); DO[b.dataset.do](); paintTools(); }));
document.querySelectorAll('[data-hold]').forEach(b => {
  const k = b.dataset.hold, set = v => { inp[k] = v; b.classList.toggle('down', v); };
  b.addEventListener('pointerdown', e => { e.preventDefault(); sound.start(); b.setPointerCapture?.(e.pointerId); set(true); if (k === 'gas' && inp.hand) { inp.hand = false; paintTools(); } });
  for (const t of ['pointerup', 'pointercancel', 'lostpointercapture']) b.addEventListener(t, () => set(false));
  b.addEventListener('contextmenu', e => e.preventDefault());
});
const HOLD = { ArrowUp: 'gas', KeyW: 'gas', ArrowDown: 'brake', KeyS: 'brake', ArrowLeft: 'left', KeyA: 'left', ArrowRight: 'right', KeyD: 'right', Space: 'drift', KeyH: 'horn' };
const TAP = { KeyC: 'cam', KeyL: 'light', KeyN: 'night', KeyM: 'sound', KeyP: 'hand', KeyQ: 'sigL', KeyE: 'sigR', Escape: 'exit' };
addEventListener('keydown', e => {
  if (e.code === 'Escape' && !$('map').hidden) return closeMap();
  if (st.mode !== 'drive' || e.ctrlKey || e.metaKey || !$('map').hidden) return;
  if (HOLD[e.code]) { e.preventDefault(); inp[HOLD[e.code]] = true; if (HOLD[e.code] === 'gas' && inp.hand) { inp.hand = false; paintTools(); } }
  else if (TAP[e.code] && !e.repeat) { DO[TAP[e.code]](); paintTools(); }
});
addEventListener('keyup', e => { if (HOLD[e.code]) inp[HOLD[e.code]] = false; });
const release = () => { for (const k of ['gas', 'brake', 'left', 'right', 'horn', 'drift']) inp[k] = false; document.querySelectorAll('.down').forEach(b => b.classList.remove('down')); };
addEventListener('blur', release);
document.addEventListener('visibilitychange', () => { if (document.hidden) { release(); sound.idle(); } });

// ---------- haritalar
function drawMap(g, w, h, cx, cz, k, rot) {
  g.setTransform(1, 0, 0, 1, 0, 0); g.fillStyle = '#e4e1da'; g.fillRect(0, 0, w, h);
  g.translate(w / 2, h / 2); g.rotate(rot); g.scale(k, k); g.translate(-cx, -cz); g.lineJoin = g.lineCap = 'round';
  const P = [...world.tiles.values()].filter(t => t.path).map(t => t.path), m = 1 / k;
  const fill = (key, c) => { g.fillStyle = c; P.forEach(p => g.fill(p[key], 'evenodd')); };
  const line = (key, c, lw) => { g.strokeStyle = c; g.lineWidth = lw; P.forEach(p => g.stroke(p[key])); };
  fill('green', '#b9d29a'); fill('water', '#9cc7e0'); fill('house', '#c9c1b4');
  line('walk', '#f3efe6', Math.max(2, 1.5 * m)); line('minor', '#ffffff', Math.max(6, 3 * m)); line('major', '#ffc71f', Math.max(9, 5 * m));
  g.save(); g.translate(car.x, car.z); g.rotate(Math.PI - car.a); g.scale(m, m);
  g.beginPath(); g.moveTo(0, -17); g.lineTo(12, 13); g.lineTo(0, 7); g.lineTo(-12, 13); g.closePath(); g.fillStyle = '#d3202a'; g.strokeStyle = '#fff'; g.lineWidth = 3; g.stroke(); g.fill(); g.restore();
}
const mini = $('minimap').getContext('2d'), big = { x: 0, z: 0, k: 1 };
function drawBig() { const c = $('bigmap'), d = Math.min(2, devicePixelRatio); c.width = c.clientWidth * d; c.height = c.clientHeight * d; drawMap(c.getContext('2d'), c.width, c.height, big.x, big.z, big.k * d, 0); }
$('mini').onclick = () => { release(); $('map').hidden = false; st.mode = 'map'; sound.idle(); Object.assign(big, { x: car.x, z: car.z, k: Math.max(.6, innerWidth / 900) }); drawBig(); };
function closeMap() { $('map').hidden = true; st.mode = 'drive'; }
let drag = null;
$('bigmap').onpointerdown = e => { drag = { x: e.clientX, y: e.clientY, bx: big.x, bz: big.z, far: false }; $('bigmap').setPointerCapture?.(e.pointerId); };
$('bigmap').onpointermove = e => { if (!drag) return; const dx = e.clientX - drag.x, dy = e.clientY - drag.y; if (Math.hypot(dx, dy) > 8) drag.far = true; if (drag.far) { big.x = drag.bx - dx / big.k; big.z = drag.bz - dy / big.k; drawBig(); } };
$('bigmap').onpointerup = e => {
  if (drag && !drag.far) { const x = big.x + (e.clientX - innerWidth / 2) / big.k, z = big.z + (e.clientY - innerHeight / 2) / big.k; const n = world.nearestRoad(x, z, 60, r => !r.walk); if (n) { spawn(n.px, n.pz); closeMap(); } else toast('Orada yol yok, bir sokağa dokun.'); }
  drag = null;
};
$('bigmap').onpointercancel = () => { drag = null; };
$('bigmap').addEventListener('wheel', e => { e.preventDefault(); DO[e.deltaY < 0 ? 'zin' : 'zout'](); }, { passive: false });

function names() {
  const n = world.nearestRoad(car.x, car.z, 14, r => r.name && !r.walk);
  const s = n ? n.road.name : 'İsimsiz yol'; if ($('street').textContent !== s) $('street').textContent = s;
}

// ---------- kamera
function wallCut(x0, z0, x1, z1) { // arabadan kameraya giden çizgiyi kesen ilk duvar
  let best = 1; const mx = (x0 + x1) / 2, mz = (z0 + z1) / 2, r = Math.hypot(x1 - x0, z1 - z0) / 2 + 1, dx = x1 - x0, dz = z1 - z0;
  for (const s of world.walls.near(mx, mz, r)) {
    const ex = s.bx - s.ax, ez = s.bz - s.az, den = dx * ez - dz * ex; if (Math.abs(den) < 1e-9) continue;
    const t = ((s.ax - x0) * ez - (s.az - z0) * ex) / den, u = ((s.ax - x0) * dz - (s.az - z0) * dx) / den;
    if (t > 0 && t < best && u >= 0 && u <= 1) best = t;
  }
  return best;
}
function moveCamera(dt) {
  if (st.mode === 'menu' || (st.mode === 'load')) {
    const wide = innerWidth >= 700, a = car.a + .62 + Math.sin(st.t * .12) * .12;
    camera.position.set(car.x + Math.sin(a) * 7.4, 1.75, car.z + Math.cos(a) * 7.4);
    camera.lookAt(car.x, 1.2, car.z);
    // Arabayı menünün boş bıraktığı alana ortala
    const w = innerWidth, h = innerHeight, mw = $('menu').offsetWidth, mh = $('menu').offsetHeight;
    if (st.mode === 'menu') wide ? camera.setViewOffset(w, h, -mw / 2, 0, w, h) : camera.setViewOffset(w, h, 0, Math.min(mh, h * .75) / 2, w, h);
    return;
  }
  if (camera.view?.enabled) camera.clearViewOffset();
  const c = CAMS[st.cam], fx = Math.sin(car.a), fz = Math.cos(car.a);
  if (c.hood) { camera.position.set(car.x + fx * .35, 1.32, car.z + fz * .35); camera.lookAt(car.x + fx * 20, .9, car.z + fz * 20); camA = car.a; }
  else {
    let d = car.a - camA; d = Math.atan2(Math.sin(d), Math.cos(d)); camA += d * Math.min(1, dt * 4.2);
    const dist = c.d + Math.abs(car.speed) * .05, bx = car.x - Math.sin(camA) * dist, bz = car.z - Math.cos(camA) * dist;
    const k = c.h > 20 ? 1 : Math.max(.3, wallCut(car.x, car.z, bx, bz) - .06);
    camera.position.set(car.x + (bx - car.x) * k, c.h + (1 - k) * 1.4, car.z + (bz - car.z) * k);
    camera.lookAt(car.x + Math.sin(camA) * 3, c.look, car.z + Math.cos(camA) * 3);
  }
  const fov = (innerWidth < innerHeight ? 68 : 58) + Math.min(12, Math.abs(car.speed) * .35);
  if (Math.abs(fov - camera.fov) > .1) { camera.fov = fov; camera.updateProjectionMatrix(); }
}

function resize() { renderer.setSize(innerWidth, innerHeight, false); camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); if (!$('map').hidden) drawBig(); }
addEventListener('resize', resize); resize();

// ---------- döngü
let last = performance.now(), slow = 0, tick = 0;
function tickGame(dt) {
  st.t += dt; tick += dt;
  if (st.mode === 'drive' && st.ready) {
    car.step(dt, inp, world, traffic.cars);
    traffic.update(dt, car, inp.horn);
    sound.update(car, inp);
    const blink = st.t % .8 < .4;
    car.lights({ stop: inp.brake || inp.hand, head: st.light, left: blink && st.sig === 'L', right: blink && st.sig === 'R', night: st.night });
    if (tick > .1) {
      tick = 0; names(); $('kmh').textContent = Math.round(Math.abs(car.speed) * 3.6);
      world.update(car.x, car.z, onTile); drawMap(mini, 260, 260, car.x, car.z, 1.1, car.a - Math.PI);
    }
  } else if (st.mode === 'menu' && st.ready) { car.lights({ night: false }); car.pose(0); }
  moveCamera(dt);
  // Gölge kamerası arabayla gider; titremesin diye 2 m adımla oynar.
  const sx = Math.round((car.x + Math.sin(camA) * 26) / 2) * 2, sz = Math.round((car.z + Math.cos(camA) * 26) / 2) * 2;
  sun.target.position.set(sx, 0, sz); sun.position.set(sx + 58, 96, sz + 46); base.position.set(sx, 0, sz);
}
renderer.setAnimationLoop(now => {
  const raw = (now - last) / 1000, dt = Math.min(.05, raw); last = now;
  if (st.mode === 'map' || st.mode === 'load') return;
  tickGame(dt);
  renderer.render(scene, camera);
  // Telefon zorlanıyorsa çözünürlüğü kademeli düşür.
  if (st.mode === 'drive' && raw < .3) { slow = raw > .03 ? slow + 1 : Math.max(0, slow - 1); if (slow > 90 && ratio > .9) { slow = 0; ratio *= .82; renderer.setPixelRatio(ratio); resize(); } }
});

window.mahalle = { car, world, traffic, st, inp, go, tickGame, renderer, TILE }; // testler için
setNight(false); menu();
