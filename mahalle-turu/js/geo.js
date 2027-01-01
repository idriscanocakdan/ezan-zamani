// Harita verisi: yer arama (Nominatim), indirme (Overpass) ve OSM -> oyun nesneleri.
import { BASE } from './config.js';
import { yerler, findLocal } from './yerler.js';

export const TILE = 600; // karo kenarı, metre

export class Projection {
  constructor(lat, lon) {
    this.lat = lat; this.lon = lon;
    this.kz = 110574;
    this.kx = 111320 * Math.cos(lat * Math.PI / 180);
  }
  xz(lat, lon) { return [(lon - this.lon) * this.kx, -(lat - this.lat) * this.kz]; }
  latlon(x, z) { return [this.lat - z / this.kz, this.lon + x / this.kx]; }
}

// Herkes aynı 0,1 derecelik köşeyi başlangıç alır: karolar ve tahminî binalar tüm oyuncularda aynı yere düşer.
export const snapOrigin = (lat, lon) => new Projection(Math.round(lat * 10) / 10, Math.round(lon * 10) / 10);

const api = async (path, ms) => {
  if (!BASE) throw new Error('sunucu yok');
  const r = await fetch(BASE + path, { signal: AbortSignal.timeout(ms) });
  if (!r.ok) throw new Error('sunucu ' + r.status);
  return r.json();
};

async function geocode(q) {
  const e = encodeURIComponent(q);
  const l = await api('/api/ara?q=' + e, 15000).catch(async () => {
    const r = await fetch('https://nominatim.openstreetmap.org/search?format=jsonv2&limit=6&accept-language=tr&q=' + e, { signal: AbortSignal.timeout(12000) });
    if (!r.ok) throw new Error('arama ' + r.status);
    return r.json();
  });
  return l.map(p => {
    const parts = p.display_name.split(', ');
    return { name: p.name || parts[0], detail: parts.slice(1).filter(s => !/^\d+$|Bölgesi|^Türkiye$/.test(s)).slice(-3).join(', '), lat: +p.lat, lon: +p.lon, type: p.type };
  });
}

// "41.12, 37.28" ya da içinde @41.12,37.28 geçen uzun Google Haritalar bağlantısı.
export function parseCoords(q) {
  const m = q.match(/!3d(-?\d+\.\d+)!4d(-?\d+\.\d+)/) || q.match(/@(-?\d+\.\d+),(-?\d+\.\d+)/) || q.match(/^\s*(-?\d+\.\d+)[\s,]+(-?\d+\.\d+)\s*$/);
  return m && Math.abs(m[1]) < 75 && Math.abs(m[2]) <= 180 ? { lat: +m[1], lon: +m[2] } : null;
}

const GENERIC = /(^|\s)(sokağı|sokak|sok|sk|caddesi|cadde|cad|cd|mahallesi|mahalle|mah|mh|bulvarı|bulvar|ilçesi|no|\d+)\.?(?=\s|$)/g;
export function searchSteps(q) {
  const s = q.toLocaleLowerCase('tr').replace(/[,;/]+/g, ' ').replace(/\s+/g, ' ').trim(), core = s.replace(GENERIC, ' ').replace(/\s+/g, ' ').trim();
  return { full: [...new Set([q.trim(), s, core])].filter(Boolean), street: /(^|\s)(sokağı|sokak|sok|sk|caddesi|cadde|cad|cd|bulvarı|bulvar)\.?(?=\s|$)/.test(s), words: [...new Set(core.split(' '))].filter(w => w.length > 2).slice(0, 4) };
}

// Ad haritada yoksa boş dönmek yerine yazılanın içindeki ilçe/şehri bulur: {exact:false}
export async function searchPlace(q) {
  const c = parseCoords(q);
  if (c) return { exact: true, list: [{ name: 'Seçtiğin nokta', detail: `${c.lat.toFixed(5)}, ${c.lon.toFixed(5)}`, ...c }] };
  const { full, words, street } = searchSteps(q), all = await yerler().catch(() => []), loc = findLocal(all, words);
  // "Ünye Atatürk Caddesi": ilçe listeden, sokak o ilçenin yollarından bulunur.
  const area = loc.rest.length || street ? loc.rest.length ? loc.list[0] : findLocal(all, words.slice(0, 1)).list[0] || loc.list[0] : null;
  if (area && words.length > 1) {
    const rest = loc.rest.length ? loc.rest.join(' ') : words.filter(w => !findLocal([{ ...area, p: area.name.toLocaleLowerCase('tr'), u: '' }], [w]).list.length).join(' ');
    const l = rest ? await api(`/api/sokak?q=${encodeURIComponent(rest)}&lat=${area.lat}&lon=${area.lon}`, 20000).catch(() => []) : [];
    if (l.length) return { exact: true, list: l.map(s => ({ ...s, detail: [area.name, area.detail].filter(Boolean).join(', ') })) };
  }
  if (loc.list.length) return { exact: !loc.rest.length, list: loc.list };
  for (const s of full) { const l = await geocode(s); if (l.length) return { exact: true, list: l }; }
  const list = [];
  if (words.length > 1) for (const w of words) for (const p of (await geocode(w)).filter(p => /^(administrative|city|town|village|suburb|neighbourhood|quarter)$/.test(p.type)).slice(0, 2)) list.push(p);
  return { exact: false, list };
}

export function tileBox(proj, i, j) {
  const h = TILE / 2;
  const [n, w] = proj.latlon(i * TILE - h, j * TILE - h);
  const [s, e] = proj.latlon(i * TILE + h, j * TILE + h);
  return [s, w, n, e].map(v => v.toFixed(6));
}

export function buildQuery(box) {
  const b = `(${box.join(',')})`;
  return `[out:json][timeout:40];(way[highway]${b};way[building]${b};relation[building][type=multipolygon]${b};` +
    `way[leisure~"^(park|garden|pitch|playground)$"]${b};way[landuse~"^(grass|forest|cemetery|meadow|recreation_ground)$"]${b};` +
    `way[amenity~"^(parking|school|university|college|hospital|marketplace|fuel|bus_station)$"]${b};way[landuse~"^(industrial|military|railway|construction|brownfield|farmland|orchard)$"]${b};` +
    `way[natural~"^(water|wood|scrub|beach)$"]${b};way[historic]${b};way[railway~"^(tram|rail|light_rail)$"]${b};` +
    `node[natural=tree]${b};node[highway=crossing]${b};node[shop]${b};` +
    `nwr[amenity~"^(cafe|restaurant|fast_food|pharmacy|bank|hospital|clinic|police|school|kindergarten|university|college|fire_station|townhall|library|post_office|fuel)$"]${b};);out geom;`;
}

const SERVERS = [
  'https://overpass-api.de/api/interpreter',
  'https://overpass.kumi.systems/api/interpreter',
  'https://overpass.private.coffee/api/interpreter',
];
let server = 0;

export async function fetchOverpass(box) {
  const query = buildQuery(box);
  const key = 'https://karo.local/v6/' + box.join('_');
  let cache = null;
  try { cache = await caches.open('mahalle-turu'); } catch { /* önbellek yok */ }
  const hit = await cache?.match(key).catch(() => null);
  if (hit) return hit.json();
  try {
    const json = await api('/api/karo?kutu=' + box.join(','), 80000);
    cache?.put(key, new Response(JSON.stringify(json))).catch(() => {});
    return json;
  } catch { /* sunucu yok ya da yoğun: doğrudan dene */ }
  let err;
  for (let k = 0; k < SERVERS.length; k++) {
    try {
      const r = await fetch(SERVERS[server], {
        method: 'POST', body: new URLSearchParams({ data: query }), signal: AbortSignal.timeout(25000),
      });
      if (!r.ok) throw new Error('harita ' + r.status);
      const json = await r.json();
      // Overpass zaman aşımını 200 ile, "remark" alanında bildirir: eksik veriyi saklama.
      if (json.remark && /error|timed out/i.test(json.remark)) throw new Error(json.remark);
      cache?.put(key, new Response(JSON.stringify(json))).catch(() => {});
      return json;
    } catch (e) { err = e; server = (server + 1) % SERVERS.length; }
  }
  throw err;
}

const WIDTH = {
  motorway: 12, trunk: 11, primary: 10.5, secondary: 9.5, tertiary: 8.5, unclassified: 7, residential: 7,
  living_street: 6, service: 4.5, motorway_link: 6, trunk_link: 6, primary_link: 6, secondary_link: 6,
  tertiary_link: 6, road: 7, busway: 7,
  pedestrian: 5, footway: 2, path: 1.6, cycleway: 2, steps: 2, track: 3,
};
// Tabelalarda işletme adı ve logo kullanılmaz: telif/marka sorunu olmasın diye yalnızca türü yazar.
export const PLACE = Object.fromEntries([
  ['hospital', 'Hastane', 'H', '#b3261e'], ['clinic', 'Sağlık Merkezi', 'S', '#b3261e'], ['police', 'Polis', 'P', '#17407f'], ['fire_station', 'İtfaiye', 'İ', '#b3261e'],
  ['school', 'Okul', 'O', '#a85f00'], ['kindergarten', 'Anaokulu', 'A', '#a85f00'], ['university', 'Üniversite', 'Ü', '#5b2a6e'], ['college', 'Yüksekokul', 'Y', '#5b2a6e'],
  ['townhall', 'Belediye', 'B', '#1f5c3d'], ['library', 'Kütüphane', 'K', '#1f5c3d'], ['post_office', 'Postane', 'M', '#1f5c3d'],
].map(([k, name, letter, color]) => [k, { name, letter, color }]));
const SHOP = {
  supermarket: 'Market', convenience: 'Bakkal', bakery: 'Fırın', butcher: 'Kasap', greengrocer: 'Manav', clothes: 'Giyim', shoes: 'Ayakkabı', hairdresser: 'Kuaför', beauty: 'Güzellik Salonu',
  jewelry: 'Kuyumcu', optician: 'Gözlükçü', florist: 'Çiçekçi', books: 'Kitapçı', stationery: 'Kırtasiye', hardware: 'Hırdavat', doityourself: 'Yapı Market', furniture: 'Mobilya', electronics: 'Elektronik',
  mobile_phone: 'Telefoncu', computer: 'Bilgisayar', car_repair: 'Oto Tamir', car: 'Oto Galeri', tailor: 'Terzi', confectionery: 'Tatlıcı', pastry: 'Pastane', toys: 'Oyuncakçı', mall: 'Çarşı', laundry: 'Çamaşırhane',
  kiosk: 'Büfe', tobacco: 'Büfe', cosmetics: 'Kozmetik', gift: 'Hediyelik', houseware: 'Züccaciye', pharmacy: 'Eczane', bank: 'Banka', cafe: 'Kahve', restaurant: 'Lokanta', fast_food: 'Büfe', fuel: 'Akaryakıt',
};
const WALK = new Set(['pedestrian', 'footway', 'path', 'cycleway', 'steps', 'track']);
const num = s => { const v = parseFloat(String(s ?? '').replace(',', '.')); return isFinite(v) ? v : 0; };

function roadWidth(t) {
  const w = num(t.width), l = num(t.lanes);
  if (w >= 2.5 && w < 40) return w;
  if (l >= 1 && l < 9) return Math.max(l * 3.2 + 0.8, 5);
  const d = WIDTH[t.highway];
  return t.oneway === 'yes' && d === 7 ? 6 : d;
}

function closed(pts) {
  const a = pts[0], b = pts[pts.length - 1];
  return pts.length > 3 && Math.hypot(a[0] - b[0], a[1] - b[1]) < 0.05;
}

export function area(r) {
  let s = 0;
  for (let i = 0; i < r.length; i++) { const a = r[i], b = r[(i + 1) % r.length]; s += a[0] * b[1] - b[0] * a[1]; }
  return s / 2;
}

// Tekrarlı ve doğrusal noktaları atar.
function simplify(ring) {
  let r = ring.filter((p, i) => { const q = ring[(i + 1) % ring.length]; return Math.hypot(p[0] - q[0], p[1] - q[1]) > 0.15; });
  r = r.filter((p, i) => {
    const a = r[(i + r.length - 1) % r.length], b = r[(i + 1) % r.length];
    const ux = p[0] - a[0], uz = p[1] - a[1], vx = b[0] - p[0], vz = b[1] - p[1];
    return Math.abs(ux * vz - uz * vx) > 0.06 * Math.hypot(ux, uz) * Math.hypot(vx, vz);
  });
  return r;
}

// Çokparçalı ilişkide yolları uç uca ekleyip halkalar kurar.
export function joinRings(ways) {
  const left = ways.map(w => w.slice()), rings = [];
  const same = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1]) < 0.05;
  while (left.length) {
    const r = left.pop();
    let grew = true;
    while (!closed(r) && grew) {
      grew = false;
      for (let i = 0; i < left.length; i++) {
        const w = left[i], end = r[r.length - 1];
        if (same(w[0], end)) r.push(...w.slice(1));
        else if (same(w[w.length - 1], end)) r.push(...w.reverse().slice(1));
        else continue;
        left.splice(i, 1); grew = true; break;
      }
    }
    if (closed(r)) rings.push(r.slice(0, -1));
  }
  return rings;
}

export function inside(x, z, ring) {
  let c = false;
  for (let i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    const [xi, zi] = ring[i], [xj, zj] = ring[j];
    if ((zi > z) !== (zj > z) && x < (xj - xi) * (z - zi) / (zj - zi) + xi) c = !c;
  }
  return c;
}

export function parseOSM(json, proj, seen = new Set()) {
  const out = { ids: [], roads: [], buildings: [], greens: [], waters: [], plazas: [], rails: [], clear: [], places: [], squares: [], props: [], fuel: [], trees: [], real: !!json.agac, crossings: new Set(), pois: [] };
  const P = g => proj.xz(g.lat, g.lon);
  const addBuilding = (id, t, outer, holes) => {
    if (t.building === 'no' || t.building === 'roof' || t.location === 'underground' || num(t.layer) < 0) return;
    outer = simplify(outer);
    if (outer.length < 3) return;
    const A = area(outer);
    if (Math.abs(A) < 6) return;
    if (A < 0) outer.reverse();
    holes = holes.map(simplify).filter(h => h.length > 2);
    holes.forEach(h => { if (area(h) > 0) h.reverse(); });
    const mosque = t.building === 'mosque' || (t.amenity === 'place_of_worship' && t.religion === 'muslim');
    out.buildings.push({
      id, outer, holes, area: Math.abs(A), mosque, name: t.name || '', kind: t.building,
      roof: t['roof:colour'], wall: t['building:colour'], height: num(t.height), levels: num(t['building:levels']), shop: !!(t.shop || t.amenity),
    });
  };
  for (const e of json.elements || []) {
    const key = e.type[0] + e.id;
    const t = e.tags || {};
    if (seen.has(key)) continue;
    if (e.type === 'node') {
      if (t.highway === 'crossing') { out.crossings.add(e.id); continue; }
      seen.add(key); out.ids.push(key);
      const [x, z] = P(e);
      if (t.natural === 'tree') out.trees.push([x, z, num(t.height), t.anit ? 2 : t.kaynak ? 0 : 1]);
      else if (t.amenity === 'fuel') out.fuel.push({ x, z, name: 'Akaryakıt', letter: 'Y', color: '#0b6b4f' });
      else if (t.amenity === 'fountain' || t.amenity === 'bench' || t.historic || t['tower:type'] || t.highway) out.props.push({ x, z, kind: t.amenity || (t.historic ? 'statue' : t['tower:type'] || t.highway) });
      else if (PLACE[t.amenity]) out.places.push({ x, z, ...PLACE[t.amenity] });
      else if (t.shop || t.amenity) out.pois.push({ x, z, name: SHOP[t.shop || t.amenity] || 'Dükkân' });
      continue;
    }
    seen.add(key); out.ids.push(key);
    if (PLACE[t.amenity]) {
      const l = (e.geometry || (e.members || []).flatMap(m => m.geometry || [])).filter(Boolean).map(P);
      if (l.length) { const c = i => (Math.min(...l.map(p => p[i])) + Math.max(...l.map(p => p[i]))) / 2; out.places.push({ x: c(0), z: c(1), ...PLACE[t.amenity] }); }
    }
    if (e.type === 'relation') {
      if (!t.building) continue;
      const pick = role => joinRings((e.members || []).filter(m => m.type === 'way' && m.geometry && (m.role || 'outer') === role)
        .map(m => m.geometry.filter(Boolean).map(P)).filter(w => w.length > 1));
      const inner = pick('inner');
      pick('outer').forEach((r, i) => addBuilding(e.id * 10 + i, t, r, inner.filter(h => inside(h[0][0], h[0][1], r))));
      continue;
    }
    if (!e.geometry) continue;
    const pts = [], nodes = [];
    e.geometry.forEach((g, i) => {
      if (!g) return;
      const p = P(g), l = pts[pts.length - 1];
      if (l && Math.hypot(p[0] - l[0], p[1] - l[1]) < 0.05) return;
      pts.push(p); nodes.push(e.nodes?.[i] ?? 0);
    });
    if (pts.length < 2) continue;
    const ring = closed(pts) ? pts.slice(0, -1) : null;
    if (t.building) { if (ring) addBuilding(e.id, t, ring, []); }
    else if (t.highway) {
      if (t.tunnel === 'yes' || num(t.layer) < 0 || t.indoor === 'yes') continue;
      if (t.area === 'yes') { if (ring) out.plazas.push(ring); continue; }
      if (!WIDTH[t.highway]) continue;
      const lanes = num(t.lanes);
      if (t.oneway === '-1') { pts.reverse(); nodes.reverse(); }
      out.roads.push({
        id: e.id, pts, nodes, width: roadWidth(t), kind: t.highway, walk: WALK.has(t.highway), name: t.name || '',
        oneway: ['yes', '-1', '1'].includes(t.oneway) || t.junction === 'roundabout' || t.highway === 'motorway', lanes,
      });
    } else if (t.natural === 'tree_row') { // ağaç sırası: 8 m arayla
      for (let i = 1, s = 0; i < pts.length; i++) { const [a, b] = [pts[i - 1], pts[i]], l = Math.hypot(b[0] - a[0], b[1] - a[1]); for (; s <= l; s += 8) out.trees.push([a[0] + (b[0] - a[0]) * s / l, a[1] + (b[1] - a[1]) * s / l, 0, 1]); s -= l; }
    } else if (t.place === 'square' && ring) { out.plazas.push(ring); out.squares.push(ring);
    } else if (t.railway) { if (t.tunnel !== 'yes') out.rails.push(pts); }
    else if (ring && ring.length > 2 && (t.amenity || t.historic || /^(industrial|military|railway|construction|brownfield)$/.test(t.landuse) || t.natural === 'beach')) out.clear.push(ring);
    else if (ring && ring.length > 2) (t.natural === 'water' ? out.waters : out.greens).push({ ring, cover: !!t.ortu, kind: t.leisure || t.landuse || t.natural });
  }
  return out;
}
