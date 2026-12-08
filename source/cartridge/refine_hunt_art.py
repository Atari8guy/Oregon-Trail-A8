"""Build native 16x32 hunting art with a bounded shared character atlas.
Mono glyphs store eight independently drawn rows as four packed nibble pairs.
Terrain retains four 2-bit rows per glyph, expanded vertically by the loader.
"""
from pathlib import Path
from collections import Counter
from PIL import Image,ImageDraw
import numpy as np
# Original four-tile graphics retained as the baseline for non-reference art.
orig=Path('hunt_original_tiles.bin').read_bytes()
def decode(i):
 return [[(orig[i*32+(y//8*2+x//4)*8+y%8]>>(6-2*(x%4)))&3 for x in range(8)] for y in range(16)]
reserve={ord(c)-32 for c in ' ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:.-+/'}

def ref(file,box,w,h):
 im=Image.open(file).convert('RGB').crop(box)
 a=np.asarray(im); m=Image.fromarray(np.uint8((a.min(2)>170)*255))
 m=np.array(m.resize((w,h),Image.Resampling.BOX))>=100
 out=np.zeros((32,16),np.uint8);out[32-h:,(16-w)//2:(16-w)//2+w]=m*2
 return out
# Match original directional poses, but resample the supplied reference directly
# at the new resolution instead of duplicating the old 8x16 pixels.
base=[np.repeat(np.repeat(np.array(decode(i),np.uint8),2,0),2,1) for i in range(16)]
for (x0,x1),i in zip([(18,46),(68,106),(134,170),(191,225),(236,264),(285,319),(340,376),(404,442)],[2,3,4,6,8,10,11,12]):
 base[i]=ref('hunter_reference.png',(x0,14,x1,62),min(16,max(8,round((x1-x0)/2))),32)
base[7]=ref('animals_reference.png',(44,206,96,242),16,20)
base[14]=base[7][:,::-1].copy()
base[15]=ref('animals_reference.png',(330,109,388,145),16,20)
base[9]=base[15][:,::-1].copy()
# Deliberate native-resolution rabbit silhouette, ears and distinct feet.
def shape(rows):
 a=np.zeros((32,16),np.uint8);a[-len(rows):]=[[2 if c=='#' else 0 for c in r] for r in rows];return a
base[5]=shape([
'..........#..#..','..........#.#...','..........###...','..........##....','.........####...','.........####...','..#.....######..','.###...########.','..############..','...##########...','....########....','.....#######....','....###..###....','...###....###...','...##......###..','................'])
base[13]=shape([
'................','................','................','....##....##....','..############..','.##############.','####..####..####','################','.##############.','..############..','....###..###....','.....##..##.....','......####......','.......##.......','................','................'])
# Larger tree and shrub: branching trunk and irregular layered foliage.
# Render at 16x16 half-height for economical multicolour storage.
terrain=[[
'0000011000000000','0001111110010000','0011111111111000','0111111111111100','1111111111111110','0111111111111111','0011111311111100','0111113311111000','0011133311110000','0000133331100000','0000033300000000','0000033300000000','0000033300000000','0000333300000000','0003333330000000','0000000000000000'],[
'0000000000000000','0000000000000000','0000000000000000','0000000000000000','0000000000000000','0000000000000000','0000000000000000','0000100001000000','0010110011100100','0111110111111100','1111111111111110','0111111111111111','0011131113111100','0001333333100000','0000000000000000','0000000000000000']]
for i,rows in enumerate(terrain):base[i]=np.repeat(np.array([[int(c) for c in r] for r in rows],np.uint8),2,0)
mount=[a.copy() for a in base]
mount[9]=shape([
'................','................','................','................','..##............','.####...........','.#####..........','######..####....','################','################','.###############','..#############.','..############..','..####..#####...','..###....####...','..###....###....','..##.....###....','..##.....##.....','................'])
mount[15]=mount[9][:,::-1].copy()
mount[13]=shape(['................','................','..###...........','.#####.####.....','##############..','################','.###############','..############..','...####..#####..','................'])
# Build exact 4x8 tiles, then constrain monochrome glyph dictionary by merging
# low-impact patterns. Keep all terrain tiles exactly intact. Use Hamming error
# with an extra penalty for dropping isolated ink on a sparse detail.
def tiles(a):return [bytes(a[y:y+8,x:x+4].ravel()) for y in range(0,32,8) for x in range(0,16,4)]
zero=bytes(32)
B=[tiles(a) for a in base];M=[tiles(a) for a in mount]
terrainset=set(B[0]+B[1])-{zero}
counts=Counter(t for m in (B,M) for i,ts in enumerate(m) if i>=2 for t in ts if t!=zero)
# reserve exact blank, letter/digit/punctuation HUD glyphs, bullet.
free=[i for i in range(1,128) if i not in reserve];bullet=free.pop()
# Shared glyphs across both regions avoids additional region-specific data. More
# patterns possible by letting noncommon region-specific glyphs reuse slots.
commoncounts=Counter(t for i,ts in enumerate(B) if i not in (0,1,9,13,15) for t in ts if t!=zero)
common=list(sorted(commoncounts)); region=[Counter(t for i in (9,13,15) for t in v[i] if t!=zero and t not in commoncounts) for v in (B,M)]
# Select medoids for all patterns; use weighted pairwise error, never replace a
# nonempty tile with empty (keeps narrow rifle/limb pixels).
patterns=sorted(counts);a=np.array([list(t) for t in patterns],dtype=np.int8)>0
D=np.count_nonzero(a[:,None,:]!=a[None,:,:],axis=2).astype(float)
# Penalize disappearing fine strokes more than small contour changes.
D+=0.15*np.abs(a.sum(1)[:,None]-a.sum(1)[None,:])
w=np.array([counts[t] for t in patterns]);n=len(patterns);chosen=list(range(n));best=np.zeros(n)
# Greedily remove least costly medoid. Shared dictionary uses available slots.
k=len(free)-len(terrainset)
while len(chosen)>k:
 ds=D[:,chosen]; order=np.argsort(ds,axis=1);first=order[:,0]; second=order[:,1]; delta=ds[np.arange(n),second]-ds[np.arange(n),first]
 cost=np.bincount(first,weights=delta*w,minlength=len(chosen));chosen.pop(int(np.argmin(cost)))
sel=[patterns[i] for i in chosen]; nearest={t:sel[int(np.argmin(D[i,chosen]))] for i,t in enumerate(patterns)}
print('Exact mono tiles',len(patterns),'retained',len(sel),'terrain',len(terrainset),'weighted changed pixels',int(sum(w[i]*D[i,chosen].min() for i in range(n))))
# Allocate all terrain and mono glyphs. Terrain flag in high bit of glyph record.
alltiles=sorted(terrainset)+sel;d=dict(zip(alltiles,free));d[zero]=0
# If a terrain pattern is also mono, use terrain encoding for it. Dedup codes.
assert len(alltiles)<=len(free) and len(set(alltiles))==len(alltiles)
def packrow(r):return sum(v<<(6-2*j) for j,v in enumerate(r))
entries=[]
for t in alltiles:
 a=np.array(list(t)).reshape(8,4)
 if t in terrainset:
  assert np.array_equal(a[::2],a[1::2]);entries += [d[t]|128,*[packrow(r) for r in a[::2]]]
 else:
  assert set(t)<={0,2};ns=[sum(int(v!=0)<<(3-j) for j,v in enumerate(r)) for r in a];entries += [d[t],*[ns[j]*16+ns[j+1] for j in range(0,8,2)]]
entries += [0]
def spritecode(ts,i):return [0 if t==zero else (d[t if i<2 else nearest[t]]|128) for t in ts]
# An occasional mono pattern exactly equals terrain; handle it directly.
maps=[[spritecode(ts,i) for i,ts in enumerate(v)] for v in (B,M)]
def emit(label,v):return label+':\n'+''.join('.byte '+','.join(map(str,v[i:i+16]))+'\n' for i in range(0,len(v),16))
text=emit('hfontcommon',entries)+emit('hspritemap',sum(maps[0],[]))+emit('hbearmap',maps[1][9]+maps[1][13]+maps[1][15])+f'HBULLETCHAR = {bullet}\n'
p=Path('hunt.asm');s=p.read_text().split('; GENERATED SCALED TILES')[0];p.write_text(s+'; GENERATED SCALED TILES\n'+text)
# Preview hardware glyph data, not the unconstrained master.
palette=[(0,0,0),(0,165,62),(238,238,238),(170,108,34)]
inv={v:k for k,v in d.items()};out=Image.new('RGB',(960,448),(0,0,0));draw=ImageDraw.Draw(out)
for j,v in enumerate(maps):
 draw.text((j*480+12,10),['PLAINS - REFINED NATIVE SPRITES','MOUNTAINS - REFINED NATIVE SPRITES'][j],fill='white')
 for i,ts in enumerate(v):
  a=np.zeros((32,16,3),np.uint8)
  for q,c in enumerate(ts):a[q//4*8:q//4*8+8,q%4*4:q%4*4+4]=np.array(palette)[np.array(list(inv[c&127])).reshape(8,4)]
  im=Image.fromarray(a).resize((96,96),Image.Resampling.NEAREST);out.paste(im,(j*480+i%4*120+12,i//4*100+36))
out.save(Path(__file__).resolve().parent.parent/'Oregon_Trail_A8_v0818_sprite_preview.png')
