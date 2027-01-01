// Overture + ağaç yüksekliği -> oyunun beklediği karo (Overpass biçimli öğeler). Türkiye'nin her noktasında aynı kurallar.
import { createHash } from 'node:crypto';
import { fromUrl } from 'geotiff';
import { query, hit } from './overture.mjs';

const num = s => createHash('md5').update(s).digest().readUIntBE(0, 6);
const pt = ([lon, lat]) => ({ lat, lon });
const polys = g => g.type === 'Polygon' ? [g.coordinates] : g.type === 'MultiPolygon' ? g.coordinates : [];
const lines = g => g.type === 'LineString' ? [g.coordinates] : g.type === 'MultiLineString' ? g.coordinates : [];

// Büyük alanları (orman, göl, deniz) karo kutusuna kırpar.
export function clipRing(r, [w, s, e, n]) {
  const side = (p, ax, v, d) => {
    const o = [];
    for (let i = 0; i < p.length; i++) {
      const a = p[i], b = p[(i + 1) % p.length], da = (a[ax] - v) * d, db = (b[ax] - v) * d;
      if (da >= 0) o.push(a);
      if (da * db < 0) { const t = da / (da - db); o.push([a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]); }
    }
    return o;
  };
  let p = r.slice(0, -1); for (const [ax, v, d] of [[0, w, 1], [0, e, -1], [1, s, 1], [1, n, -1]]) { p = side(p, ax, v, d); if (p.length < 3) return null; }
  return [...p, p[0]];
}

// Çizgiyi karo kutusunda parçalara keser; kesim noktası komşu karoda da aynı çıkar.
export function clipLine(l, [w, s, e, n]) {
  const out = []; let cur = null; const same = (a, b) => a[0] === b[0] && a[1] === b[1];
  for (let i = 1; i < l.length; i++) {
    const a = l[i - 1], b = l[i], dx = b[0] - a[0], dy = b[1] - a[1]; let t0 = 0, t1 = 1, ok = true, ax0 = null, ax1 = null;
    for (const [p, q, k, v] of [[-dx, a[0] - w, 0, w], [dx, e - a[0], 0, e], [-dy, a[1] - s, 1, s], [dy, n - a[1], 1, n]]) {
      if (!p) { if (q < 0) ok = false; continue; }
      const t = q / p; if (p < 0) { if (t > t0) { t0 = t; ax0 = [k, v]; } } else if (t < t1) { t1 = t; ax1 = [k, v]; }
    }
    if (!ok || t0 >= t1) { cur = null; continue; }
    const at = (t, ax) => { if (!ax) return t ? b : a; const c = [a[0] + dx * t, a[1] + dy * t]; c[ax[0]] = ax[1]; return c; }, p = at(t0, ax0), q = at(t1, ax1);
    if (cur && same(cur.at(-1), p)) cur.push(q); else out.push(cur = [p, q]);
    if (ax1) cur = null;
  }
  return out;
}

const ROAD = { unknown: 'unclassified' };
const KIND = { // Overture alan sınıfı -> OSM etiketi
  park: { leisure: 'park' }, garden: { leisure: 'garden' }, pitch: { leisure: 'pitch' }, playground: { leisure: 'playground' }, dog_park: { leisure: 'park' }, golf_course: { leisure: 'park' },
  grass: { landuse: 'grass' }, grassland: { landuse: 'meadow' }, meadow: { landuse: 'meadow' }, village_green: { landuse: 'grass' }, flowerbed: { landuse: 'grass' }, recreation_ground: { landuse: 'recreation_ground' },
  forest: { landuse: 'forest' }, wood: { natural: 'wood' }, scrub: { natural: 'scrub' }, cemetery: { landuse: 'cemetery' }, grave_yard: { landuse: 'cemetery' }, beach: { natural: 'beach' }, sand: { natural: 'beach' },
  farmland: { landuse: 'farmland' }, orchard: { landuse: 'orchard' }, vineyard: { landuse: 'orchard' }, industrial: { landuse: 'industrial' }, military: { landuse: 'military' }, construction: { landuse: 'construction' }, railway: { landuse: 'railway' },
  plaza: { place: 'square' }, pedestrian: { place: 'square' }, parking: { amenity: 'parking' }, stadium: { leisure: 'park' }, school: { amenity: 'school' }, kindergarten: { amenity: 'kindergarten' }, university: { amenity: 'university' }, college: { amenity: 'college' }, hospital: { amenity: 'hospital' }, clinic: { amenity: 'clinic' },
};
const COVER = { forest: { natural: 'wood' }, crop: { landuse: 'farmland' }, grass: { landuse: 'meadow' }, shrub: { natural: 'scrub' } };
const PLACE = { hospital: 'hospital', police_station: 'police', fire_station: 'fire_station', gas_station: 'fuel', library: 'library', post_office: 'post_office', elementary_school: 'school', middle_school: 'school', high_school: 'school', preschool: 'kindergarten', college_university: 'university' };
const SHOP = [ // [desen, tabela türü]; işletme adı hiç taşınmaz
  [/pharmacy/, 'pharmacy'], [/bank_or/, 'bank'], [/coffee|^cafe|tea/, 'cafe'], [/fast_food|snack/, 'fast_food'], [/bakery/, 'bakery'], [/dessert|candy/, 'confectionery'], [/restaurant|eatery|dining/, 'restaurant'],
  [/butcher/, 'butcher'], [/grocery|food_and_beverage_store|supermarket/, 'supermarket'], [/convenience/, 'convenience'], [/jewelry/, 'jewelry'], [/shoe/, 'shoes'], [/fashion|apparel|clothing/, 'clothes'], [/flower/, 'florist'],
  [/book/, 'books'], [/hardware/, 'hardware'], [/furniture/, 'furniture'], [/electronics/, 'electronics'], [/hair|beauty/, 'hairdresser'], [/automotive|auto_repair/, 'car_repair'], [/eyewear|optical/, 'optician'], [/toy/, 'toys'], [/department_store|shopping_mall/, 'mall'],
];
const INFRA = { fountain: { amenity: 'fountain' }, drinking_water: { amenity: 'fountain' }, artwork: { historic: 'memorial' }, statue: { historic: 'memorial' }, monument: { historic: 'memorial' }, memorial: { historic: 'memorial' }, bench: { amenity: 'bench' }, minaret: { 'tower:type': 'minaret' }, bus_stop: { highway: 'bus_stop' }, traffic_signals: { highway: 'traffic_signals' } };
const whole = l => (l || []).filter(f => !f.between).flatMap(f => f.values || []);

const KAMU = { school: 'okul', kindergarten: 'okul', university: 'okul', college: 'okul', education: 'okul', dormitory: 'okul', hospital: 'hastane', clinic: 'hastane', stadium: 'stadyum', grandstand: 'stadyum', sports_hall: 'stadyum', fire_station: 'itfaiye', police: 'polis', government: 'resmi', townhall: 'resmi', public: 'resmi', civic: 'resmi', warehouse: 'sanayi', industrial: 'sanayi', manufacture: 'sanayi', hangar: 'sanayi', factory: 'sanayi' };
const KAMU_YER = { hospital: 'hastane', police_station: 'polis', fire_station: 'itfaiye', elementary_school: 'okul', middle_school: 'okul', high_school: 'okul', preschool: 'okul', college_university: 'okul', library: 'resmi', post_office: 'resmi', town_hall: 'resmi', government_office: 'resmi' };
export function inside([x, y], r) { let c = false; for (let i = 0, j = r.length - 1; i < r.length; j = i++) if ((r[i][1] > y) !== (r[j][1] > y) && x < (r[j][0] - r[i][0]) * (y - r[i][1]) / (r[j][1] - r[i][1]) + r[i][0]) c = !c; return c; }

export async function buildTile(s, w, n, e) {
  const box = [w, s, e, n], pad = [w - .0002, s - .0002, e + .0002, n + .0002], id = k => num(k), here = num(box.join()).toString(36), el = [];
  const inBox = ([x, y]) => x >= w && x < e && y >= s && y < n;
  const [bina, yol, arazi, kullanim, ortu, su, altyapi, yer, trees] = await Promise.all([...['bina', 'yol', 'arazi', 'kullanim', 'ortu', 'su', 'altyapi', 'yer'].map(t => query(t, box)), canopy(box).catch(x => { console.warn('ağaç haritası', x.message); return null; })]);

  // Kamu binası evden ayrılsın: önce binanın kendi sınıfı, sonra içinde durduğu alan, en son üstüne düşen kayıt
  const orta = b => [(b.xmin + b.xmax) / 2, (b.ymin + b.ymax) / 2], alanlar = kullanim.filter(a => KAMU[a.class]).flatMap(a => polys(a.geometry).map(p => [KAMU[a.class], p[0], a.bbox]));
  const kayit = yer.filter(p => KAMU_YER[p.basic_category] && p.confidence >= .6).map(p => [KAMU_YER[p.basic_category], p.geometry.coordinates]), kamu = new Map();
  for (const b of bina) { const c = orta(b.bbox), a = KAMU[b.class] || (b.class === 'mosque' ? '' : alanlar.find(([, r, k]) => hit([...c, ...c], [k.xmin, k.ymin, k.xmax, k.ymax]) && inside(c, r))?.[0]); if (a) kamu.set(b, a); }
  for (const [t, c] of kayit) {
    let en = 2.2e-4, q; for (const b of bina) { const r = polys(b.geometry)[0][0], m = orta(b.bbox), z = inside(c, r) ? 0 : Math.hypot((m[0] - c[0]) * .76, m[1] - c[1]); if (z < en) { en = z; q = b; } }
    if (q && !kamu.has(q) && q.class !== 'mosque') kamu.set(q, t);
  }
  for (const b of bina) polys(b.geometry).forEach((p, i) => {
    const tags = { building: b.class || 'yes' }; if (kamu.has(b)) tags.kamu = kamu.get(b);
    if (b.height) tags.height = b.height.toFixed(1); if (b.num_floors) tags['building:levels'] = String(b.num_floors); if (b.is_underground) tags.location = 'underground';
    if (b.roof_shape) tags['roof:shape'] = b.roof_shape; if (/^#[0-9a-f]{6}$/i.test(b.roof_color)) tags['roof:colour'] = b.roof_color; if (/^#[0-9a-f]{6}$/i.test(b.facade_color)) tags['building:colour'] = b.facade_color;
    el.push(p.length > 1 ? { type: 'relation', id: id(b.id + i), tags, members: p.map((r, k) => ({ type: 'way', role: k ? 'inner' : 'outer', geometry: r.map(pt) })) } : { type: 'way', id: id(b.id + i), tags, geometry: p[0].map(pt) });
  });

  const node = c => c[0].toFixed(7) + ',' + c[1].toFixed(7); // kavşaklar ortak köşe koordinatından tanınır
  const roads = [];
  for (const r of yol) for (const [i, c] of lines(r.geometry).flatMap(l => clipLine(l, box)).entries()) {
    const tags = {}, f = whole(r.road_flags);
    if (r.subtype === 'rail') { if (!/^(tram|light_rail|standard_gauge|narrow_gauge)$/.test(r.class)) continue; tags.railway = r.class === 'tram' ? 'tram' : 'rail'; }
    else if (r.subtype === 'road') {
      tags.highway = (ROAD[r.class] || r.class) + (r.subclass === 'link' || f.includes('is_link') ? '_link' : '');
      if (r.names?.primary) tags.name = r.names.primary; if (r.subclass === 'sidewalk' || r.subclass === 'crosswalk') continue;
      const width = (r.width_rules || []).find(q => !q.between)?.value; if (width) tags.width = String(width);
      for (const a of r.access_restrictions || []) if (!a.between && a.access_type === 'denied' && !a.when?.mode && !a.when?.vehicle && !a.when?.during) { if (a.when?.heading === 'backward') tags.oneway = 'yes'; if (a.when?.heading === 'forward') tags.oneway = '-1'; }
      roads.push(c);
    } else continue;
    if (f.includes('is_tunnel')) tags.tunnel = 'yes';
    el.push({ type: 'way', id: id(r.id + i + here), tags, nodes: c.map(node), geometry: c.map(pt) });
  }

  const areaOf = (g, tags, key) => polys(g).forEach((p, i) => { const r = clipRing(p[0], pad); if (r) el.push({ type: 'way', id: id(key + i + here), tags, geometry: r.map(pt) }); });
  const mid = b => [(b.xmin + b.xmax) / 2, (b.ymin + b.ymax) / 2];
  const best = ortu.length ? Math.max(...ortu.map(o => o.cartography?.min_zoom ?? 0)) : 0; // en ayrıntılı uydu sınıflaması
  for (const o of ortu) if ((o.cartography?.min_zoom ?? 0) === best && COVER[o.subtype]) areaOf(o.geometry, { ...COVER[o.subtype], ortu: 'uydu' }, o.id);
  // Spor sahası ve stadyum kesilmeden, merkezinin düştüğü karoda durur
  const sahalar = kullanim.filter(a => a.class === 'pitch'), stat = kullanim.filter(a => a.class === 'stadium'), ic = (a, b) => hit([...mid(a), ...mid(a)], [b.xmin, b.ymin, b.xmax, b.ymax]);
  for (const a of sahalar) if (inBox(mid(a.bbox))) {
    const t = stat.find(q => ic(a.bbox, q.bbox)), [g] = polys(a.geometry);
    el.push({ type: 'way', id: id('saha' + a.id), tags: { saha: t ? 'stadyum' : 'saha' }, geometry: g[0].map(pt), ...(t && { stadyum: polys(t.geometry)[0][0].map(pt) }) });
  }
  for (const a of [...kullanim, ...arazi]) {
    if (KIND[a.class]) {
      const t = KIND[a.class], pub = /school|kinder|univer|college|hospital|clinic/.test(t.amenity || '');
      areaOf(a.geometry, pub ? { amenity: 'parking' } : t, a.id); // kamu alanı boş bırakılır, tabelası tek noktada durur
      if (pub && inBox(mid(a.bbox))) { const [x, y] = mid(a.bbox); el.push({ type: 'node', id: id(a.id), lat: y, lon: x, tags: t }); }
    }
    if (a.class === 'tree' && a.geometry.type === 'Point' && inBox(a.geometry.coordinates)) {
      const q = a.source_tags || {}, old = /natural_monument|landmark/.test(q.denotation || '') || q.historic || q.monument === 'yes';
      el.push({ type: 'node', id: id(a.id), ...pt(a.geometry.coordinates), tags: { natural: 'tree', ...(old ? { anit: 'evet' } : {}), ...(parseFloat(q.height) ? { height: q.height } : {}) } });
    }
    if (a.class === 'tree_row') for (const [i, c] of lines(a.geometry).flatMap(l => clipLine(l, box)).entries()) el.push({ type: 'way', id: id(a.id + i + here), tags: { natural: 'tree_row' }, geometry: c.map(pt) });
  }
  const suAlan = su.filter(a => /Polygon/.test(a.geometry.type) && a.class !== 'swimming_pool' && a.subtype !== 'physical');
  for (const a of suAlan) areaOf(a.geometry, { natural: 'water', su: a.subtype === 'ocean' ? 'deniz' : /river|stream|canal/.test(a.class) ? 'irmak' : 'gol' }, a.id);
  const sulu = suAlan.filter(a => a.subtype !== 'ocean').flatMap(a => polys(a.geometry).map(p => p[0]));
  for (const a of su) if (/^(river|stream|canal|drain|ditch)$/.test(a.class)) for (const [i, c] of lines(a.geometry).flatMap(l => clipLine(l, box)).entries()) {
    if (sulu.some(r => inside(c[c.length >> 1], r))) continue; // genişliği belli ırmak zaten alan olarak var
    el.push({ type: 'way', id: id(a.id + i + here), tags: { waterway: a.class }, geometry: c.map(pt) });
  }
  for (const a of altyapi) {
    if (KIND[a.class]) areaOf(a.geometry, KIND[a.class], a.id);
    const c = mid(a.bbox); if (!inBox(c)) continue;
    if (a.class === 'parking') { // otopark bölünmeden, merkezinin düştüğü karoda durur
      const alan = /Polygon/.test(a.geometry.type);
      el.push({ type: alan ? 'way' : 'node', id: id('oto' + a.id), ...(alan ? { geometry: polys(a.geometry)[0][0].map(pt) } : pt(c)), tags: { otopark: 'yes' } });
    }
    if (a.class === 'crossing') { // geçidi üstünden geçtiği yolun köşesine bağla
      let q = null, d = 3e-4; for (const l of roads) for (const v of l) { const z = Math.hypot((v[0] - c[0]) * .76, v[1] - c[1]); if (z < d) { d = z; q = v; } }
      if (q) el.push({ type: 'node', id: node(q), ...pt(q), tags: { highway: 'crossing' } });
    } else if (INFRA[a.class]) el.push({ type: 'node', id: id(a.id), ...pt(c), tags: INFRA[a.class] });
  }
  for (const p of yer) {
    const c = p.geometry.coordinates, k = p.basic_category || ''; if (!inBox(c) || p.confidence < .6) continue;
    const tags = PLACE[k] ? { amenity: PLACE[k] } : (q => q && { shop: q[1] })(SHOP.find(q => q[0].test(k)));
    if (tags) el.push({ type: 'node', id: id(p.id), ...pt(c), tags });
  }
  if (trees) for (const t of trees) el.push({ type: 'node', id: id('a' + t[0].toFixed(6) + t[1].toFixed(6)), lat: t[1], lon: t[0], tags: { natural: 'tree', height: String(t[2]), kaynak: 'uydu' } });
  return { agac: !!trees, elements: el.map(x => JSON.parse(JSON.stringify(x, (k, v) => typeof v === 'number' && (k === 'lat' || k === 'lon') ? +v.toFixed(7) : v))) };
}

// Meta/WRI 1 m ağaç yüksekliği haritası: tepe noktaları ağaç sayılır.
const R = 6378137, mx = lon => lon * Math.PI / 180 * R, my = lat => Math.log(Math.tan(Math.PI / 4 + lat * Math.PI / 360)) * R;
const tifs = new Map();
export async function canopy([w, s, e, n]) {
  const q = (lat, lon) => { const z = 2 ** 9, x = Math.floor((lon + 180) / 360 * z), y = Math.floor((1 - Math.asinh(Math.tan(lat * Math.PI / 180)) / Math.PI) / 2 * z); let k = ''; for (let i = 8; i >= 0; i--) k += (x >> i & 1) + 2 * (y >> i & 1); return k; };
  const out = [];
  for (const k of new Set([q(s, w), q(s, e), q(n, w), q(n, e)])) {
    if (!tifs.has(k)) { tifs.set(k, fromUrl(`https://dataforgood-fb-data.s3.amazonaws.com/forests/v1/alsgedi_global_v6_float/chm/${k}.tif`, { blockSize: 2 ** 20, cacheSize: 24 }).then(t => t.getImage())); if (tifs.size > 30) tifs.delete(tifs.keys().next().value); }
    const img = await tifs.get(k).catch(x => { tifs.delete(k); throw x; }), [ox, oy] = img.getOrigin(), [rx, ry] = img.getResolution(), W = img.getWidth(), H = img.getHeight();
    const x0 = Math.max(0, Math.floor((mx(w) - ox) / rx)), x1 = Math.min(W, Math.ceil((mx(e) - ox) / rx)), y0 = Math.max(0, Math.floor((my(n) - oy) / ry)), y1 = Math.min(H, Math.ceil((my(s) - oy) / ry));
    if (x1 <= x0 || y1 <= y0) continue;
    const a = (await img.readRasters({ window: [x0, y0, x1, y1], samples: [0], interleave: true })), cw = x1 - x0, ch = y1 - y0;
    for (const [x, y, h] of peaks(a, cw, ch)) { const X = ox + (x0 + x + .5) * rx, Y = oy + (y0 + y + .5) * ry, lon = X / R * 180 / Math.PI, lat = (2 * Math.atan(Math.exp(Y / R)) - Math.PI / 2) * 180 / Math.PI; if (lon >= w && lon < e && lat >= s && lat < n) out.push([lon, lat, h]); }
  }
  return out;
}
export function peaks(a, w, h, max = 900) {
  const c = [];
  for (let i = 0; i < a.length; i++) if (a[i] >= 4 && a[i] < 45) c.push(i);
  c.sort((p, q) => a[q] - a[p] || p - q);
  const used = new Uint8Array(a.length), out = [];
  for (const i of c) {
    if (used[i]) continue; const x = i % w, y = i / w | 0, r = Math.round(2.8 + a[i] * .2); out.push([x, y, Math.round(a[i])]); if (out.length >= max) break; // uzun ağacın tacı geniştir
    for (let v = Math.max(0, y - r); v <= Math.min(h - 1, y + r); v++) for (let u = Math.max(0, x - r); u <= Math.min(w - 1, x + r); u++) if ((u - x) ** 2 + (v - y) ** 2 <= r * r) used[v * w + u] = 1;
  }
  return out;
}

// İlçe içinde sokak adı arar (harita kaydında varsa).
export const plain = s => s.toLocaleLowerCase('tr').replace(/[ıİ]/g, 'i').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, ' ').trim();
export async function findStreet(q, lat, lon) {
  const t = plain(q).split(' ').filter(Boolean), d = .09, seen = new Map();
  for (const r of await query('yol', [lon - d * 1.3, lat - d, lon + d * 1.3, lat + d])) {
    const n = r.names?.primary; if (!n || r.subtype !== 'road') continue; const p = plain(n), j = p.replace(/ /g, '');
    if (!t.every(k => p.includes(k)) && !j.includes(t.join(''))) continue;
    const c = lines(r.geometry)[0], m = c?.[c.length >> 1]; if (!m) continue; const near = Math.hypot(m[0] - lon, m[1] - lat), o = seen.get(n); if (!o || near < o.near) seen.set(n, { name: n, lat: m[1], lon: m[0], near });
  }
  return [...seen.values()].sort((a, b) => a.near - b.near).slice(0, 8).map(({ near, ...r }) => r);
}
