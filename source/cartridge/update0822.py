"""Targeted map palette and foreground engraving patch; preserve other artwork."""
from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np
from map_art import font
R=Path(__file__).parent
names=['B FORD','E KIM','H JORDAN']

def compress(b):
 # Optimal PackBits packet selection (including 2-byte runs).
 n=len(b);cost=[0]*(n+1);choice=[None]*n
 for i in range(n-1,-1,-1):
  best,k=min((1+k+cost[i+k],k) for k in range(1,min(128,n-i)+1));run=1
  while run<min(128,n-i) and b[i+run]==b[i]:run+=1
  for j in range(2,run+1):
   if 2+cost[i+j]<best:best,k=2+cost[i+j],-j
  cost[i]=best;choice[i]=k
 o=bytearray();i=0
 while i<n:
  k=choice[i]
  if k<0:o.extend((257+k,b[i]));i-=k
  else:o.append(k-1);o.extend(b[i:i+k]);i+=k
 o.append(128);return bytes(o)

def repack(i,b):
 a=compress(b[128:3328]);c=compress(b[3328:]);data=b[:128]+a+c
 size=(R/f'packed{i}.bin').stat().st_size
 assert len(data)<=size,(i,len(data),size)
 (R/f'asset{i}.bin').write_bytes(b)
 (R/f'packed{i}.bin').write_bytes(data.ljust(size,b'\0'))
 print(i,len(data),size)

b=bytearray((R/'asset17.bin').read_bytes())
assert all(((v>>s)&3)!=3 for v in b[128:] for s in (0,2,4,6))
for n in range(3,80,4):b[n]=0x48
repack(17,bytes(b))
b=bytearray((R/'asset6.bin').read_bytes());p=np.frombuffer(b[128:],np.uint8);q=np.stack([p>>6,(p>>4)&3,(p>>2)&3,p&3],-1).reshape(160,160)
# white is PF0/index 1 in bands 14..16. No changes to the main rock or other bands.
assert all(b[y//8*4+1]==14 for y in range(112,136))
im=Image.fromarray(q.copy());d=ImageDraw.Draw(im)
d.polygon([(104,134),(104,124),(108,117),(116,113),(140,112),(148,116),(152,124),(152,135),(108,135)],fill=1,outline=0)
# Small engraved edge marks, no dithering over lettering.
for row,name in enumerate(names):
 x=130-(len(name)*4-1)//2;y=116+row*6
 for ch in name:
  for j,r in enumerate(font[ch].split()):
   for k,v in enumerate(r):
    if v=='1':d.point((x+k,y+j),fill=0)
  x+=4
q=np.array(im);b[128:]=((q[:,0::4]<<6)|(q[:,1::4]<<4)|(q[:,2::4]<<2)|q[:,3::4]).tobytes();repack(6,bytes(b))
cols={0:(0,0,0),14:(244,244,244),0x9a:(90,160,245),0xca:(30,190,100),0x36:(163,91,26),0x3a:(235,150,88),0x08:(138,138,138),0x0a:(181,181,181),0x48:(220,62,64)}
pal=np.array(list(b[:80])).reshape(20,4);c=pal[np.arange(160)[:,None]//8,q];rgb=np.zeros((160,160,3),np.uint8)
for k in np.unique(c):rgb[c==k]=cols[k]
Image.fromarray(rgb).resize((960,560),Image.Resampling.NEAREST).save(R.parent/'Oregon_Trail_A8_v0822_rock_preview.png')
