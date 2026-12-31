// Harita verisi: yer arama (Nominatim), indirme (Overpass) ve OSM -> oyun nesneleri.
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

export async function searchPlace(q) {
  const u = 'https://nominatim.openstreetmap.org/search?format=jsonv2&limit=6&accept-language=tr&q=' + encodeURIComponent(q);
  const r = await fetch(u, { signal: AbortSignal.timeout(12000) });
  if (!r.ok) throw new Error('arama ' + r.status);
  return (await r.json()).map(p => {
    const parts = p.display_name.split(', ');
    return { name: p.name || parts[0], detail: parts.slice(1, 4).join(', '), lat: +p.lat, lon: +p.lon };
  });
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
    `way[natural~"^(water|wood|scrub)$"]${b};way[railway~"^(tram|rail|light_rail)$"]${b};` +
    `node[natural=tree]${b};node[highway=crossing]${b};node[shop][name]${b};` +
    `node[amenity~"^(cafe|restaurant|fast_food|pharmacy|bank)$"][name]${b};);out geom;`;
}

const SERVERS = [
  'https://overpass-api.de/api/interpreter',
  'https://overpass.private.coffee/api/interpreter',
  'https://overpass.kumi.systems/api/interpreter',
];
let server = 0;

export async function fetchOverpass(box) {
  const query = buildQuery(box);
  const key = 'https://karo.local/v1/' + box.join('_');
  let cache = null;
  try { cache = await caches.open('mahalle-turu'); } catch { /* önbellek yok */ }
  const hit = await cache?.match(key).catch(() => null);
  if (hit) return hit.json();
  let err;
  for (let k = 0; k < SERVERS.length; k++) {
    try {
      const r = await fetch(SERVERS[server], {
        method: 'POST', body: new URLSearchParams({ data: query }), signal: AbortSignal.timeout(45000),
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
  const out = { ids: [], roads: [], buildings: [], greens: [], waters: [], plazas: [], rails: [], trees: [], crossings: new Set(), pois: [] };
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
      height: num(t.height), levels: num(t['building:levels']), shop: !!(t.shop || t.amenity),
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
      if (t.natural === 'tree') out.trees.push([x, z]);
      else if (t.name) out.pois.push({ x, z, name: t.name, kind: t.amenity || t.shop });
      continue;
    }
    seen.add(key); out.ids.push(key);
    if (e.type === 'relation') {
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
    } else if (t.railway) { if (t.tunnel !== 'yes') out.rails.push(pts); }
    else if (ring && ring.length > 2) (t.natural === 'water' ? out.waters : out.greens).push({ ring, kind: t.leisure || t.landuse || t.natural });
  }
  return out;
}
