"""Rocketbox (MIT) dokularını küçültür: python tools/karakter_doku.py <ham klasörü> <godot/model>"""
import sys, re, glob, os
from PIL import Image
from concurrent.futures import ThreadPoolExecutor
ham, cik = sys.argv[1:3]
K = dict(re.findall(r'"(\w+_\d\d)": "(\w+)"', open(os.path.dirname(os.path.abspath(__file__)) + '/karakter.gd').read()))
def yap(f):
    k, d = os.path.basename(f)[:-4].split('__'); d = d.split('_', 1)[1]; bas = K.get(k)
    if not bas: return
    im = Image.open(f); ana = bas in ('deniz_e', 'deniz_k', 'hacer', 'temel', 'cemal', 'rifat', 'dursun', 'fadime', 'e2'); n = 'normal' in d
    b = (512 if n else 1024) if ana else (256 if n else 512) # sokaktakiler uzaktan görünür
    if 'opacity' in d: b = 512 if ana else 256
    im = im.resize((b, b * im.height // im.width), Image.LANCZOS)
    if 'opacity' in d or im.mode == 'RGBA' and im.getextrema()[3][0] < 200: im.save(f'{cik}/{bas}_{d}.png', optimize=True)
    else: im.convert('RGB').save(f'{cik}/{bas}_{d}.jpg', quality=93 if n else 90)
with ThreadPoolExecutor(4) as p: list(p.map(yap, sorted(glob.glob(ham + '/*.tga'))))
