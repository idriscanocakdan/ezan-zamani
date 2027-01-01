# Oturan sokak kedisi: yumuşak birleşen kürelerden örülür. Çıktı: kedi.json (köşe, yön, renk, üçgen). Bütün biçim bizim.
import sys, json, numpy as np
from skimage.measure import marching_cubes
import fast_simplification as fs
A = 0.0045; lo = np.array([-.17, -.02, -.22]); n = [int(x) for x in np.array([.34, .48, .40]) / A]
G = np.stack(np.meshgrid(*[lo[i] + np.arange(n[i]) * A for i in range(3)], indexing='ij'), -1)
def kap(p, a, b, r0, r1):
    a, b = np.array(a), np.array(b); t = np.clip(((p - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1); return np.linalg.norm(p - a - t[..., None] * (b - a), axis=-1) - (r0 + (r1 - r0) * t)
def el(p, c, r): r = np.array(r); k = np.linalg.norm((p - c) / r, axis=-1); return (k - 1) * r.min()
def kat(a, b, k): h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h)
def kedi(p):
    q = p.copy(); q[..., 0] = np.abs(q[..., 0])
    d = el(p, [0, .10, -.065], [.083, .095, .10]); d = kat(d, kap(p, [0, .13, -.05], [0, .235, .03], .070, .046), .05)
    d = kat(d, kap(p, [0, .24, .03], [0, .305, .055], .040, .036), .03)
    d = kat(d, el(q, [.063, .068, -.015], [.036, .062, .075]), .02); d = kat(d, kap(q, [.062, .020, -.01], [.064, .017, .075], .02, .018), .015)
    d = kat(d, kap(q, [.034, .19, .055], [.030, .03, .085], .026, .017), .025); d = kat(d, el(q, [.030, .017, .098], [.02, .016, .026]), .012)
    d = kat(d, el(p, [0, .328, .075], [.061, .050, .052]), .014); d = kat(d, el(q, [.011, .309, .126], [.018, .0145, .018]), .012); d = kat(d, el(q, [.034, .314, .095], [.024, .022, .024]), .012)
    k = q.copy(); k[..., 2] = (k[..., 2] - .066) * 2.0 + .066; d = kat(d, kap(k, [.033, .355, .066], [.043, .408, .066], .024, .003), .008)
    y = [[0, .035, -.15], [.075, .022, -.155], [.115, .02, -.09], [.115, .018, -.01], [.085, .018, .055]]
    for i in range(4): d = kat(d, kap(p, y[i], y[i + 1], .019 - i * .0012, .018 - i * .0012), .012)
    return np.maximum(d, -p[..., 1] + .001)
v, f, _, _ = marching_cubes(kedi(G), 0); v = (v * A + lo).astype(np.float32)
v, f = fs.simplify(v, f.astype(np.int32), target_count=int(sys.argv[2]))
e = .001; N = np.stack([kedi(v + e * np.eye(3)[i]) - kedi(v - e * np.eye(3)[i]) for i in range(3)], -1); N /= np.linalg.norm(N, axis=1)[:, None] + 1e-9
if ((np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]) * N[f[:, 0]]).sum(1) > 0).mean() > .5: f = f[:, ::-1] # ön yüz saat yönünde
x, y, z = v.T; ss = lambda a, b, t: np.clip((t - a) / (b - a), 0, 1)
tuy = np.ones(len(v)); tuy *= 1 - .88 * ss(.075, .100, z) * ss(.28, .295, y) * ss(.066, .050, np.abs(x)); tuy *= 1 - .8 * ss(.355, .375, y); tuy *= .35 + .65 * ss(.02, .07, y) 
bey = np.maximum.reduce([ss(.035, .065, z) * ss(.11, .15, y) * ss(.30, .27, y) * ss(.040, .024, np.abs(x)), ss(.045, .025, y) * ss(.03, .05, z), ss(.322, .312, y) * ss(.112, .122, z)])
V, NN, C, F = v.tolist(), N.tolist(), np.stack([tuy, bey, 0 * x], 1).tolist(), f.tolist()
def kure(c, r, b, s=10):
    o = len(V)
    for i in range(s + 1):
        for j in range(s):
            a, t = np.pi * i / s, 2 * np.pi * j / s; u = np.array([np.sin(a) * np.cos(t), np.cos(a), np.sin(a) * np.sin(t)]); V.append((np.array(c) + u * r).tolist()); NN.append(u.tolist()); C.append([0, 0, b])
    for i in range(s):
        for j in range(s): a, b_, c_, d = o + i * s + j, o + i * s + (j + 1) % s, o + (i + 1) * s + j, o + (i + 1) * s + (j + 1) % s; F.extend([[a, c_, b_], [b_, c_, d]])
for s in (-1, 1): kure([s * .0275, .336, .1165], np.array([.0135, .0125, .0115]), 1.0)
kure([0, .3175, .1445], np.array([.0065, .0045, .005]), .7, 6)
json.dump({'v': np.round(V, 5).tolist(), 'n': np.round(NN, 3).tolist(), 'c': np.round(C, 3).tolist(), 'f': np.array(F).tolist(), 'k': len(v), 'kf': len(f)}, open(sys.argv[1], 'w')); print(len(V), len(F))
