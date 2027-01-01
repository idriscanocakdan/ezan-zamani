// node --test tools/*.test.mjs   (three yalnızca tarayıcı ithalat haritasında tanımlı olduğundan saf modüller sınanır)
import test from 'node:test';
import assert from 'node:assert/strict';
import { Projection, parseOSM, joinRings, area, inside, tileBox, buildQuery, TILE } from '../js/geo.js';
import { Grid, closest } from '../js/grid.js';
import { DEMO, demoData } from '../js/demo.js';

const proj = new Projection(40.18, 29.06);
const g = (x, z) => { const [lat, lon] = proj.latlon(x, z); return { lat, lon }; };
const way = (id, tags, pts, nodes) => ({ type: 'way', id, tags, nodes, geometry: pts.map(p => g(...p)) });
const sq = (x, z, s) => [[x, z], [x + s, z], [x + s, z + s], [x, z + s], [x, z]];

test('izdüşüm gidiş dönüş; kuzey eksi z', () => {
  const [x, z] = proj.xz(...proj.latlon(123, -456));
  assert.ok(Math.abs(x - 123) < 1e-6 && Math.abs(z + 456) < 1e-6);
  assert.ok(proj.xz(40.19, 29.06)[1] < 0);
});
test('karo kutusu güney,batı,kuzey,doğu sırasında ve komşuya bitişik', () => {
  const a = tileBox(proj, 0, 0).map(Number), b = tileBox(proj, 1, 0).map(Number);
  assert.ok(a[0] < a[2] && a[1] < a[3]); assert.equal(a[3], b[1]);
  assert.match(buildQuery(a), /out geom;$/); assert.equal(TILE, 600);
});
test('bina yönü tek tipe çevrilir, tünel ve yeraltı atlanır', () => {
  const d = parseOSM({ elements: [
    way(1, { building: 'yes', 'building:levels': '5' }, sq(0, 0, 10)), way(2, { building: 'yes' }, sq(20, 0, 10).reverse()),
    way(3, { building: 'yes', location: 'underground' }, sq(40, 0, 10)), way(4, { highway: 'primary', tunnel: 'yes' }, [[0, 0], [50, 0]]),
  ] }, proj);
  assert.equal(d.buildings.length, 2); assert.equal(d.roads.length, 0);
  d.buildings.forEach(b => assert.ok(area(b.outer) > 0)); assert.equal(d.buildings[0].levels, 5);
});
test('oneway=-1 yolu ters çevirir', () => {
  const r = parseOSM({ elements: [way(1, { highway: 'residential', oneway: '-1' }, [[0, 0], [50, 0]], [7, 8])] }, proj).roads[0];
  assert.deepEqual(r.nodes, [8, 7]); assert.ok(r.oneway && r.pts[0][0] > 49);
});
test('aynı nesne ikinci karoda tekrar kurulmaz', () => {
  const seen = new Set(), j = { elements: [way(1, { highway: 'residential' }, [[0, 0], [50, 0]], [7, 8])] };
  assert.equal(parseOSM(j, proj, seen).roads.length, 1); assert.equal(parseOSM(j, proj, seen).roads.length, 0);
});
test('avlulu bina: parçalı halka birleşir, avlu ters yönlü', () => {
  const s = sq(0, 0, 40);
  assert.equal(joinRings([s.slice(0, 3), s.slice(2).reverse()]).length, 1);
  const m = (role, p) => ({ type: 'way', role, geometry: p.map(q => g(...q)) });
  const b = parseOSM({ elements: [{ type: 'relation', id: 9, tags: { building: 'yes' }, members: [m('outer', s.slice(0, 3)), m('outer', s.slice(2)), m('inner', sq(10, 10, 15))] }] }, proj).buildings[0];
  assert.equal(b.holes.length, 1); assert.ok(area(b.holes[0]) < 0 && inside(5, 5, b.outer));
});
test('ızgara yakını bulur, sahibi silinince boşalır', () => {
  const G = new Grid(10), s = { owner: 1, ax: 0, az: 0, bx: 100, bz: 0 };
  G.add(s, 0, 0, 100, 0);
  assert.ok(G.near(55, 3, 5).has(s)); assert.equal(closest(55, 3, s).d, 3);
  G.removeOwner(1); assert.equal(G.near(55, 3, 5).size, 0);
});
test('deneme mahallesi yol, bina, cami ve dükkân içerir', () => {
  const p = new Projection(DEMO.lat, DEMO.lon), d = parseOSM(demoData(p), p);
  assert.ok(d.roads.length > 10 && d.buildings.length > 150 && d.buildings.some(b => b.mosque) && d.pois.length > 20 && d.crossings.size === 5);
});
