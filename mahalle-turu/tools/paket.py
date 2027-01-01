#!/usr/bin/env python3
# Sunucusuz deneme paketi: bir merkezin çevresindeki karoları oyunun içine koyar.
# Kullanım: python3 tools/paket.py http://localhost:8099 41.1262 37.2854 4
import gzip, json, math, os, sys, urllib.request, concurrent.futures as cf
S, la, lo, R = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]), int(sys.argv[4])
e, b = round(la * 10) / 10, round(lo * 10) / 10
KZ, kx, H = 110574.0, 111320.0 * math.cos(math.radians(e)), 300.0
ci, cj = round((lo - b) * kx / 600), round(-(la - e) * KZ / 600)
out = os.path.join(os.path.dirname(__file__), '../godot/veri/paket'); os.makedirs(out, exist_ok=True)
def al(k):
    i, j = k
    q = '%.6f,%.6f,%.6f,%.6f' % (e - (j * 600 + H) / KZ, b + (i * 600 - H) / kx, e - (j * 600 - H) / KZ, b + (i * 600 + H) / kx)
    d = urllib.request.urlopen(S + '/api/karo?kutu=' + q, timeout=90).read(); json.loads(d)
    with open(os.path.join(out, q.replace(',', '_') + '.gz'), 'wb') as f: f.write(gzip.compress(d, 9, mtime=0))
    return len(d)
# yükseklik karoları
n, z = 8192, []
for i, j in ((ci - R - 1, cj - R - 1), (ci + R + 1, cj + R + 1)):
    a, o = e - j * 600 / KZ, b + i * 600 / kx
    z.append((int((o + 180) / 360 * n), int((1 - math.asinh(math.tan(math.radians(a))) / math.pi) / 2 * n)))
for u in range(z[0][0], z[1][0] + 1):
    for v in range(z[0][1], z[1][1] + 1):
        open(os.path.join(out, 'z%d_%d.bin' % (u, v)), 'wb').write(urllib.request.urlopen('https://s3.amazonaws.com/elevation-tiles-prod/terrarium/13/%d/%d.png' % (u, v), timeout=60).read())
K = [(ci + x, cj + y) for x in range(-R, R + 1) for y in range(-R, R + 1)]
with cf.ThreadPoolExecutor(3) as p:
    n = list(p.map(al, K)); print(len(n), 'karo', sum(n))
