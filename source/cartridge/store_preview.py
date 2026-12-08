"""Render the CPU-test screen buffer and actual new tiles. Not an emulator screenshot.
Header/footer use a stand-in 3x7 font because mock OS ROM is empty."""
from PIL import Image
from test import CPU,L
from pathlib import Path
from store_test import initial
r=Path(__file__).resolve().parent
P=[(0,0,0),(220,156,89),(244,244,244),(143,76,30),(51,150,222)]
def render(c):
 im=Image.new('RGB',(320,192))
 for row in range(24):
  for col in range(40):
   v=c.mem[0x8c00+row*40+col]
   if row in (0,3):
    if v==127:
     for dy in (2,3):
      for dx in range(8):im.putpixel((col*8+dx,row*8+dy),(86,190,37))
    continue
   font=0x8400 if row<14 else 0x9400
   if row in (1,2,4,21,22,23):font=0x8400 # stand-in header/footer lettering
   for dy in range(8):
    b=c.mem[font+(v&127)*8+dy]
    for dx in range(4):
     n=(b>>(6-2*dx))&3
     color=P[4 if n==3 and v&128 else n]
     for k in (0,1):im.putpixel((col*8+dx*2+k,row*8+dy),color)
 return im
c=initial();a=render(c);c.press('3\r1000\r5\r200\r');b=render(c);c.press(' 20\r2\r2\r2\r');d=render(c)
out=Image.new('RGB',(960,576),(0,0,0));out.paste(a.resize((640,384),Image.Resampling.NEAREST),(0,0));out.paste(b,(640,0));out.paste(d,(640,192));out.crop((0,0,960,384)).save(r.parent/'Oregon_Trail_A8_v066_store_preview.png')
