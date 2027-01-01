# veri/dar.json: "dar" arabanın zor geçtiği yol düğümleri (yol tarifi kaçınır), "kapali" bina yolu tamamen kestiği için geçilemeyen parçalar.
# Kullanım: python3 tools/dar_yol.py   (godot klasöründe, shapely gerekir)
import gzip, json, glob, math
from shapely.geometry import Polygon, LineString, Point
from shapely.strtree import STRtree
YAYA = {'footway', 'pedestrian', 'steps', 'path', 'cycleway', 'track', 'corridor', 'bridleway'}
X = lambda g: ((g['lon'] - 37.28) * 83900, (g['lat'] - 41.13) * 110574)
bina, yol, isk = {}, {}, []
for f in glob.glob('veri/paket/*.gz'):
    for e in json.loads(gzip.open(f).read())['elements']:
        t, g = e.get('tags', {}), e.get('geometry')
        if not g: continue
        if t.get('building') and len(g) > 3: bina[e['id']] = Polygon([X(q) for q in g]).buffer(0)
        if 'highway' in t and t['highway'] not in YAYA and not t.get('tunnel'): yol.setdefault(tuple((q['lat'], q['lon']) for q in g), t)
        if t.get('man_made') == 'pier': isk.append(([X(q) for q in g], t))
L = [b for b in bina.values() if not b.is_empty]; A = STRtree(L); dar = set(); kapali = []; n = 0
def gecer(x, y, ex, ey): # bu noktada 3 m sağa sola kaydırınca 1.9 m'lik boşluk var mı
    yk = A.query(Point(x, y).buffer(4.2)); o = [k * 0.25 * s for k in range(13) for s in (1, -1)]
    return any(all(L[i].distance(Point(x - ey * k, y + ex * k)) > 0.95 for i in yk) for k in o)
for g, t in yol.items():
    for a, b in zip(g, g[1:]):
        n += 1; s = LineString([X(dict(lat=a[0], lon=a[1])), X(dict(lat=b[0], lon=b[1]))])
        if not any(L[i].distance(s) < 1.45 for i in A.query(s.buffer(1.5))): continue
        dar |= {a, b}; (x, y), (u, v) = s.coords; m = max(s.length, 0.01); ex, ey = (u - x) / m, (v - y) / m
        if not all(gecer(x + ex * t, y + ey * t, ex, ey) for t in [m * k / max(1, int(m)) for k in range(int(m) + 1)]): kapali.append([round(q, 6) for q in (*a, *b)])
json.dump({'dar': sorted([round(a, 6), round(b, 6)] for a, b in dar), 'kapali': kapali}, open('veri/dar.json', 'w'), separators=(',', ':'))
print('bina', len(L), 'parça', n, 'dar düğüm', len(dar), 'kapalı', len(kapali), 'iskele', [(round(41.13 + p[0][1] / 110574, 5), round(37.28 + p[0][0] / 83900, 5), len(p), t) for p, t in isk][:8])
