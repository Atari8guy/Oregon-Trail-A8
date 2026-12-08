"""CPU-level tests, with mocked OS, video and POKEY keyboard. No emulator rendering."""
from pathlib import Path
exec(Path('cart_test.py').read_text().split('# CPU mock')[0])
R={k:int(v[1:],16) for k,v in (l.split(' = ') for l in Path('raft_symbols.txt').read_text().splitlines())}
class MiniCPU(CartCPU):
 def rd(self,ad):
  if ad==0x14 and R['rstart']<=self.pc<R['rinstructions']:
   return (self.count//1000)&255
  if ad==0x278:
   return self.stick(self) if callable(self.stick) else self.stick
  if ad==0xd20f:return 0 if self.keyboard is not None else 4
  if ad==0xd209:return self.keyboard if self.keyboard is not None else 255
  return super().rd(ad)
 def run(self,limit=15000000):return super().run(limit)
 def rv(self,n):return self.mem[R[n]]
 def rvset(self,n,v):self.mem[R[n]]=v
 def call(self,label):
  self.pc=R[label];self.push(0x06);self.push(0xff)
  # use CIO get sentinel with no keys to stop after RTS
  self.mem[0x700:0x705]=bytes([0xa2,0x60,0x4c,0x56,0xe4]);self.mem[0x3a2]=7;self.run(100000)

def render(c,name):
 from PIL import Image
 import numpy as np
 page=c.mem[0xa005]*256
 a=np.zeros((192,160,3),dtype=np.uint8)
 for r in range(24):
  for col in range(40):
   ch=c.mem[page+r*40+col];pal=[(0,0,0),(38,158,237),(245,245,245),(184,105,40) if ch&128 else (49,190,0)]
   for y in range(8):
    b=c.mem[0x9000+(ch&127)*8+y]
    for x in range(4):a[r*8+y,col*4+x]=pal[(b>>(6-2*x))&3]
 Image.fromarray(a).resize((640,384),Image.Resampling.NEAREST).save(name)

