from pathlib import Path
import re, numpy as np
from PIL import Image,ImageDraw
# Use the approved store ox artwork generator without rewriting any store assets.
ns={'__file__':str(Path('make_store_art.py').resolve())};exec(Path('make_store_art.py').read_text().split('im,d=canvas();# food')[0],ns)
ox=np.array(ns['oxen'].crop(ns['oxen'].getbbox()).resize((44,28),Image.Resampling.NEAREST))
# Spatial colour masks, not whole-image colour quantization.
a=np.array(Image.open('party_reference.png').convert('RGB').resize((144,52),Image.Resampling.BOX),int)
r,g,b=a.transpose(2,0,1); mx=a.max(2); yy,xx=np.indices(mx.shape)
z=np.where(mx>=68,2,0).astype(np.uint8)
brown=(r>g*1.16)&(r>b*1.25)&(r>65)
z[brown]=3
# Preserve silhouettes while explicitly colouring the trousers.
for x0,x1,y0 in [(15,31,35),(95,108,33)]:
 mask=(xx>=x0)&(xx<x1)&(yy>=y0)&(z!=0);z[mask]=3
# Fill dark interiors of trousers with deliberate solid brown shapes.
tr=Image.fromarray(z); d=ImageDraw.Draw(tr)
d.polygon([(15,36),(19,38),(21,42),(21,49),(24,50),(24,51),(19,51),(18,43),(16,41),(16,49),(13,50),(13,51),(11,51),(12,49),(13,40)],fill=3)
d.polygon([(96,36),(102,36),(106,39),(105,48),(107,50),(107,51),(103,51),(102,42),(100,41),(99,50),(96,50),(96,49),(97,42)],fill=3)
z=np.array(tr)
# Little girl's dress only. White apron remains white.
blue=(xx>=125)&(yy>=28)&((yy<=37)|(yy>=45))&(b>r*1.10)&(b>g*1.04)&(mx>=70);z[blue]=1
purple=(xx>=105)&(xx<125)&(yy>=23)&(r>g*1.25)&(b>g*1.35)&(r>75)&(b>85)
# Remove old ox silhouettes and insert same paired animals as Matt's screen.
z[26:52,24:68]=0
# retain the wagon wheel right of the team; oxen are scaled to match illustration.
z[24:52,24:68]=np.where(ox==0,0,np.where(ox==2,2,3))
q=np.zeros((56,160),np.uint8);q[2:54,8:152]=z
mask=np.zeros_like(q,bool);mask[2:54,8:152]=purple
# Use brown underneath purple to avoid any stray blue, then overlay dedicated players.
q[mask]=3
records=[]
ys,xs=np.where(mask)
for x in range(int(xs.min()),int(xs.max())+1,8):
 m=mask[:,x:x+8];rows=np.where(m.any(1))[0]
 if not len(rows):continue
 for y in range(int(rows.min()),int(rows.max())+1,27):
  seg=m[y:min(int(rows.max())+1,y+27)]; bits=np.packbits(seg,axis=1).tobytes();records.append(bytes([48+x,0x64,0,y+24,len(seg)])+bits+bytes(27-len(bits)))
assert len(records)<=4
Path('overlay18.bin').write_bytes(b''.join(records).ljust(128,b'\0'))
Path('party_art.bin').write_bytes(((q[:,0::4]<<6)|(q[:,1::4]<<4)|(q[:,2::4]<<2)|q[:,3::4]).tobytes().ljust(2304,b'\0'))
colors=np.array([(0,0,0),(90,160,245),(245,245,245),(166,90,30)],np.uint8);rgb=colors[q];rgb[mask]=(160,65,180)
Image.fromarray(rgb).resize((960,336),Image.Resampling.NEAREST).save('/mnt/data/Oregon_Trail_A8_v0819_party_preview.png')
# Preserve all plains glyphs and maps. Mountain-specific glyphs occupy slots used
# exclusively by the plains tree/bison, never by the hunter, deer or shrubs.
p=Path('hunt.asm');s=p.read_text()
def extract(l):return [int(x) for x in re.search(r'^'+l+r':\n((?:\.byte .*\n)+)',s,re.M)[1].replace('.byte ','').replace('\n',',').strip(',').split(',')]
def emit(l,a):return l+':\n'+''.join('.byte '+','.join(map(str,a[i:i+16]))+'\n' for i in range(0,len(a),16))
m=extract('hspritemap'); origfont=extract('hfontcommon'); oldbear=extract('hbearmap'); maps=[set(m[i:i+16])-{0} for i in range(0,256,16)];protected=set.union(*(maps[i] for i in range(16) if i not in (0,9,13,15)));slots=sorted(set.union(*(maps[i] for i in (0,9,13,15)))-protected)
# 16x16 half-height fir, three tiers and trunk. Native mode 4 pixels.
pine=np.zeros((16,16),np.uint8)
for y in range(1,13):
 width=1+((y-1)%4)*2 + (y-1)//4*2
 pine[y,max(0,8-width//2):min(16,9+width//2)]=1
pine[12,1:15]=1;pine[13:16,7:10]=3
pine=np.repeat(pine,2,axis=0)
def tiles(a):return [a[y:y+8,x:x+4].copy() for y in range(0,32,8) for x in range(0,16,4)]
def pack(r):return sum(int(v)<<(6-2*j) for j,v in enumerate(r))
entries=[];atlas={0:np.zeros((8,4),np.uint8)}
for i in range(0,len(origfont)-1,5):
 code,*data=origfont[i:i+5];rows=[]
 for v in data:
  if code&128:rows.extend([[v>>6,(v>>4)&3,(v>>2)&3,v&3]]*2)
  else:rows.extend([[2*((n>>(3-k))&1) for k in range(4)] for n in [v>>4,v&15]])
 atlas[(code&127)|128]=np.array(rows,np.uint8)
# Keep only as many tree patterns as possible exact; pine patterns reuse blank/common ones.
used=[];tree=[]
for t in tiles(pine):
 matches=[k for k,v in atlas.items() if np.array_equal(t,v) and k not in slots]
 if not t.any():tree.append(0);continue
 if matches:tree.append(matches[0]);continue
 matches=[k for k in used if np.array_equal(t,atlas[k])]
 if matches:tree.append(matches[0]);continue
 assert slots
 k=slots.pop(0);used.append(k);atlas[k]=t;entries.extend([k,*[pack(row) for row in t[::2]]]);tree.append(k)
# Hand-drawn bear: small ears, protruding muzzle, heavy shoulders, short thick legs.
rows=['................', '................', '................', '................', '................', '................', '................', '................', '..##............', '..##...###......', '.####.######....', '.############...', '##############..', '###############.', '.##############.', '..##############', '..##############', '...############.', '...############.', '...###.###.####.', '...###.###.###..', '...###.....###..', '..####....####..', '................', '................', '................', '................', '................', '................', '................', '................', '................']
# Face left, shift down to align feet with other game animals.
bear=np.array([[2*(c=='#') for c in row] for row in rows],np.uint8);bear=np.roll(bear,7,axis=0)
# Use remaining exclusive slots for distinct bear tiles; approximate only with
# existing monochrome glyphs where capacity is exhausted.
monokeys=[k for k,v in atlas.items() if k not in used and k not in slots and set(v.ravel())<={0,2} and k!=0]
def bearcodes(a):
 out=[]
 for t in tiles(a):
  if not t.any():out.append(0);continue
  exact=[k for k in monokeys if np.array_equal(t,atlas[k])]
  if exact:out.append(exact[0]);continue
  if slots:
   k=slots.pop(0);atlas[k]=t;monokeys.append(k);ns=[sum(int(v!=0)<<(3-j) for j,v in enumerate(row)) for row in t];entries.extend([k&127,*[ns[j]*16+ns[j+1] for j in range(0,8,2)]]);out.append(k)
  else:out.append(min(monokeys,key=lambda k:np.count_nonzero(t!=atlas[k])))
 return out
left=bearcodes(bear);right=bearcodes(bear[:,::-1]);dead=bearcodes(np.roll(bear[::-1],9,axis=0))
# region maps: existing slots 9,13,15 plus tree slot 0
s=re.sub(r'^hbearmap:\n(?:\.byte .*\n)+',emit('hbearmap',right+dead+left+tree)+emit('hmountainfont',entries+[0]),s,flags=re.M)
s=s.replace('BCC.S hfontready\nLDX #15','BCC.S hfontready\nLDA #<hmountainfont\nLDX #>hmountainfont\nJSR hloadfont\nLDX #15')
s=s.replace('STA hspritemap+240,X\nDEX','STA hspritemap+240,X\nLDA hbearmap+48,X\nSTA hspritemap,X\nDEX')
s=s.replace('JSR rng\nAND #7\nBNE.S hdirkeep','JSR rng\nAND #15\nBNE.S hdirkeep')
p.write_text(s)
# Preview actual mountain atlas, not master shapes.
img=Image.new('RGB',(384,128));pal=np.array([(0,0,0),(0,165,62),(238,238,238),(170,108,34)],np.uint8)
for i,mp in enumerate([tree,left,right,dead]):
 arr=np.zeros((32,16),np.uint8)
 for j,k in enumerate(mp):arr[j//4*8:j//4*8+8,j%4*4:j%4*4+4]=atlas[k]
 img.paste(Image.fromarray(pal[arr]).resize((96,96),Image.Resampling.NEAREST),(i*96,20))
ImageDraw.Draw(img).text((4,3),'PINE             BEAR LEFT       BEAR RIGHT      DEAD',fill='white')
img.save('/mnt/data/Oregon_Trail_A8_v0819_mountain_preview.png')
