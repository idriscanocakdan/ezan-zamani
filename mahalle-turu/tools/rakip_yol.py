"""Takip ve yarış görevlerinde öndeki arabanın yolunu Ünye paketinden hesaplar: python tools/rakip_yol.py"""
import gzip, json, glob, math, heapq, os
K = os.path.dirname(os.path.abspath(__file__)) + '/../godot/veri/'
YOL = {'hamsi': [(41.1293, 37.2887), (41.1163, 37.2672)], 'sahil': [(41.1275, 37.2892), (41.11595, 37.31017)],
       'dosya': [(41.1172, 37.2600), (41.1245, 37.2830)], 'findik': [(41.1192, 37.2752), (41.1168, 37.2640)]}
AG = {'trunk': .8, 'primary': .8, 'secondary': .85, 'tertiary': .9, 'unclassified': 1.1, 'residential': 1.15, 'living_street': 1.6, 'service': 2.5}
mx = math.cos(math.radians(41.13)) * 111320
m = lambda a, b: math.hypot((a[0] - b[0]) * 110574, (a[1] - b[1]) * mx)
G, P = {}, {}; gor = set()
DJ = json.load(open(K + 'dar.json')); DAR = {tuple(q) for q in DJ['dar']}; KAPALI = {frozenset((tuple(q[:2]), tuple(q[2:]))) for q in DJ['kapali']} # tools/dar_yol.py
for f in glob.glob(K + 'paket/*.gz'):
    d = json.loads(gzip.open(f).read()); d = d['elements'] if isinstance(d, dict) else d
    for e in d:
        t = e.get('tags', {}); h = t.get('highway', '').replace('_link', '')
        if h not in AG or 'geometry' not in e: continue
        g = [(round(q['lat'], 6), round(q['lon'], 6)) for q in e['geometry']]
        for a, b in zip(g, g[1:]):
            if frozenset((a, b)) in KAPALI: continue
            w = m(a, b) * AG[h] * (6 if a in DAR and b in DAR else 1); G.setdefault(a, {})[b] = w; G.setdefault(b, {})
            if t.get('oneway') not in ('yes', 'true', True): G[b][a] = w
# ana ağ: en büyük karşılıklı ulaşılır küme (yaklaşık)
def git(s, G):
    g = {s}; l = [s]
    for a in l:
        for b in G[a]:
            if b not in g: g.add(b); l.append(b)
    return g
T = {a: {} for a in G}
for a in G:
    for b in G[a]: T[b][a] = 1
s = min(G, key=lambda a: m(a, (41.1262, 37.2854))); ana = git(s, G) & git(s, T); print(len(G), len(ana))
def yol(a, b):
    a, b = (min(ana, key=lambda q: m(q, x)) for x in (a, b)); D = {a: 0}; O = {}; h = [(0, a)]
    while h:
        d, q = heapq.heappop(h)
        if q == b: break
        if d > D[q]: continue
        for r, w in G[q].items():
            if d + w < D.get(r, 1e18): D[r] = d + w; O[r] = q; heapq.heappush(h, (d + w, r))
    o = [b]
    while o[-1] != a: o.append(O[o[-1]])
    return o[::-1]
C = {}
for ad, n in YOL.items():
    o = []
    for a, b in zip(n, n[1:]): o += yol(a, b)[1 if o else 0:]
    C[ad] = [list(q) for q in o]; print(ad, len(o), round(sum(m(a, b) for a, b in zip(o, o[1:]))), 'm; uçlar', [round(min(m(q, x) for q in o)) for x in n])
json.dump(C, open(K + 'rakip.json', 'w'), separators=(',', ':'))
