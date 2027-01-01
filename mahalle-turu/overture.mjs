// Overture Maps'i (OpenStreetMap + uydu görüntüsünden çıkarılmış binalar) S3'ten parça parça okur.
// Türkiye dizini veri/dizin.json içindedir; yeni sürüm çıkıp eskisi silinince kendini yeniler.
import { readFile, writeFile, mkdir } from 'node:fs/promises';
import path from 'node:path';
import { parquetMetadataAsync, parquetReadObjects } from 'hyparquet';
import { compressors } from 'hyparquet-compressors';

const BUCKET = 'https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com/', FILE = path.join(import.meta.dirname, 'veri', 'dizin.json');
export const TR = [25.5, 35.7, 45, 42.3];
export const TYPES = {
  bina: 'theme=buildings/type=building', yol: 'theme=transportation/type=segment', arazi: 'theme=base/type=land', kullanim: 'theme=base/type=land_use',
  ortu: 'theme=base/type=land_cover', su: 'theme=base/type=water', altyapi: 'theme=base/type=infrastructure', yer: 'theme=places/type=place',
};
const get = async (u, o = {}) => {
  for (let k = 0; ; k++) try { const r = await fetch(u, { ...o, signal: AbortSignal.timeout(30000) }); if (!r.ok) throw new Error('overture ' + r.status); return r; } catch (e) { if (k > 2) throw e; await new Promise(s => setTimeout(s, 400 * 2 ** k)); }
};
async function list(prefix, tag = 'Key') {
  const out = []; let tok = '';
  do {
    const x = await (await get(`${BUCKET}?list-type=2&prefix=${encodeURIComponent(prefix)}${tag === 'Key' ? '' : '&delimiter=/'}${tok && '&continuation-token=' + encodeURIComponent(tok)}`)).text();
    if (tag === 'Key') for (const m of x.matchAll(/<Key>([^<]*parquet)<\/Key>.*?<Size>(\d+)/gs)) out.push([m[1], +m[2]]);
    else for (const m of x.matchAll(/<CommonPrefixes><Prefix>([^<]*)/g)) out.push(m[1]);
    tok = x.match(/<NextContinuationToken>([^<]*)/)?.[1] || '';
  } while (tok);
  return out;
}
const buffer = (key, size) => ({ byteLength: size, slice: async (a, b = size) => (await get(BUCKET + key, { headers: { Range: `bytes=${a < 0 ? size + a : a}-${b - 1}` } })).arrayBuffer() });

const metas = new Map();
function meta(key, size) {
  if (!metas.has(key)) { metas.set(key, parquetMetadataAsync(buffer(key, size), { initialFetchSize: 2 ** 20 })); if (metas.size > 40) metas.delete(metas.keys().next().value); }
  const p = metas.get(key); p.catch(() => metas.delete(key)); return p;
}
export function groupBoxes(md) {
  let start = 0;
  return md.row_groups.map(g => {
    const st = n => g.columns.find(c => c.meta_data.path_in_schema.join('.') === 'bbox.' + n).meta_data.statistics, rows = Number(g.num_rows), s = start; start += rows;
    return { start: s, end: s + rows, box: [st('xmin').min_value, st('ymin').min_value, st('xmax').max_value, st('ymax').max_value] };
  });
}
export const hit = (a, b) => a[0] < b[2] && a[2] > b[0] && a[1] < b[3] && a[3] > b[1];

export async function buildIndex(types = TYPES, log = () => {}) {
  const releases = (await list('release/', 'Prefix')).sort(), rel = releases.at(-1), out = { surum: rel, tur: {} };
  for (const [name, dir] of Object.entries(types)) {
    const files = await list(`${rel}${dir}/`), L = []; let n = 0;
    await Promise.all(Array.from({ length: 16 }, async () => {
      while (n < files.length) { const [key, size] = files[n++]; for (const g of groupBoxes(await parquetMetadataAsync(buffer(key, size), { initialFetchSize: 2 ** 20 }))) if (hit(g.box, TR)) L.push([key, size, g.start, g.end, ...g.box.map(v => +v.toFixed(5))]); }
    }));
    out.tur[name] = L.sort((a, b) => a[0] < b[0] ? -1 : 1); log(name, L.length);
  }
  return out;
}
let index = null;
async function getIndex() {
  index ||= (async () => {
    let d = await readFile(FILE, 'utf8').then(JSON.parse).catch(() => null);
    const releases = await list('release/', 'Prefix').catch(() => null);
    if (!d || (releases && !releases.includes(d.surum))) { console.log('Overture dizini yenileniyor'); d = await buildIndex(TYPES, console.log); await mkdir(path.dirname(FILE), { recursive: true }); await writeFile(FILE, JSON.stringify(d)); }
    return d;
  })().catch(e => { index = null; throw e; });
  return index;
}
export async function renew() { index = null; await getIndex(); }

// Son okunan gruplar bellekte kalır: komşu karolar aynı grubu ister.
const groups = new Map();
export function readGroup([key, size, start, end], columns) {
  const k = key + start; let p = groups.get(k);
  if (p) { groups.delete(k); groups.set(k, p); return p; }
  p = (async () => (await parquetReadObjects({ file: buffer(key, size), metadata: await meta(key, size), columns, rowStart: start, rowEnd: end, compressors }))
    .filter(r => r.bbox && hit([r.bbox.xmin, r.bbox.ymin, r.bbox.xmax, r.bbox.ymax], TR)))();
  groups.set(k, p); p.catch(() => groups.delete(k)); if (groups.size > 18) groups.delete(groups.keys().next().value);
  return p;
}
const COLS = {
  bina: ['id', 'geometry', 'bbox', 'class', 'height', 'num_floors', 'is_underground', 'facade_color', 'roof_color', 'roof_shape'], yol: ['id', 'geometry', 'bbox', 'subtype', 'class', 'subclass', 'names', 'road_flags', 'access_restrictions', 'width_rules'],
  arazi: ['id', 'geometry', 'bbox', 'class', 'source_tags'], kullanim: ['id', 'geometry', 'bbox', 'class'], ortu: ['id', 'geometry', 'bbox', 'subtype', 'cartography'], su: ['id', 'geometry', 'bbox', 'subtype', 'class', 'is_intermittent'],
  altyapi: ['id', 'geometry', 'bbox', 'class', 'names'], yer: ['id', 'geometry', 'bbox', 'basic_category', 'confidence'],
};
export async function query(type, box) {
  const ix = await getIndex(), rows = [];
  for (const g of ix.tur[type].filter(g => hit(g.slice(4), box))) for (const r of await readGroup(g, COLS[type])) if (r.bbox && hit([r.bbox.xmin, r.bbox.ymin, r.bbox.xmax, r.bbox.ymax], box)) rows.push(r);
  return rows;
}
