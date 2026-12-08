import re,numpy as np
from pathlib import Path
s=Path('hunt.asm').read_text()
def get(l):return [int(x) for x in re.search(r'^'+l+r':\n((?:\.byte .*\n)+)',s,re.M)[1].replace('.byte ','').replace('\n',',').strip(',').split(',')]
def atlas(m=False):
 a={0:np.zeros((8,4),np.uint8)}
 for l in ['hfontcommon']+(['hmountainfont'] if m else []):
  v=get(l)
  for i in range(0,len(v)-1,5):
   c,*r=v[i:i+5]; rows=[]
   for b in r:
    if c&128:rows.extend([[b>>6,(b>>4)&3,(b>>2)&3,b&3]]*2)
    else:rows.extend([[2*((n>>(3-k))&1) for k in range(4)] for n in [b>>4,b&15]])
   a[(c&127)|128]=np.array(rows,np.uint8)
 return a
def maps(m=False):
 a=np.array(get('hspritemap')).reshape(16,16).copy()
 if m:
  for j,i in enumerate([9,13,15,0]):a[i]=get('hbearmap')[16*j:16*j+16]
 return a
def decode(mp,a):return np.vstack([np.hstack([a[c] for c in mp[i:i+4]]) for i in range(0,16,4)])
if __name__=='__main__':
 for m in [False,True]:
  a=atlas(m);mp=maps(m)
  for i in ([2,3,4,6,8,10,11,12,5,7,14,9,15] if not m else [9,15]):
   print('mount',m,'sprite',i,mp[i]); print('\n'.join(''.join('#' if x else '.' for x in r) for r in decode(mp[i],a)))
