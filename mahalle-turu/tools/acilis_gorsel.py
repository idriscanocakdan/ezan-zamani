# Oyun görüntülerini ve karakterleri açılış için az renkli afiş diline çevirir. Kaynakların hepsi oyunun kendi görüntüsü.
import sys, numpy as np
from PIL import Image, ImageFilter
from scipy.ndimage import uniform_filter
S, O, KAR = sys.argv[1:4]
P = {'gun': ['#1a1440', '#5b2167', '#c93a6b', '#ff7f4f', '#ffd27a'], 'deniz': ['#0d1f4a', '#14507f', '#1f9aa6', '#7fd6c2', '#fff0c4'], 'gece': ['#090b22', '#1c1f52', '#4a2a78', '#b0407f', '#ff9a5c']}
def renk(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float)
def boya(g, pal, es): # eşikler görüntünün kendi dağılımından gelir
    k = np.stack([renk(c) for c in P[pal]]); return k[np.digitize(g, es)].astype('uint8')
def sahne(ad, kay, pal, kutu=None):
    x = Image.open(S + '/' + kay + '.png').convert('RGB')
    if kutu: x = x.crop(kutu)
    x = x.resize((2560, int(2560 * x.height / x.width)), Image.LANCZOS).filter(ImageFilter.MedianFilter(7)).convert('L').filter(ImageFilter.GaussianBlur(2))
    g = np.asarray(x, float); c = Image.fromarray(boya(g, pal, np.percentile(g, [14, 36, 60, 82]))).resize((1280, int(1280 * x.height / x.width)), Image.LANCZOS)
    c.save(f'{O}/acilis_{ad}.jpg', quality=84)
def kisi(ad, kay, pal):
    x = Image.open(f'{S}/po_{kay}.png'); a = np.asarray(x.getchannel('A'), float); g = np.asarray(x.convert('RGB').convert('L').filter(ImageFilter.MedianFilter(7)).filter(ImageFilter.GaussianBlur(2.2)), float)
    ic = a > 128; w = ic.astype(float); bl = lambda v: uniform_filter(v, 76)
    yer = bl(g * w) / np.maximum(bl(w), .02); g = .45 * g + .55 * g[ic].mean() + 1.5 * (g - yer) # yerel karşıtlık: yüz hatları kaybolmasın
    e = np.percentile(g[ic], [22, 42, 62, 84]); c = Image.fromarray(boya(g, pal, e)).convert('RGBA'); m = Image.fromarray(np.where(ic, 255, 0).astype('uint8')).filter(ImageFilter.GaussianBlur(1.2)); c.putalpha(m)
    c = c.crop(m.getbbox()); c = c.resize((int(560 * c.width / c.height), 560), Image.LANCZOS); c.quantize(64, method=Image.Quantize.FASTOCTREE).save(f'{O}/acilis_{ad}.png')
sahne('sahil', 'm1', 'gun', (200, 60, 1600, 720)); sahne('yokus', 'm3', 'gun', (150, 45, 1600, 720)); sahne('cinar', 'm4', 'deniz'); sahne('cam', 'n1', 'deniz')
for a, k, p in (('deniz_e', 'deniz_e', 'gun'), ('deniz_k', 'deniz_k', 'gun'), ('hacer', 'hacer', 'deniz'), ('temel', 'temel', 'gun'), ('fadime', 'fadime', 'deniz'), ('dursun', 'dursun', 'gun'), ('karayel', KAR, 'gece')): kisi(a, k, p)
