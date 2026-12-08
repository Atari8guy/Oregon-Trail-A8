"""Reuse the approved store sprites; scale to fit 4 columns, no added dither."""
from PIL import Image,ImageDraw
from pathlib import Path
import build
import numpy as np
root=Path(__file__).resolve().parent
P=[(0,0,0),(168,91,35),(238,235,241),(92,165,232)]
def sym(n,l):
 a=build.labels[n]-build.origin;return build.data[a:a+l]
icons=[]
for i in range(7):
 m=sym('mattitemmap'+str(i),60);g=sym('mattitemdata'+str(i),max(v&127 for v in m)*8)
 im=Image.new('L',(48,40))
 for j,v in enumerate(m):
  if not v:continue
  for y in range(8):
   b=g[((v&127)-1)*8+y]
   for x in range(4):
    n=(b>>(6-2*x))&3
    if n==3:n=2 if v&128 else 1
    im.putpixel((j%12*4+x,j//12*8+y),n)
 im=im.crop(im.getbbox());im.thumbnail((36,23),Image.Resampling.NEAREST);icons.append(im)
im=Image.new('L',(36,24));d=ImageDraw.Draw(im)
for x,y in [(7,15),(19,14),(14,8),(25,18)]:
 d.ellipse((x-6,y-4,x+6,y+4),fill=1,outline=2);d.line((x-3,y,x+3,y),fill=2)
icons.append(im)
full=Image.new('L',(160,48))
for i,im in enumerate(icons):full.paste(im,(i%4*40+(40-im.width)//2,i//4*24+(24-im.height)//2))
a=np.asarray(full,dtype=np.uint8);packed=((a[:,::4]<<6)|(a[:,1::4]<<4)|(a[:,2::4]<<2)|a[:,3::4]).tobytes();assert len(packed)==1920
(root/'supplies_art.bin').write_bytes(packed)
full.putpalette([v for rgb in P for v in rgb]+[0]*756) if full.mode=='P' else None
preview=Image.fromarray(np.array(P,dtype=np.uint8)[a]).resize((640,96),Image.Resampling.NEAREST)
preview.save(root.parent/'Oregon_Trail_A8_v072_supplies_art.png')
