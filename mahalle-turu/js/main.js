import * as THREE from 'three';
import { World, walk } from './world.js';
import { Car } from './car.js';
import { Traffic } from './traffic.js';
import { Sound } from './sound.js';
import { Live } from './live.js';
import { Projection, snapOrigin, fetchOverpass, searchPlace, tileBox, TILE } from './geo.js';
import { DEMO, demoData } from './demo.js';
import { sky } from './textures.js';
import { TrMap } from './trmap.js';
import { nearest, yerler } from './yerler.js';
import { Yakit, gelir } from './yakit.js';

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
let place = null;
async function loadTile(proj, i, j) {
  if (place.demo) return i || j ? { elements: [] } : demoData(proj);
  return fetchOverpass(tileBox(proj, i, j));
}
const world = new World(scene, loadTile), car = new Car(scene, world.terrain), traffic = new Traffic(scene, world), sound = new Sound(), yakit = new Yakit();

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
// Noktanın çevresindeki doğma yerleri, yakından uzağa. Canlıda sunucu boş olan ilkini verir.
function spots(x, z, r = 260, from = 0) {
  const seen = new Set(), l = [];
  for (const s of world.roads.near(x, z, r)) if (!s.road.walk && !seen.has(s.road)) {
    seen.add(s.road);
    const len = s.road.pts.slice(1).reduce((t, p, i) => t + Math.hypot(p[0] - s.road.pts[i][0], p[1] - s.road.pts[i][1]), 0);
    const o = s.road.oneway ? 0 : s.road.width * .22, cost = s.road.kind === 'service' ? 120 : 0;
    walk(s.road.pts, 16, Math.min(8, len / 2), (px, pz, ux, uz) => { const d = Math.hypot(px - x, pz - z); if (d < r && d >= from) l.push({ x: px - uz * o, z: pz + ux * o, a: Math.atan2(ux, uz), d: d + cost }); });
  }
  return l.sort((a, b) => a.d - b.d).slice(0, 40);
}
function put(s) { car.place(s.x, s.z, s.a); camA = s.a; }
function spawn(x, z) {
  const n = world.nearestRoad(x, z, 60, r => !r.walk); if (!n) return false;
  const s = n.seg, l = Math.hypot(s.bx - s.ax, s.bz - s.az), ux = (s.bx - s.ax) / l, uz = (s.bz - s.az) / l, o = n.road.oneway ? 0 : n.road.width * .22;
  put({ x: n.px - uz * o, z: n.pz + ux * o, a: Math.atan2(ux, uz) }); return true;
}

const demoProj = () => Object.assign(new Projection(DEMO.lat, DEMO.lon), { flat: true });
let trip = 0, areaName = '', online = 0;
function showArea() { $('area').textContent = areaName + (online > 1 ? ` · ${online} kişi` : ''); }
const live = new Live(scene, world, n => { if (n !== online) { online = n; showArea(); } });
async function go(p) {
  const mine = ++trip;
  place = p; st.ready = false; st.mode = 'load';
  $('results').replaceChildren(); document.activeElement?.blur();
  $('loadName').textContent = p.name; $('loadText').textContent = 'Sokaklar ve binalar indiriliyor. Kalabalık semtlerde yarım dakika sürebilir.'; $('load').hidden = false;
  const proj = p.demo ? demoProj() : snapOrigin(p.lat, p.lon), [x, z] = proj.xz(p.lat, p.lon);
  world.reset(proj); traffic.clear(); live.leave();
  let t;
  try {
    const i = Math.round(x / TILE), j = Math.round(z / TILE);
    await world.request(i, j); t = world.tiles.get(world.key(i, j));
    if (mine !== trip) return;
    // Gerçek konumdan başlayan oyuncu, evinin önünde değil biraz ötede doğar.
    let l = spots(x, z, 260, p.gps ? 120 : 0); if (!l.length) l = spots(x, z, 600, p.gps ? 120 : 0);
    if (!l.length) throw new Error('yol yok');
    const k = p.demo ? 0 : await live.join(proj, '#' + car.paint.color.getHexString(), l);
    if (mine !== trip) return;
    put(l[k] || l[0]);
  } catch (e) {
    if (mine !== trip) return;
    console.warn(e);
    menu();
    toast(e.message === 'yol yok' ? 'Burada araba yolu bulunamadı. Yakındaki bir sokağı dene.' : 'Harita indirilemedi. Bağlantını kontrol edip tekrar dene.', 6000);
    return;
  }
  if (!p.demo && !p.gps) store.set('son', JSON.stringify({ name: p.name, detail: p.detail, lat: p.lat, lon: p.lon }));
  areaName = p.name; showArea();
  Object.assign(inp, { hand: false }); st.sig = '';
  $('street').textContent = '';
  $('load').hidden = true; document.body.classList.remove('menu');
  st.mode = 'drive'; st.ready = true; paintTools(); names();
  if (!p.demo && t && t.guess > t.real * .25) toast('Bu mahallenin haritasında binalar eksik. Boşluklar tahminî binalarla dolduruldu.', 6500);
}
function menu() {
  ++trip; st.mode = 'menu'; document.body.classList.add('menu'); $('load').hidden = true; $('map').hidden = true; $('fuelbox').hidden = true; sound.idle();
  place = null; world.reset(null); traffic.clear(); live.leave(); yakit.save(); st.ready = true; tr.draw();
}

// ---------- yer seçimi
let chosen = null;
function choose(p, zoom) {
  chosen = p; $('cName').textContent = p.name; $('cDetail').textContent = p.detail || ''; $('results').replaceChildren();
  if (zoom) tr.go(p.lat, p.lon, zoom); else tr.draw();
}
const tr = new TrMap($('tr'), () => { const m = $('menu').getBoundingClientRect(), wide = innerWidth >= 700; return wide ? { x: m.width, y: 0, w: innerWidth - m.width, h: innerHeight } : { x: 0, y: 0, w: innerWidth, h: Math.max(160, m.top) }; }, p => choose(p));
tr.ready.catch(() => toast('Türkiye haritası yüklenemedi. Sayfayı yenile.'));
$('start').onclick = () => { sound.start(); if (chosen) go(chosen); };

function onTile(s) { if (s === 'error') toast('Çevredeki sokaklar indirilemedi, birazdan tekrar denenecek.'); }

function button(txt, cls, fn) { const b = document.createElement('button'); b.type = 'button'; b.textContent = txt; b.className = cls; b.onclick = () => { sound.start(); fn(); }; return b; }
$('me').onclick = () => { sound.start(); locate(); };
$('demo').onclick = () => { sound.start(); go(DEMO); };
function locate() {
  if (!navigator.geolocation) return toast('Bu tarayıcı konum vermiyor. Mahallenin adını yaz.');
  toast('Konumun alınıyor');
  navigator.geolocation.getCurrentPosition(async p => { const { latitude: lat, longitude: lon } = p.coords, n = nearest(await yerler().catch(() => []), lat, lon, 1, 3); choose({ name: n?.name || 'Bulunduğun yer', detail: n?.detail || '', gps: true, lat, lon }, 9000); },
    () => toast('Konum alınamadı. Mahallenin adını yaz.'), { enableHighAccuracy: true, timeout: 12000 });
}
$('search').onsubmit = async e => {
  e.preventDefault(); sound.start();
  const q = $('q').value.trim(), box = $('results'), say = s => { const p = document.createElement('p'); p.textContent = s; box.replaceChildren(p); };
  if (!q) return $('q').focus();
  say('Aranıyor');
  try {
    const { exact, list } = await searchPlace(q);
    if (!list.length) return say('Bulunamadı. İlçe ya da şehir adını da ekle: "Çekirge, Bursa" gibi.');
    const zoom = p => p.lv === 0 ? 500 : p.lv === 1 ? 1100 : 9000;
    if (exact && list.length === 1) { choose(list[0], zoom(list[0])); document.activeElement.blur(); return; } // tek karşılık: doğrudan haritada göster
    if (exact) box.replaceChildren(); else say('Bu sokak haritada kayıtlı değil. İlçeyi seçip haritada yerine dokun; Google Haritalar bağlantısı da yapıştırabilirsin.');
    box.append(...list.map(p => { const b = button('', '', () => choose(p, zoom(p))), n = document.createElement('b'), d = document.createElement('span'); n.textContent = p.name; d.textContent = p.detail; b.append(n, d); return b; }));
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
  zin() { big.k = Math.min(6, big.k * 1.5); drawBig(); }, trin() { tr.zoom(1.6); tr.draw(); }, trout() { tr.zoom(.625); tr.draw(); }, zout() { big.k = Math.max(.25, big.k / 1.5); drawBig(); }, mapx() { closeMap(); },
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
function drawMap(g, w, h, cx, cz, k, rot, labels = 0) {
  g.setTransform(1, 0, 0, 1, 0, 0); g.fillStyle = '#e4e1da'; g.fillRect(0, 0, w, h);
  g.translate(w / 2, h / 2); g.rotate(rot); g.scale(k, k); g.translate(-cx, -cz); g.lineJoin = g.lineCap = 'round';
  const P = [...world.tiles.values()].filter(t => t.path).map(t => t.path), m = 1 / k;
  const fill = (key, c) => { g.fillStyle = c; P.forEach(p => g.fill(p[key], 'evenodd')); };
  const line = (key, c, lw) => { g.strokeStyle = c; g.lineWidth = lw; P.forEach(p => g.stroke(p[key])); };
  fill('green', '#b9d29a'); fill('water', '#9cc7e0'); fill('house', '#c9c1b4');
  line('walk', '#f3efe6', Math.max(2, 1.5 * m)); line('minor', '#ffffff', Math.max(6, 3 * m)); line('major', '#ffc71f', Math.max(9, 5 * m));
  if (labels) {
    g.textAlign = 'center'; g.textBaseline = 'middle'; g.font = `700 ${14 * labels / k}px Overpass, Arial, sans-serif`; const used = [], done = new Set();
    for (const t of world.tiles.values()) for (const r of t.path ? t.data.roads : []) {
      if (!r.name || r.walk || done.has(r.name)) continue;
      const i = r.pts.length >> 1, a = r.pts[i - 1] || r.pts[0], b = r.pts[i], x = (a[0] + b[0]) / 2, z = (a[1] + b[1]) / 2;
      if (used.some(u => Math.hypot(u[0] - x, (u[1] - z) * 2) < 90 * labels / k)) continue;
      used.push([x, z]); done.add(r.name); let q = Math.atan2(b[1] - a[1], b[0] - a[0]); if (Math.abs(q) > Math.PI / 2) q += Math.PI;
      g.save(); g.translate(x, z); g.rotate(q); g.lineWidth = 4 * labels / k; g.strokeStyle = '#fff'; g.fillStyle = '#101828'; g.strokeText(r.name, 0, 0); g.fillText(r.name, 0, 0); g.restore();
    }
  }
  const pins = []; // hastane, polis, okul...
  for (const t of world.tiles.values()) for (const p of t.path ? [...t.data.fuel, ...t.data.places] : []) {
    if (pins.some(q => Math.hypot(q.x - p.x, q.z - p.z) < 26 * m)) continue; pins.push(p);
    const q = labels || 1.6; g.save(); g.translate(p.x, p.z); g.scale(m * q, m * q); g.rotate(-rot);
    g.beginPath(); g.arc(0, 0, 11, 0, 7); g.fillStyle = p.color; g.fill(); g.strokeStyle = '#fff'; g.lineWidth = 2; g.stroke();
    g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillStyle = '#fff'; g.font = '700 14px Overpass, Arial, sans-serif'; g.fillText(p.letter, 0, 1);
    if (labels) { g.font = '700 13px Overpass, Arial, sans-serif'; g.lineWidth = 4; g.strokeText(p.name, 0, 21); g.fillStyle = p.color; g.fillText(p.name, 0, 21); }
    g.restore();
  }
  for (const p of live.players.values()) if (p.ready) { g.beginPath(); g.arc(p.x, p.z, 9 * m, 0, 7); g.fillStyle = '#123a8c'; g.fill(); g.strokeStyle = '#fff'; g.lineWidth = 3 * m; g.stroke(); }
  g.save(); g.translate(car.x, car.z); g.rotate(Math.PI - car.a); g.scale(m, m);
  g.beginPath(); g.moveTo(0, -17); g.lineTo(12, 13); g.lineTo(0, 7); g.lineTo(-12, 13); g.closePath(); g.fillStyle = '#d3202a'; g.strokeStyle = '#fff'; g.lineWidth = 3; g.stroke(); g.fill(); g.restore();
}
const mini = $('minimap').getContext('2d'), big = { x: 0, z: 0, k: 1 };
function drawBig() { const c = $('bigmap'), d = Math.min(2, devicePixelRatio); c.width = c.clientWidth * d; c.height = c.clientHeight * d; drawMap(c.getContext('2d'), c.width, c.height, big.x, big.z, big.k * d, 0, d); }
// Haritada gezilen yerin karolarını da indirir; kapatınca araba çevresine dönülür.
const mapLoad = () => world.update(big.x, big.z, s => { onTile(s); if (!$('map').hidden) drawBig(); });
$('mini').onclick = () => { release(); $('map').hidden = false; st.mode = 'map'; sound.idle(); Object.assign(big, { x: car.x, z: car.z, k: Math.max(.6, innerWidth / 900) }); drawBig(); };
function closeMap() {
  $('map').hidden = true; st.mode = 'drive';
  const t = world.tiles.get(world.key(Math.round(car.x / TILE), Math.round(car.z / TILE)));
  if (!t) world.update(car.x, car.z, onTile);
}
let drag = null;
$('bigmap').onpointerdown = e => { drag = { x: e.clientX, y: e.clientY, bx: big.x, bz: big.z, far: false }; $('bigmap').setPointerCapture?.(e.pointerId); };
$('bigmap').onpointermove = e => { if (!drag) return; const dx = e.clientX - drag.x, dy = e.clientY - drag.y; if (Math.hypot(dx, dy) > 8) drag.far = true; if (drag.far) { big.x = drag.bx - dx / big.k; big.z = drag.bz - dy / big.k; drawBig(); } };
$('bigmap').onpointerup = e => {
  if (drag && !drag.far) { const x = big.x + (e.clientX - innerWidth / 2) / big.k, z = big.z + (e.clientY - innerHeight / 2) / big.k; const n = world.nearestRoad(x, z, 60, r => !r.walk); if (n) { spawn(n.px, n.pz); closeMap(); } else toast('Orada yol yok, bir sokağa dokun.'); }
  else if (drag && !place.demo) mapLoad();
  drag = null;
};
$('bigmap').onpointercancel = () => { drag = null; };
$('bigmap').addEventListener('wheel', e => { e.preventDefault(); DO[e.deltaY < 0 ? 'zin' : 'zout'](); }, { passive: false });

function names() {
  const n = world.nearestRoad(car.x, car.z, 14, r => r.name && !r.walk);
  const s = n ? n.road.name : 'İsimsiz yol'; if ($('street').textContent !== s) $('street').textContent = s;
}

// ---------- yakıt
let fuelT = 0;
function fuel(dt) {
  const n = world.nearestFuel(car.x, car.z), at = n && n.d < 14;
  if (at && Math.abs(car.speed) < 1.5 && yakit.v < 1) { yakit.fill(dt * .22); if (yakit.v === 1) toast('Depo doldu. İyi yolculuklar!'); }
  if ((fuelT += dt) < .25) return; fuelT = 0; world.lod(car.x, car.z);
  const low = yakit.v < .2 && !gelir.abone(); $('fuel').style.setProperty('--v', yakit.v); $('fuel').classList.toggle('low', low); $('fuel').setAttribute('aria-valuenow', Math.round(yakit.v * 100));
  $('fuelT').textContent = gelir.abone() ? 'Sınırsız' : at && yakit.v < 1 ? (Math.abs(car.speed) < 1.5 ? 'Doluyor' : 'Dur, dolsun') : low && n ? `İstasyon ${n.d < 1000 ? Math.round(n.d / 10) * 10 + ' m' : (n.d / 1000).toFixed(1) + ' km'}` : 'Yakıt';
  $('ad').hidden = !gelir.reklam; if (yakit.bitti && Math.abs(car.speed) < .5 && $('fuelbox').hidden && !at) { release(); $('fuelbox').hidden = false; }
}
$('tow').onclick = () => {
  const n = world.nearestFuel(car.x, car.z); $('fuelbox').hidden = true;
  if (n) spawn(n.f.px, n.f.pz); else { yakit.fill(.25); toast('Yakında istasyon yok, çekici bir bidon yakıt bıraktı.'); }
};
$('ad').onclick = async () => { const ok = await gelir.reklam?.().catch(() => false); if (ok) { yakit.fill(1); $('fuelbox').hidden = true; } else toast('Reklam tamamlanmadı, depo dolmadı.'); };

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
  const Y = (x, z) => world.terrain.y(x, z), y0 = Y(car.x, car.z);
  const [gx, gz] = world.terrain.slope(car.x, car.z), grade = gx * Math.sin(car.a) + gz * Math.cos(car.a);
  const c = CAMS[st.cam], fx = Math.sin(car.a), fz = Math.cos(car.a);
  if (c.hood) { camera.position.set(car.x + fx * .35, y0 + 1.37, car.z + fz * .35); camera.lookAt(car.x + fx * 20, y0 + .9 + 20 * grade, car.z + fz * 20); camA = car.a; }
  else {
    let d = car.a - camA; d = Math.atan2(Math.sin(d), Math.cos(d)); camA += d * Math.min(1, dt * 4.2);
    const dist = c.d + Math.abs(car.speed) * .05, bx = car.x - Math.sin(camA) * dist, bz = car.z - Math.cos(camA) * dist;
    const k = c.h > 20 ? 1 : Math.max(.3, wallCut(car.x, car.z, bx, bz) - .06);
    const px = car.x + (bx - car.x) * k, pz = car.z + (bz - car.z) * k;
    camera.position.set(px, Math.max(y0 - grade * dist * k * .8 + c.h + (1 - k) * 1.4, Y(px, pz) + 1.2), pz);
    camera.lookAt(car.x + Math.sin(camA) * 3, y0 + c.look + grade * 2.4, car.z + Math.cos(camA) * 3);
  }
  const fov = (innerWidth < innerHeight ? 68 : 58) + Math.min(12, Math.abs(car.speed) * .35);
  if (Math.abs(fov - camera.fov) > .1) { camera.fov = fov; camera.updateProjectionMatrix(); }
}

function resize() { renderer.setSize(innerWidth, innerHeight, false); camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); if (!$('map').hidden) drawBig(); tr.draw(); }
addEventListener('resize', resize); resize();

// ---------- döngü
let last = performance.now(), slow = 0, tick = 0;
function tickGame(dt) {
  st.t += dt; tick += dt;
  if (st.mode === 'drive' && st.ready) {
    car.empty = yakit.bitti; const was = [car.x, car.z];
    car.step(dt, inp, world, traffic.cars); yakit.use(Math.hypot(car.x - was[0], car.z - was[1])); fuel(dt);
    traffic.update(dt, car, inp.horn); live.update(dt, car, 0);
    sound.update(car, inp);
    const blink = st.t % .8 < .4;
    car.lights({ stop: inp.brake || inp.hand, head: st.light, left: blink && st.sig === 'L', right: blink && st.sig === 'R', night: st.night });
    if (tick > .1) {
      tick = 0; names(); $('kmh').textContent = Math.round(Math.abs(car.speed) * 3.6);
      world.update(car.x, car.z, onTile); drawMap(mini, 260, 260, car.x, car.z, 1.1, car.a - Math.PI);
    }
  }
  moveCamera(dt);
  // Gölge kamerası arabayla gider; titremesin diye 2 m adımla oynar.
  const sx = Math.round((car.x + Math.sin(camA) * 26) / 2) * 2, sz = Math.round((car.z + Math.cos(camA) * 26) / 2) * 2;
  const sy = Math.round(world.terrain.y(sx, sz));
  sun.target.position.set(sx, sy, sz); sun.position.set(sx + 58, sy + 96, sz + 46); world.terrain.follow(car.x, car.z);
}
renderer.setAnimationLoop(now => {
  const raw = (now - last) / 1000, dt = Math.min(.05, raw); last = now;
  if (st.mode === 'map') { live.update(Math.min(.2, raw), car, 0); return; }
  if (st.mode === 'load' || st.mode === 'menu') return;
  tickGame(dt);
  renderer.render(scene, camera);
  // Telefon zorlanıyorsa çözünürlüğü kademeli düşür.
  if (st.mode === 'drive' && raw < .3) { slow = raw > .03 ? slow + 1 : Math.max(0, slow - 1); if (slow > 90 && ratio > .9) { slow = 0; ratio *= .82; renderer.setPixelRatio(ratio); resize(); } }
});

window.mahalle = { tr, choose, yakit, gelir, camera, scene, render: () => renderer.render(scene, camera), live, drawBig, big, car, world, traffic, st, inp, go, tickGame, renderer, TILE }; // testler için
setNight(false); menu();
{ let p = { name: 'Ünye', detail: 'Ordu', lat: 41.1262, lon: 37.2854 }, k = 260; try { const s = JSON.parse(store.get('son')); if (s && isFinite(s.lat) && isFinite(s.lon)) { p = s; k = 2500; } } catch { /* bozuk kayıt */ } choose(p, k); }
