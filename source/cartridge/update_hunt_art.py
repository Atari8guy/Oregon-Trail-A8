from pathlib import Path
from PIL import Image
import numpy as np
# retain original terrain and rabbit tiles, replace other art from supplied reference sheets.
p=Path('hunt.asm');s=p.read_text();body,old=s.split('; GENERATED TILES\nhtiles:\n');buf=bytearray(int(v) for line in old.splitlines() if line.startswith('.byte ') for v in line[6:].split(','));assert len(buf)==512
R=Path('.')
def mask(file,box,w,h):
 im=Image.open(R/file).convert('RGB').crop(box);a=np.array(im);m=Image.fromarray(np.uint8((a.min(2)>170)*255));return np.array(m.resize((w,h),Image.Resampling.BOX))>=90
def sprite(code,m):
 h,w=m.shape;a=np.zeros((16,8),dtype=np.uint8);a[16-h:16,(8-w)//2:(8-w)//2+w]=m*2
 for y in range(16):
  for x in (0,4):
   tile=code+(y//8)*2+x//4
   buf[(tile-64)*8+y%8]=sum(int(v)<<(6-2*i) for i,v in enumerate(a[y,x:x+4]))
# eight clockwise directions starting with up, using reference's original orientation.
for (x0,x1),code in zip([(18,46),(68,106),(134,170),(191,225),(236,264),(285,319),(340,376),(404,442)],[72,76,80,88,96,104,108,112]):
 m=mask('hunter_reference.png',(x0,14,x1,62),min(8,max(4,round((x1-x0)/4))),16);sprite(code,m)
deer=mask('animals_reference.png',(44,206,96,242),8,10)
bison=mask('animals_reference.png',(330,109,388,145),8,10)
sprite(92,deer);sprite(120,deer[:,::-1]);sprite(100,bison[:,::-1]);sprite(124,bison)
sprite(116,mask('dead_bison_reference.png',(335,250,393,282),8,9))
p.write_text(body+'; GENERATED TILES\nhtiles:\n'+''.join('.byte '+','.join(map(str,buf[i:i+16]))+'\n' for i in range(0,512,16)))
