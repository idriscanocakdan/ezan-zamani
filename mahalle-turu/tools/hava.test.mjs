import test from 'node:test';
import assert from 'node:assert/strict';
import { parse, weather } from '../hava.mjs';
const an = (time, sym, mm, d = {}) => ({ time, data: { instant: { details: { air_temperature: 4.2, cloud_area_fraction: 96, fog_area_fraction: 0, wind_speed: 3, ...d } }, next_1_hours: { summary: { symbol_code: sym }, details: { precipitation_amount: mm } } } });
const j = l => ({ properties: { timeseries: l } });
test('içinde bulunulan saatin havası okunur', () => {
  const v = parse(j([an('2027-01-01T10:00:00Z', 'rain', 1.4), an('2027-01-01T11:00:00Z', 'heavysnowshowers_day', 2), an('2027-01-01T12:00:00Z', 'clearsky_day', 0)]), Date.parse('2027-01-01T11:30:00Z'));
  assert.equal(v.ad, 'Karlı'); assert.equal(v.kar, true); assert.equal(v.yagis, 2);
});
test('açık hava ve sis', () => {
  assert.equal(parse(j([an('2027-01-01T10:00:00Z', 'clearsky_night', 0, { cloud_area_fraction: 3 })])).ad, 'Açık');
  assert.equal(parse(j([an('2027-01-01T10:00:00Z', 'fog', 0, { fog_area_fraction: 90 })])).ad, 'Sisli');
});
test('aynı bölge tek istek atar, hata oyunu durdurmaz', async () => {
  let n = 0; const get = async () => (n++, { ok: true, json: async () => j([an('2027-01-01T10:00:00Z', 'rain', 1)]) });
  const [a, b] = await Promise.all([weather(41.13, 37.29, get), weather(41.12, 37.3, get)]);
  assert.equal(a, b); assert.equal(n, 1);
  assert.equal(await weather(10, 10, async () => { throw Error('yok'); }), '{}');
});
