// Gerçek hava: MET Norway (CC BY 4.0, ticari kullanıma açık). Her bölge için tek istek atılır, herkes aynı havayı görür.
const UA = process.env.HAVA_KIMLIK || 'mahalle-turu/1.0'; // yayında iletişim adresi eklenmeli
const SURE = 15 * 60e3, depo = new Map();

export function parse(j, now = Date.now()) {
  const l = j.properties.timeseries; let t = l[0];
  for (const e of l) if (Date.parse(e.time) <= now) t = e; else break;
  const a = t.data.instant.details, n = t.data.next_1_hours || t.data.next_6_hours || {};
  const s = (n.summary?.symbol_code || '').replace(/_.*/, ''), mm = (n.details?.precipitation_amount || 0) / (t.data.next_1_hours ? 1 : 6);
  const kar = /snow|sleet/.test(s), yag = /rain|snow|sleet/.test(s), sis = Math.max((a.fog_area_fraction || 0) / 100, s === 'fog' ? .8 : 0);
  const bulut = Math.min(1, (a.cloud_area_fraction ?? 30) / 100), firtina = /thunder/.test(s);
  return {
    bulut, sis, kar, firtina, yagis: yag ? Math.max(.3, mm) : 0, sicaklik: a.air_temperature ?? null, ruzgar: a.wind_speed ?? 0,
    ad: firtina ? 'Fırtına' : kar ? 'Karlı' : yag ? 'Yağmurlu' : sis > .4 ? 'Sisli' : bulut > .8 ? 'Kapalı' : bulut > .3 ? 'Parçalı bulutlu' : 'Açık',
  };
}

export async function weather(la, lo, get = fetch) {
  const k = la.toFixed(1) + ',' + lo.toFixed(1), v = depo.get(k);
  if (v && Date.now() - v.t < SURE) return v.p;
  if (depo.size > 3000) depo.clear();
  const p = (async () => {
    const r = await get(`https://api.met.no/weatherapi/locationforecast/2.0/complete?lat=${la.toFixed(1)}&lon=${lo.toFixed(1)}`, { headers: { 'User-Agent': UA }, signal: AbortSignal.timeout(10000) });
    if (!r.ok) throw Error('hava ' + r.status);
    return JSON.stringify(parse(await r.json()));
  })().catch(e => { // kaynak susarsa eldeki son hava, o da yoksa 2 dk sonra yeniden dene
    console.warn('hava', e.message); depo.set(k, { t: Date.now() - SURE + 120e3, p: v ? v.p : p }); return v ? v.p : '{}';
  });
  depo.set(k, { t: Date.now(), p }); return p;
}
