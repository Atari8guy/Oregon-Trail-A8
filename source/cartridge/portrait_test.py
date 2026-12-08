"""Check that every active store PM pixel has a cleared hi-res backing pair."""
from test import CPU,L
from store_test import initial
from pathlib import Path

def verify(c,summary):
 for y in range(128 if summary else 72):
  row=5+y//8; dy=y%8; font=0x8400 if y<72 else 0x9400
  for x in range(24):
   active=any(c.mem[0x1c00+j*256+56+y] & (128>>(x-(j if j<3 else 0)*8)) for j in range(4) if 0<=x-(j if j<3 else 0)*8<8)
   if not active:continue
   t=c.mem[0x8c00+row*40+x//4]&127
   assert not c.mem[font+t*8+dy] & (3<<(6-2*(x%4))), (y,x,t)
 assert c.mem[0x2c0:0x2c4]==bytes([0x3a,0x3a,0x3a,0x9a])
 assert c.mem[0x880d]==c.mem[0x880f]==0x82
c=CPU();c.run();c.press('11'+'\x1b'*5+'1');verify(c,True);c.press('\r');verify(c,False)
c.press('3\r1000\r5\r20\r2\r2\r2\r');verify(c,True)
print('Welcome, item, and summary: all active PMG pixels have a cleared hi-res backing pair; palette and DLI markers verified.')
