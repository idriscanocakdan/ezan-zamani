# Tek dal resminden (Poly Haven, CC0) sık, küçük yapraklı ağaç kartı üretir: arkadakiler koyu, öndekiler açık. python3 yaprak.py <dal.png> <çıktı.png>
import sys,math,random
import numpy as np
from PIL import Image
d=Image.open(sys.argv[1]).convert('RGBA');random.seed(4);N=1024;o=np.zeros((N,N,4),np.float32)
K=64
for i in range(K):
    t=i/K;s=int(N*random.uniform(.26,.36));q=d.resize((s,s),Image.LANCZOS).rotate(random.uniform(0,360),expand=True,resample=Image.BICUBIC);r=N*.40*math.sqrt(random.random());a=random.random()*math.tau
    x=int(N/2+r*math.cos(a)-q.width/2);y=int(N/2+r*math.sin(a)*.86-q.height/2);p=np.asarray(q,np.float32)/255
    x0,y0=max(x,0),max(y,0);x1,y1=min(x+q.width,N),min(y+q.height,N);p=p[y0-y:y1-y,x0-x:x1-x];al=(p[...,3:]>.5)*1.
    g=(.42+.62*t)*random.uniform(.86,1.14);ton=np.array([random.uniform(.86,1.16),1,random.uniform(.75,1.05)])
    b=o[y0:y1,x0:x1];b[...,:3]=b[...,:3]*(1-al)+p[...,:3]*g*ton*al;b[...,3:]=np.maximum(b[...,3:],al)
m=o[...,3:]>0;ort=(o[...,:3]*m).sum((0,1))/m.sum();o[...,:3]=np.where(m,o[...,:3],ort*.8) # kenarda açık hale kalmasın
print('doluluk',m.mean(),'renk',ort)
Image.fromarray((o.clip(0,1)*255).astype(np.uint8)).save(sys.argv[2],optimize=True)
