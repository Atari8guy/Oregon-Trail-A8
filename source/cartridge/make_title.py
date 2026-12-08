from PIL import Image
import numpy as np
from pathlib import Path
im=np.array(Image.open('title_reference.png').convert('RGB')); w=im.min(2)>200
p=np.zeros((24,320),dtype=bool);p[:,21:300]=w[8:56:2,::2]
b=np.packbits(p).tobytes(); n=len(b);cost=[9999]*(n+1);cost[n]=0;opts={}
for i in range(n-1,-1,-1):
 for l in range(1,min(127,n-i)+1):
  c=1+l+cost[i+l]
  if c<cost[i]:cost[i]=c;opts[i]=(0,l,0)
 for d in range(1,min(i,255)+1):
  l=0
  while l<min(130,n-i) and b[i+l]==b[i+l-d]:l+=1
  for m in range(3,l+1):
   c=2+cost[i+m]
   if c<cost[i]:cost[i]=c;opts[i]=(1,m,d)
i=0;out=bytearray()
while i<n:
 t,l,d=opts[i]
 if t:out.extend([128+l-3,d])
 else:out.append(l);out.extend(b[i:i+l])
 i+=l
out.append(0);assert len(out)<=384
Path('title_logo.bin').write_bytes(out.ljust(384,b'\0'));Path('title_bitmap.bin').write_bytes(b)
print(len(out))
