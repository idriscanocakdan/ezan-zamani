# Açılış müziği: 7/8 horon ritminde davul, bas ve kemençe. Ezgi ve sesler baştan sona bizim, örnek kayıt yok.
import numpy as np, sys
from scipy.signal import butter, sosfilt
SR = 32000; E = .17; B = 7 * E; BAR = 19; N = int((BAR * B + 2.2) * SR); o = np.zeros(N); R = np.random.default_rng(5)
def koy(t, x, g=1.0): i = int(t * SR); n = min(len(x), N - i); o[i:i + n] += x[:n] * g
f = lambda m: 440 * 2 ** ((m - 69) / 12)
def sz(x, a, b, k='band'): return sosfilt(butter(2, [a, b] if k == 'band' else a, k, fs=SR, output='sos'), x)
def yay(m, sure, g=1.0, kay=0): # yaylı ses: testere dişi + titreme + gövde
    t = np.arange(int(sure * SR)) / SR; h = f(m) * 2 ** ((.18 * np.sin(2 * np.pi * 6.1 * t) * np.clip(t * 5 - .4, 0, 1) - kay * np.exp(-t * 28)) / 12); p = 2 * np.pi * np.cumsum(h) / SR
    x = sum(np.sin(p * k) / k ** .85 * (1.25 if k in (3, 4, 6) else 1) for k in range(1, 12) if h.max() * k < SR / 2.2); x += R.normal(0, .12, len(t)) * np.exp(-t * 9)
    return x * np.minimum(1, t / .018) * np.minimum(1, (sure - t) / .03) * (1 - .25 * t / sure) * g
def davul(g=1): t = np.arange(int(.42 * SR)) / SR; return (np.sin(2 * np.pi * (62 * t + 5 * (1 - np.exp(-t * 32)))) * np.exp(-t * 8) + .35 * R.normal(0, 1, len(t)) * np.exp(-t * 90)) * g
def cubuk(g=1): t = np.arange(int(.09 * SR)) / SR; return sz(R.normal(0, 1, len(t)), 1800, 7000) * np.exp(-t * 55) * g
def bas(m, s): t = np.arange(int(s * SR)) / SR; x = sum(np.sin(2 * np.pi * f(m) * k * t) / k for k in range(1, 9)); return sz(x, 900, 0, 'low') * np.minimum(1, t / .006) * np.exp(-t * 3.2) * np.minimum(1, (s - t) / .01)
def ped(ms, s): t = np.arange(int(s * SR)) / SR; x = sum(np.sin(2 * np.pi * f(m) * (1 + d) * k * t) / k ** 1.3 for m in ms for d in (-.003, .003) for k in range(1, 6)); return x * np.minimum(1, t / .5) * np.minimum(1, (s - t) / .5)
# re hüseyni: 2+2+3
M = [[(0, 2, 74), (2, 1, 72), (3, 1, 74), (4, 3, 77)], [(0, 1, 76), (1, 1, 74), (2, 2, 72), (4, 1, 74), (5, 1, 72), (6, 1, 69)], [(0, 1, 69), (1, 1, 72), (2, 1, 74), (3, 1, 76), (4, 2, 77), (6, 1, 79)], [(0, 2, 76), (2, 1, 74), (3, 1, 72), (4, 3, 74)]]
K = [50, 48, 53, 50]
for b in range(18):
    t = b * B; son = b >= 16; gir = b < 2; kara = b in (14, 15)
    for a, l, m in M[b % 4]:
        if kara: break
        for d, g in ((0, 1), (-5, .55)): koy(t + a * E, yay(m + d, l * E * .97, .17 if not gir else .13, .6 if a == 0 else .15), g)
    if kara and b == 14: koy(t, yay(62, 2 * B, .2)); koy(t, yay(63, 2 * B, .10)) # Karayel: gergin tek ses
    if not gir:
        for a, g in ((0, 1.0), (2, .6), (4, .85)): koy(t + a * E, davul(g * .75))
        if not kara:
            for a in range(7): koy(t + a * E, cubuk(.55 if a in (1, 3, 5, 6) else .3))
            for a in (0, 2, 4, 5): koy(t + a * E, bas(K[b % 4] - 12 + (12 if a == 5 else 0), E * 1.5), .28)
    if b % 2 == 0: koy(t, ped([K[b % 4] + 12, K[b % 4] + 19], 2 * B + .4), .022)
for a in range(6): koy(16 * B - (6 - a) * E / 2, davul(.35 + .1 * a)) # başlığa giriş
t = 18 * B; koy(t, davul(1.2)); koy(t, bas(38, 1.8), .5)
for m in (62, 69, 74): koy(t, yay(m, 2.4, .13))
d = int(.19 * SR)
for k, g in ((1, .24), (2, .11), (3, .05)): x = np.zeros(N); x[k * d:] = o[:N - k * d]; o += sz(x, 300, 5000) * g
o[-int(.9 * SR):] *= np.linspace(1, 0, int(.9 * SR)); o = np.tanh(o / np.abs(o).max() * 2.2) * .8
import wave; w = wave.open(sys.argv[1], 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((o * 32767).astype('<i2').tobytes()); w.close(); print(N / SR, 's', BAR * B)
