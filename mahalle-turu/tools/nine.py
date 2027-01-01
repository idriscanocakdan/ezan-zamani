"""Hacer Nine'nin yüzünü yaşlandırır (kaynaklar Rocketbox, MIT): python tools/nine.py <ham> <godot/model>"""
import sys, glob
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as G
ham, cik = sys.argv[1:3]; N = 1024
def ac(k, d): return np.asarray(Image.open(glob.glob(f'{ham}/{k}__*head_{d}.tga')[0]).convert('RGB').resize((N, N), Image.LANCZOS)).astype(float) / 255
h, hn, e, en = ac('Female_Adult_06', 'color'), ac('Female_Adult_06', 'normal'), ac('Male_Adult_03', 'color'), ac('Male_Adult_03', 'normal')
Y, X = np.mgrid[0:N, 0:N].astype(float)
m = np.clip(1.5 - np.hypot((X - 512) / 190, (Y - 315) / 215) * 1.5 + .35, 0, 1)
goz = np.ones((N, N)); agiz = np.exp(-(((X - 512) / 62) ** 2 + ((Y - 418) / 26) ** 2) ** 2)
for x in (440, 582): goz *= 1 - np.exp(-(((X - x) / 36) ** 2 + ((Y - 290) / 17) ** 2) ** 2)
# kırışık yükseklik haritası
yk = np.zeros((N, N)); R = np.random.default_rng(4)
def cizgi(p, kal, der):
    global yk
    p = np.array(p, float); t = np.linspace(0, 1, 90); n = len(p) - 1; c = np.zeros((90, 2))
    from math import comb
    for i in range(n + 1): c += comb(n, i) * (t ** i * (1 - t) ** (n - i))[:, None] * p[i]
    x0, y0 = np.maximum(c.min(0).astype(int) - 24, 0); x1, y1 = c.max(0).astype(int) + 24
    gx, gy = X[y0:y1, x0:x1], Y[y0:y1, x0:x1]; d = np.min(np.hypot(gx[..., None] - c[:, 0], gy[..., None] - c[:, 1]) + (1 - np.sin(np.pi * t)) * kal * 1.6, -1)
    yk[y0:y1, x0:x1] -= der * np.exp(-(d / kal) ** 2)
for i, y in enumerate((172, 190, 207, 223)): cizgi([(400 + R.integers(-8, 8), y + 6), (460, y - 9), (560, y - 9), (624 + R.integers(-8, 8), y + 6)], 3.6, .75)
for s in (-1, 1):
    f = lambda x, y: (512 + s * x, y)
    cizgi([f(38, 345), f(66, 375), f(84, 410), f(78, 450)], 7, 1.5)       # burun kanadından ağız köşesine
    cizgi([f(70, 430), f(82, 455), f(74, 485)], 5, 1.0)
    for k in range(5): cizgi([f(118, 286 + k * 5), f(138, 278 + k * 12), f(160 + k % 2 * 8, 264 + k * 19)], 3, .85)  # göz kenarı
    for k in range(3): cizgi([f(36 + k * 4, 312 + k * 9), f(72, 326 + k * 10), f(108, 308 + k * 10)], 4, .9)  # göz altı
    cizgi([f(9, 240), f(13, 256), f(8, 274)], 3, .9)
    for k in range(4): cizgi([f(112 + k * 13, 360), f(122 + k * 14, 400), f(112 + k * 13, 445)], 4, .45)
    cizgi([f(20, 480), f(70, 500), f(130, 470)], 6, .7)
for k in range(9): x = 470 + k * 10.5; cizgi([(x, 393), (x + (k - 4) * .6, 401), (x + (k - 4), 408)], 2.2, .7)
yk = G(yk, .8) + G(R.normal(0, 1, (N, N)), 1.3) * .22
# renk
ince = (e - G(e, (11, 11, 0))) * 1.5
t = G(h, (7, 7, 0)) * .45 + h * .55
t = t * np.array([1.02, .96, .92]) + ince * .8
t += (yk * .075)[..., None] * np.array([.9, 1.05, 1.1])
lek = np.clip(G(R.normal(0, 1, (N, N)), 5) * 11 - 1.1, 0, 1); t *= 1 - .16 * lek[..., None] * np.array([.6, 1, 1.2])
kas = np.zeros((N, N))
for s in (-1, 1): kas += np.exp(-(((X - (512 + s * 68)) / 52) ** 2 + ((Y - 253) / 17) ** 2) ** 2)
gri = t.mean(-1, keepdims=True); t = t + (gri * .55 + .30 - t) * (np.clip((.42 - h.mean(-1)) * 5, 0, 1) * kas)[..., None]
t = t + (t.mean(-1, keepdims=True) * np.array([1.18, .93, .88]) - t) * (agiz * .6)[..., None]
M = (m * goz)[..., None]; c = h + (t - h) * M
Image.fromarray((np.clip(c, 0, 1) * 255).astype('uint8')).save(cik + '/hacer_head_color.jpg', quality=92)
gy, gx = np.gradient(yk); nn = hn * 2 - 1; ee = en * 2 - 1
nn[..., 0] += (ee[..., 0] * .55 - gx * 1.25) * m * goz; nn[..., 1] += (ee[..., 1] * .55 + gy * 1.25) * m * goz
nn /= np.linalg.norm(nn, axis=-1, keepdims=True)
Image.fromarray(((nn * .5 + .5) * 255).astype('uint8')).save(cik + '/hacer_head_normal.jpg', quality=94)
