// Hazır yerlerin haritasını data/<slug>/ içine indirir: node tools/bake.mjs [slug...]
import { mkdir, writeFile } from 'node:fs/promises';
import { PLACES } from '../js/places.js';
import { Projection, tileBox, buildQuery } from '../js/geo.js';

const KEEP = /^(building|building:levels|height|location|layer|amenity|religion|shop|name|highway|width|lanes|oneway|junction|tunnel|indoor|area|railway|natural|leisure|landuse|type)$/;
const r6 = g => g && { lat: +g.lat.toFixed(6), lon: +g.lon.toFixed(6) };
const only = process.argv.slice(2);
for (const p of PLACES.filter(p => !only.length || only.includes(p.slug))) {
  const proj = new Projection(p.lat, p.lon), dir = new URL(`../data/${p.slug}/`, import.meta.url);
  await mkdir(dir, { recursive: true });
  for (const i of [-1, 0, 1]) for (const j of [-1, 0, 1]) {
    let json;
    for (let k = 0; !json && k < 5; k++) {
      const r = await fetch('https://overpass-api.de/api/interpreter', { method: 'POST', body: new URLSearchParams({ data: buildQuery(tileBox(proj, i, j)) }), headers: { 'User-Agent': 'mahalle-turu-bake/1.0' } });
      if (r.ok) { json = await r.json(); if (json.remark) json = null; }
      if (!json) { console.log('bekleniyor', r.status); await new Promise(s => setTimeout(s, 15000)); }
    }
    if (!json) throw new Error(`${p.slug} ${i},${j} indirilemedi`);
    const elements = json.elements.map(e => ({
      type: e.type, id: e.id, lat: e.lat, lon: e.lon, nodes: e.tags?.highway ? e.nodes : undefined, geometry: e.geometry?.map(r6),
      members: e.members?.filter(m => m.geometry).map(m => ({ type: m.type, role: m.role, geometry: m.geometry.map(r6) })),
      tags: Object.fromEntries(Object.entries(e.tags || {}).filter(([k]) => KEEP.test(k))),
    }));
    await writeFile(new URL(`${i}_${j}.json`, dir), JSON.stringify({ elements }));
    console.log(p.slug, i, j, elements.length);
    await new Promise(s => setTimeout(s, 1500));
  }
}
