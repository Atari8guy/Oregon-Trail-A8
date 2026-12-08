"""Recolor The Dalles' indexed Atari bitmap; preserve river and black outlines."""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np
R=Path(__file__).parent
p=R/'asset15.bin'; b=bytearray(p.read_bytes()); orig=bytes(b)
q0=np.frombuffer(orig[128:],np.uint8); q=np.stack([q0>>6,(q0>>4)&3,(q0>>2)&3,q0&3],-1).reshape(160,160).copy()
pal=np.array(list(b[:80]),np.uint8).reshape(20,4)
oldpal=pal.copy(); oldq=q.copy()
# Source used by the approved artwork conversion, aligned to its 144-clock image.
source=Image.open(R/'dalles_reference.png').convert('RGB').resize((144,160),Image.Resampling.BOX)
a=np.zeros((160,160,3));a[:,8:152]=np.asarray(source,dtype=float)
r,g,blue=a.transpose(2,0,1); bright=a.max(2); lo=a.min(2)
# Lower-left rock formation: original rock is pink/gray, never saturated blue.
# Use source color and the foreground region so that the rapids keep white foam.
y,x=np.indices((160,160))
# Trace the visible foreground rock silhouette in native pixel coordinates.
mask=Image.new('1',(160,160));d=ImageDraw.Draw(mask)
d.polygon([(8,102),(16,102),(24,104),(28,109),(30,120),(33,121),(37,120),(41,120),(44,123),(49,119),(55,116),(60,116),(66,118),(70,122),(71,133),(73,141),(78,140),(81,138),(85,140),(89,144),(91,151),(94,159),(8,159)],fill=1)
rock=np.asarray(mask,dtype=bool)
for i in range(20):
 sl=slice(i*8,i*8+8); z=q[sl]; origc=oldpal[i][oldq[sl]]
 if i<=4: continue # already desired pink/red, white clouds, blue sky
 if i<=11:
  # All colored rock areas share the same pink highlight, dark red shadow.
  for j,c in enumerate(pal[i]):
   if c in (0x3a,0x08):pal[i,j]=0x4a
   elif c==0x04:pal[i,j]=0x44
  # Where the small cloud shares the sandstone slot, keep it out of the rock palette.
  if i==5:
   sky=(y[sl]<45)&(x[sl]>40)&(x[sl]<85)&(bright[sl]>170)&(lo[sl]>145)
   z[sky]=list(pal[i]).index(0x9a)
  continue
 # Water and rocks coexist: black, white, blue, pink. Collapse two blues to one.
 pal[i]=[0,0x4a,0x0e,0x96]
 z[:]=np.where(origc==0,0,np.where(origc==0x0e,2,np.where(origc==0x08,2,3)))
 # Source mask identifies the foreground rock faces, not the river. Keep black contours.
 z[rock[sl] & (origc!=0)]=1
b[:80]=pal.tobytes();b[128:]=((q[:,0::4]<<6)|(q[:,1::4]<<4)|(q[:,2::4]<<2)|q[:,3::4]).tobytes()
# PackBits, same allocation as old image.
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
packed=b[:128]+compress(b[128:3328])+compress(b[3328:]);capacity=(R/'packed15.bin').stat().st_size
print('Dalles compressed',len(packed),'capacity',capacity);assert len(packed)<=capacity
p.write_bytes(b);(R/'packed15.bin').write_bytes(packed.ljust(capacity,b'\0'))
colors={0:(0,0,0),14:(244,240,244),0x9a:(94,160,238),0x96:(0,105,180),0x3a:(232,150,92),0x4a:(250,128,145),0x44:(115,47,59),0x08:(140,140,140),0x04:(66,66,66)}
def render(pal,q):
 v=pal[np.arange(160)[:,None]//8,q];rgb=np.array([colors[k] for k in v.ravel()],np.uint8).reshape(160,160,3);return Image.fromarray(rgb).resize((640,480),Image.Resampling.NEAREST)
preview=Image.new('RGB',(1280,480));preview.paste(render(oldpal,oldq),(0,0));preview.paste(render(pal,q),(640,0));preview.save(R.parent/'Oregon_Trail_A8_v0812_Dalles_comparison.png')
