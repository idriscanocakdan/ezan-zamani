# Ayak sesi üretir: python3 tools/adim.py (mahalle-turu içinde). Kayıt değil, hesapla yapılır.
import wave
import numpy as np
SR=22050;r=np.random.default_rng(5);n=int(SR*.16);t=np.arange(n)/SR
def suz(x,a,b):
    f=np.fft.rfft(x);w=np.fft.rfftfreq(len(x),1/SR);return np.fft.irfft(f*np.exp(-((np.log(w+1)-np.log((a*b)**.5))/np.log(b/a)*1.6)**2),len(x))
topuk=suz(r.normal(0,1,n),90,420)*np.exp(-t*55);taban=suz(r.normal(0,1,n),900,4200)*np.exp(-np.abs(t-.028)*70)*.45
x=topuk/np.abs(topuk).max()+taban/np.abs(taban).max()*.35;x*=np.minimum(1,t/.002);x=x/np.abs(x).max()*.8
with wave.open('godot/ses/adim.wav','wb') as w: w.setparams((1,2,SR,0,'NONE',''));w.writeframes((x*32767).astype('<i2').tobytes())
