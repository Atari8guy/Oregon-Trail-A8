from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import numpy as np
import itertools
ROOT=Path(__file__).parent
names=['Independence','Kansas River','Big Blue River','Fort Kearny','Chimney Rock','Fort Laramie','Independence Rock','South Pass','Fort Bridger','Green River','Soda Springs','Fort Hall','Snake River','Fort Boise','Blue Mountains','The Dalles','Willamette Valley']
# All approved assets are directly copied, no requantization.
disk=(ROOT/'approved_viewer.atr').read_bytes()[16:]
for i in range(17):
 off=(31+51*i)*128
 (ROOT/f'asset{i}.bin').write_bytes(disk[off:off+6528])
# Approximate Atari palette for previews; actual palette depends on emulator.
colors={0:(0,0,0),14:(244,244,244),0x9a:(54,157,230),0x96:(28,84,154),0xca:(86,190,37),0xc6:(39,118,31),0x36:(163,91,26),0x3a:(223,155,68),0x08:(138,138,138),0x04:(66,66,66),0x0a:(181,181,181),0x4a:(218,146,137),0x38:(190,124,44)}
def pack(q,table):
 p=(q[:,0::4]<<6)|(q[:,1::4]<<4)|(q[:,2::4]<<2)|q[:,3::4]
 return bytes(table).ljust(128,b'\0')+p.tobytes()
# New approved Independence Rock image. Remove two low clouds by retaining just
# top sky clouds; its rock is entirely neutral grey with black contour detail.
a=np.asarray(Image.open(ROOT/'independence_approved.png').convert('RGB').resize((144,160),Image.Resampling.BOX),float)
# Use explicit semantic color classifications, preventing any pink/purple.
r,g,b=a.transpose(2,0,1); sky=(b>r*1.28)&(b>g*1.12); green=(g>r*1.3)&(g>b*1.2); brown=(r>g*1.15)&(g>b*1.1); white=(a.min(2)>215); black=(a.max(2)<57)
# The new source has three high clouds; no clouds intersect the rock.
# Allow neutral gray for rock, blue sky and black; use bright green below.
q=np.zeros((160,160),np.uint8); table=[]
for y in range(0,160,8):
 band=a[y:y+8]; codes=[0,14,0x9a,0x08,0x0a,0xca,0x36,0x3a,0x04]
 # Explicit rock palette: never swap gray for a sky or foliage hue.
 # Keep sky and gray in shared rows. Foreground uses green, white and brown.
 if y<32: p=[0,14,0x9a,0x0a]
 elif y<96: p=[0,0x0a,0x9a,0x08]
 elif y<112: p=[0,0x0a,0xca,14]
 elif y<136: p=[0,14,0xca,0x36]
 else: p=[0,0x08,0xca,0x3a]
 dist=((band[:,:,None,:]-np.array([colors[c] for c in p]))**2).sum(-1)
 z=dist.argmin(-1).astype(np.uint8)
 # White canvas near bottom and grass kept coherent where colors allow.
 q[y:y+8,8:152]=z;table+=p
(ROOT/'asset6.bin').write_bytes(pack(q,table))
# Three-color map, drawn in native pixel coordinates.
from map_art import arr,coords
(ROOT/'asset17.bin').write_bytes(pack(arr,[0,0x9a,14,0x9a]*20))
addresses=[(0x8000 if y<80 else 0x9000)+(y%80)*40+x//4 for x,y in coords]
(ROOT/'map_addresses.txt').write_text(','.join(hex(a) for a in addresses))
# PackBits block encoder, with explicit end marker; each block max 3200 output bytes.
def compress(b):
 o=bytearray();i=0;lit=bytearray()
 def flush():
  nonlocal lit
  while lit:
   chunk=lit[:128];del lit[:128];o.append(len(chunk)-1);o.extend(chunk)
 while i<len(b):
  j=i+1
  while j<len(b) and b[j]==b[i] and j-i<128:j+=1
  if j-i>=3:
   flush();o.extend((257-(j-i),b[i]));i=j
  else:
   lit.extend(b[i:j]);i=j
   if len(lit)>=128:flush()
 flush();o.append(128);return bytes(o)
def unpack(b):
 i=0;o=bytearray()
 while True:
  t=b[i];i+=1
  if t==128:return bytes(o),i
  if t<128:o.extend(b[i:i+t+1]);i+=t+1
  else:o.extend([b[i]]*(257-t));i+=1
sectors=[];sec=244
for i in range(18):
 b=(ROOT/f'asset{i}.bin').read_bytes();a=compress(b[128:3328]);c=compress(b[3328:]);assert unpack(a)[0]==b[128:3328] and unpack(c)[0]==b[3328:]
 data=b[:128]+a+c;data=data.ljust((len(data)+127)//128*128,b'\0');(ROOT/f'packed{i}.bin').write_bytes(data);sectors.append(sec);sec+=len(data)//128
print('sectors:',sectors,'last',sec-1);assert sec<=1041
(ROOT/'sectors.txt').write_text(','.join(map(str,sectors)))
# Hardware-data preview, approximate palette for original art codes.
for c in range(256):
 if c not in colors:
  h=c>>4;l=(c&15)/14
  import colorsys
  rgb=colorsys.hsv_to_rgb((.10-(h-1)/16)%1,.62 if h else 0,.25+.70*l)
  colors[c]=tuple(int(v*255) for v in rgb)
prev=Image.new('RGB',(960,6*184),(18,18,18));draw=ImageDraw.Draw(prev)
for i in range(18):
 b=(ROOT/f'asset{i}.bin').read_bytes();p=np.frombuffer(b[128:],np.uint8);ind=np.stack([(p>>6)&3,(p>>4)&3,(p>>2)&3,p&3],axis=-1).reshape(160,160);rgb=np.empty((160,160,3),np.uint8)
 for y in range(0,160,8):rgb[y:y+8]=np.array([colors[c] for c in b[y//2:y//2+4]])[ind[y:y+8]]
 x=i%3*320;y=i//3*184;prev.paste(Image.fromarray(rgb).resize((320,160),Image.Resampling.NEAREST),(x,y));draw.text((x+8,y+162),names[i] if i<17 else 'Trail map (three colors)',fill='white')
prev.save(ROOT.parent/'Oregon_Trail_A8_v066_preview.png')
