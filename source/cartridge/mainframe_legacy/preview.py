from test import CPU
from PIL import Image
from pathlib import Path
c=CPU(); c.run();c.press('N\r1\r250\r200\r40\r80\r50\r');c.press('2\r2\r')
rows=[]
for i in range(24):
 r=(i+c.read('top'))%25;start=0x7000+(r%12)*320+(r//12)*4096
 rows.extend(c.mem[start:start+320])
im=Image.new('RGB',(320,192),(12,7,0));im.putdata([(255,188,68) if (b>>(7-i))&1 else (12,7,0) for b in rows for i in range(8)]);im.resize((960,576),Image.Resampling.NEAREST).save('/mnt/data/Oregon_Trail_Text_1978_v02_preview.png')
