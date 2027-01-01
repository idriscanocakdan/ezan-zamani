# Poly Haven (CC0) gökyüzü: güneş diski atılır, güneş ortaya (u=0.5) döndürülür, üst yarı karekökle sıkıştırılır
# python3 tools/gok.py <hdr klasörü> (mahalle-turu içinde)
import numpy as np,sys
from PIL import Image
def oku(f):
    b=open(f,'rb').read();i=b.index(b'\n\n')+2;j=b.index(b'\n',i);l=b[i:j].split();H,W=int(l[1]),int(l[3]);d=np.frombuffer(b,np.uint8,offset=j+1);o=np.zeros((H,W,4),np.uint8);p=0
    for y in range(H):
        p+=4
        for c in range(4):
            x=0
            while x<W:
                n=int(d[p]);p+=1
                if n>128: o[y,x:x+n-128,c]=d[p];p+=1;x+=n-128
                else: o[y,x:x+n,c]=d[p:p+n];p+=n;x+=n
    return o[...,:3]*np.ldexp(1.0,o[...,3].astype(int)-136)[...,None]
S=sys.argv[1]
for ad,k in(('43d_clear','acik'),('48d_partly_cloudy','parcali'),('overcast','kapali')):
    a=oku(f'{S}/kloofendal_{ad}_puresky.hdr');H,W,_=a.shape;L=a.mean(2)
    y,x=np.unravel_index(L.argmax(),L.shape);a=np.roll(a,W//2-x,1);u=a[:H//2+8]
    med=np.median(u.mean(2));u=u/med*0.5
    print(k,'güneş',x/W,90-y*180/H,'ortanca',med,'%99',np.percentile(u,99),u[H//2-6].mean(0),u[H//6].mean(0))
    u=np.minimum(u,4.0);im=Image.fromarray((np.sqrt(u/4.0)*255+0.5).clip(0,255).astype(np.uint8)).resize((2048,512),Image.LANCZOS);im.save(f'godot/gorsel/gok_{k}.jpg',quality=90)
