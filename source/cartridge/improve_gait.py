from inspect_sprites import *
from scipy.ndimage import label
from itertools import product
# Select existing glyphs whose feet stay connected to the unchanged body.
p=Path('trail.asm');s=p.read_text()
for mountain,tag in [(False,'huntgaitplains'),(True,'huntgaitmount')]:
 at=atlas(mountain);ma=maps(mountain); table=np.array([int(x) for x in re.search(r'^'+tag+r':\n((?:\.byte .*\n)+)',s,re.M)[1].replace('.byte ','').replace('\n',',').strip(',').split(',')]).reshape(16,4)
 legal=[k for k,v in at.items() if set(v.ravel())<={0,2}]
 for i in [5,7,14,9,15]:
  old=decode(ma[i],at)!=0; tgt=np.hstack([at[k] for k in table[i]])!=0
  opts=[]
  for j in range(4):
   a=tgt[:,4*j:4*j+4];opts.append(sorted(legal,key=lambda k:np.count_nonzero(a!=(at[k]!=0)))[:7])
  best=None
  for combo in product(*opts):
   if np.array_equal(combo,ma[i,12:]):continue
   new=np.hstack([at[k] for k in combo])!=0
   whole=np.vstack([old[:24],new]); lab,n=label(whole,np.ones((3,3))); sizes=np.bincount(lab.ravel()); sizes[0]=0
   # Minimize disconnected ink (including detached feet) and keep the alternate stride.
   disconnected=int(sizes.sum()-sizes.max())
   changed=np.count_nonzero(new!=old[24:]);cost=np.count_nonzero(new!=tgt)+4*disconnected+max(0,9-changed)*3
   if best is None or cost<best[0]:best=(cost,combo,disconnected,changed)
  table[i]=best[1];print(tag,i,best)
 out=tag+':\n'+''.join('.byte '+','.join(map(str,table.ravel()[i:i+16]))+'\n' for i in range(0,64,16))
 s=re.sub(r'^'+tag+r':\n(?:\.byte .*\n)+',out,s,flags=re.M)
p.write_text(s)
