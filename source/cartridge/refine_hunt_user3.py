from pathlib import Path
from collections import Counter
from PIL import Image
import numpy as np,re
hunt_path=Path('hunt.asm')
orig_text=hunt_path.read_text()
mountain_block=re.search(r'(hmountainfont:\n(?:\.byte [^\n]+\n)+)',orig_text).group(1)
orig=Path('hunt_original_tiles.bin').read_bytes()

def decode(i):
 return [[(orig[i*32+(y//8*2+x//4)*8+y%8]>>(6-2*(x%4)))&3 for x in range(8)] for y in range(16)]
reserve={ord(c)-32 for c in ' ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:.-+/!?'}

def sil(path,w,h):
 im=Image.open(path).convert('L')
 bw=im.point(lambda v:255 if v>40 else 0)
 im=bw.crop(bw.getbbox())
 sw,sh=im.size
 scale=min(w/sw,h/sh)
 nw,nh=max(1,round(sw*scale)),max(1,round(sh*scale))
 im=im.resize((nw,nh),Image.Resampling.NEAREST)
 a=(np.array(im)>127).astype(np.uint8)*2
 out=np.zeros((32,16),np.uint8)
 out[32-nh:, (16-nw)//2:(16-nw)//2+nw]=a
 return out

def hunter_pose(box,w):
 im=Image.open('hunter_reference.png').convert('RGB').crop(box)
 a=np.asarray(im); m=Image.fromarray(np.uint8((a.min(2)>170)*255))
 h=32
 m=np.array(m.resize((w,h),Image.Resampling.BOX))>=100
 out=np.zeros((32,16),np.uint8);out[32-h:,(16-w)//2:(16-w)//2+w]=m*2
 return out

def shape(rows):
 a=np.zeros((32,16),np.uint8);a[-len(rows):]=[[2 if c=='#' else 0 for c in r] for r in rows];return a

base=[np.repeat(np.repeat(np.array(decode(i),np.uint8),2,0),2,1) for i in range(16)]
for (x0,x1),i in zip([(18,46),(68,106),(134,170),(191,225),(236,264),(285,319),(340,376),(404,442)],[2,3,4,6,8,10,11,12]):
 base[i]=hunter_pose((x0,14,x1,62), min(16,max(8,round((x1-x0)/2))))
# user animal silhouettes
base[5]=sil('/mnt/data/ghostwriter_images/context/948927cf-c8ba-530d-975a-5a21ac55e61d.webp',14,18) # rabbit
base[7]=sil('/mnt/data/ghostwriter_images/context/9735da8b-da22-5627-8be7-b715e046da21.png',16,14)  # deer
base[14]=base[7][:,::-1].copy()
base[9]=sil('/mnt/data/ghostwriter_images/context/17a5e3a0-0d11-5435-9ef3-e81e6608420a.png',16,12) # plains big game
base[15]=base[9][:,::-1].copy()
base[13]=shape([
'................','................','................','....##....##....','..############..','.##############.','####..####..####','################','.##############.','..############..','....###..###....','.....##..##.....','......####......','.......##.......','................','................'])
# tree terrain unchanged; blocker 196 becomes a rock instead of brush.
terrain=[[
'0000011000000000','0001111110010000','0011111111111000','0111111111111100','1111111111111110','0111111111111111','0011111311111100','0111113311111000','0011133311110000','0000133331100000','0000033300000000','0000033300000000','0000033300000000','0000333300000000','0003333330000000','0000000000000000'],[
'0000000000000000','0000000000000000','0000001100000000','0000111111000000','0001111111100000','0011333331110000','0113333333311000','0113333333331000','0113333333331000','0011333333311000','0001111111100000','0000111111000000','0000001100000000','0000000000000000','0000000000000000','0000000000000000']]
for i,rows in enumerate(terrain): base[i]=np.repeat(np.array([[int(c) for c in r] for r in rows],np.uint8),2,0)
mount=[a.copy() for a in base]
mount[9]=sil('/mnt/data/ghostwriter_images/context/fd34ce2a-4eca-5dcb-a611-21b19876c3f0.webp',16,16)
mount[15]=mount[9][:,::-1].copy()
mount[0]=np.repeat(np.array([[int(c) for c in r] for r in [
'0000011000000000','0000111100000000','0001111110000000','0011111111000000','0111111111100000','0000011000000000','0000011000000000','0000111100000000','0001111110000000','0011111111000000','0111111111100000','1111111111110000','0000011000000000','0000011000000000','0000011000000000','0003333333000000']],np.uint8),2,0)

def tiles(a): return [bytes(a[y:y+8,x:x+4].ravel()) for y in range(0,32,8) for x in range(0,16,4)]
zero=bytes(32)
B=[tiles(a) for a in base]; M=[tiles(a) for a in mount]
terrainset=set(B[0]+B[1]+M[0])-{zero}
counts=Counter(t for m in (B,M) for i,ts in enumerate(m) if i>=2 for t in ts if t!=zero)
free=[i for i in range(1,128) if i not in reserve]
bullet=free.pop(); patterns=sorted(counts)
a=np.array([list(t) for t in patterns],dtype=np.int8)>0
D=np.count_nonzero(a[:,None,:]!=a[None,:,:],axis=2).astype(float)
D += 0.15*np.abs(a.sum(1)[:,None]-a.sum(1)[None,:])
w=np.array([counts[t] for t in patterns]); n=len(patterns); chosen=list(range(n))
k=len(free)-len(terrainset)
while len(chosen)>k:
 ds=D[:,chosen]; order=np.argsort(ds,axis=1); first=order[:,0]; second=order[:,1]
 delta=ds[np.arange(n),second]-ds[np.arange(n),first]
 cost=np.bincount(first,weights=delta*w,minlength=len(chosen)); chosen.pop(int(np.argmin(cost)))
sel=[patterns[i] for i in chosen]
nearest={t:sel[int(np.argmin(D[i,chosen]))] for i,t in enumerate(patterns)}
alltiles=sorted(terrainset)+sel; d=dict(zip(alltiles,free)); d[zero]=0

def packrow(r): return sum(v<<(6-2*j) for j,v in enumerate(r))
entries=[]
for t in alltiles:
 a=np.array(list(t)).reshape(8,4)
 if t in terrainset:
  entries += [d[t]|128,*[packrow(r) for r in a[::2]]]
 else:
  ns=[sum(int(v!=0)<<(3-j) for j,v in enumerate(r)) for r in a]
  entries += [d[t], *[ns[j]*16+ns[j+1] for j in range(0,8,2)]]
entries += [0]

def spritecode(ts):
 out=[]
 for t in ts:
  if t==zero: out.append(0)
  elif t in terrainset: out.append(d[t]|128)
  else: out.append(d[nearest[t]])
 return out

def emit(label,v): return label+':\n'+''.join('.byte '+','.join(map(str,v[i:i+16]))+'\n' for i in range(0,len(v),16))
newblock='; GENERATED SCALED TILES\n'+emit('hfontcommon',entries)+emit('hspritemap',sum([spritecode(ts) for ts in B],[]))+emit('hbearmap',spritecode(M[9])+spritecode(M[13])+spritecode(M[15])+spritecode(M[0]))+mountain_block+f'HBULLETCHAR = {bullet}\n'
hunt_path.write_text(orig_text.split('; GENERATED SCALED TILES\n')[0]+newblock)
print('generated user hunting art with rock terrain')
