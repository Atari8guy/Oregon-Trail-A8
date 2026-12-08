"""Targeted asset polish: palette-only Independence; source-masked oxen/canvas in Kansas River."""
from pathlib import Path
from PIL import Image
import numpy as np
R=Path(__file__).parent
# The loading screen and Independence use the same asset. Replace two unwanted hues.
p=R/'asset0.bin'; b=bytearray(p.read_bytes()); before=bytes(b)
for j in range(80):
 if b[j]==0x68: b[j]=0x0a
 elif b[j]==0x4a: b[j]=0x3a
p.write_bytes(b)
print('Independence palette entries changed:',sum(x!=y for x,y in zip(before,b)))
# Original source is exactly the crop used to generate the native asset; 8-clock margins.
p=R/'asset1.bin'; b=bytearray(p.read_bytes()); a=np.zeros((160,160,3),float)
a[:,8:152]=np.asarray(Image.open(R/'kansas_tree_reference.png').convert('RGB'))
r,g,blue=a.transpose(2,0,1); mx=a.max(2); mn=a.min(2)
raw=np.frombuffer(bytes(b[128:]),np.uint8); q=np.stack([raw>>6,(raw>>4)&3,(raw>>2)&3,raw&3],-1).reshape(160,160).copy()
pal=np.frombuffer(bytes(b[:80]),np.uint8).reshape(20,4)
# Only recolor original subject pixels, not open river or vegetation. Treat pale lavender shading as white.
for y in range(84,137):
 for x in range(68,128):
  if not ((107<=y<137 and 68<=x<99) or (84<=y<112 and 96<=x<128)):continue
  v=int(pal[y//8,q[y,x]])
  if v not in (0x96,0x9a):continue
  # Exclude saturated blue water and green plants. Neutral, warm or near-black source pixels are subject candidates.
  if blue[y,x]>r[y,x]*1.35 and blue[y,x]>g[y,x]*1.18 and mn[y,x]<145:continue
  if g[y,x]>r[y,x]*1.22 and g[y,x]>blue[y,x]*1.18:continue
  colors=list(pal[y//8]); white=colors.index(14) if 14 in colors else 0
  wood=next((i for i,c in enumerate(colors) if c in (0x36,0x3a)),0)
  if mx[y,x]<105: new=0
  elif r[y,x]>g[y,x]*1.20 and r[y,x]>blue[y,x]*1.20: new=wood
  else: new=white if mx[y,x]>=155 else 0
  q[y,x]=new
new=((q[:,0::4]<<6)|(q[:,1::4]<<4)|(q[:,2::4]<<2)|q[:,3::4]).tobytes()
print('Kansas bitmap bytes changed:',sum(x!=y for x,y in zip(b[128:],new)))
b[128:]=new;p.write_bytes(b)
# Repack only the two assets in their original reserved sector ranges (no changes to later sector IDs).
def compress(b):
 o=bytearray();i=0;lit=bytearray()
 def flush():
  while lit:
   chunk=lit[:128];del lit[:128];o.append(len(chunk)-1);o.extend(chunk)
 while i<len(b):
  j=i+1
  while j<len(b) and b[j]==b[i] and j-i<128:j+=1
  if j-i>=3:flush();o.extend((257-(j-i),b[i]));i=j
  else:
   lit.extend(b[i:j]);i=j
   if len(lit)>=128:flush()
 flush();o.append(128);return bytes(o)
sectors=list(map(int,(R/'sectors.txt').read_text().split(',')))
for i in (0,1):
 b=(R/f'asset{i}.bin').read_bytes(); data=b[:128]+compress(b[128:3328])+compress(b[3328:]); size=(sectors[i+1]-sectors[i])*128
 print(i,'packed',len(data),'capacity',size);assert len(data)<=size
 (R/f'packed{i}.bin').write_bytes(data.ljust(size,b'\0'))
# simple approximation for review
colors={0:(0,0,0),14:(244,240,244),0x9a:(94,160,238),0x96:(0,105,180),0xca:(29,192,114),0xc6:(10,100,53),0x36:(160,83,22),0x3a:(232,150,92),0x08:(140,140,140),0x04:(66,66,66),0x0a:(181,181,181)}
prev=Image.new('RGB',(640,320))
for i in (0,1):
 b=(R/f'asset{i}.bin').read_bytes();p=np.frombuffer(b[128:],np.uint8);q=np.stack([p>>6,(p>>4)&3,(p>>2)&3,p&3],-1).reshape(160,160);pal=np.array(list(b[:80])).reshape(20,4)
 rgb=np.array([[colors[int(v)] for v in pal[y//8]] for y in range(160)])[np.arange(160)[:,None],q].astype('uint8');prev.paste(Image.fromarray(rgb).resize((320,320),Image.Resampling.NEAREST),(i*320,0))
prev.save(R.parent/'Oregon_Trail_A8_v0663_art_preview.png')
