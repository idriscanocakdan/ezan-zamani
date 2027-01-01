# veri/dar.json: "dar" arabanın zor geçtiği yol düğümleri (yol tarifi kaçınır), "kapali" bina yolu tamamen kestiği için geçilemeyen parçalar.
# "dugum" ve "ara": yol çizgisinin binaya değdiği yerde boş tarafa kaydırılmış düğümler ve ara noktalar.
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
def gecer(x, y, ex, ey): # bu noktada 2.5 m'ye kadar sağa sola kaydırınca 2.4 m'lik boşluk var mı
    yk = A.query(Point(x, y).buffer(4.2)); o = [k * 0.25 * s for k in range(11) for s in (1, -1)]
    return any(all(L[i].distance(Point(x - ey * k, y + ex * k)) > 1.2 for i in yk) for k in o)
def bosluk(x, y): # en yakın rahat nokta: yol çizgisi binaya değmesin
    yk = A.query(Point(x, y).buffer(5)); u = lambda a, b: min([L[i].distance(Point(a, b)) for i in yk] + [9])
    if u(x, y) >= 1.5: return x, y
    en = (u(x, y), x, y)
    for r in (.25, .5, .75, 1, 1.25, 1.5, 1.75, 2, 2.25, 2.5):
        for k in range(24):
            z = x + r * math.cos(k * math.pi / 12), y + r * math.sin(k * math.pi / 12); w = min(u(*z), 1.5)
            if w > en[0] + .05: en = (w, *z)
        if en[0] >= 1.5: break
    return en[1:]
ll = lambda q: [round(41.13 + q[1] / 110574, 6), round(37.28 + q[0] / 83900, 6)]
dug, ara = {}, {}
ad = lambda q: '%.6f,%.6f' % (q[0], q[1])
for g, t in yol.items():
    for a, b in zip(g, g[1:]):
        n += 1; s = LineString([X(dict(lat=a[0], lon=a[1])), X(dict(lat=b[0], lon=b[1]))])
        if not any(L[i].distance(s) < 1.45 for i in A.query(s.buffer(1.5))): continue
        dar |= {a, b}; (x, y), (u, v) = s.coords; m = max(s.length, 0.01); ex, ey = (u - x) / m, (v - y) / m
        for q, w in ((a, (x, y)), (b, (u, v))):
            z = bosluk(*w)
            if z != w: dug[ad(q)] = ll(z)
        N = [m * k / max(1, int(m)) for k in range(int(m) + 1)]
        if not all(gecer(x + ex * t, y + ey * t, ex, ey) for t in N): kapali.append([round(q, 6) for q in (*a, *b)]); continue
        o = []; c = max(1, round(m / 2.5))
        for k in range(1, c): w = (x + ex * m * k / c, y + ey * m * k / c); z = bosluk(*w); o.append((w, z))
        if any(w != z for w, z in o): ara[ad(a) + ';' + ad(b)] = [ll(z) for w, z in o]
json.dump({'dar': sorted([round(a, 6), round(b, 6)] for a, b in dar), 'kapali': kapali, 'dugum': dug, 'ara': ara}, open('veri/dar.json', 'w'), separators=(',', ':'))
print('bina', len(L), 'parça', n, 'dar düğüm', len(dar), 'kapalı', len(kapali), 'iskele', [(round(41.13 + p[0][1] / 110574, 5), round(37.28 + p[0][0] / 83900, 5), len(p), t) for p, t in isk][:8])
