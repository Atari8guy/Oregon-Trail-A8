from pathlib import Path
from test import CPU,L
from intro_test import IntroCPU
from integration_test import start
# Verify PM memory and register setup, mask placement, disable on return.
def verify(c,i):
 raw=Path(f'overlay{i}.bin').read_bytes()
 assert c.mem[0xd407]==0x18 and c.mem[0xd01d]==2 and c.mem[0x26f]==1 and c.mem[0x22f]==0x3a
 for j in range(4):
  x,col,size,y,n=raw[j*32:j*32+5]; assert c.mem[0xd000+j]==x and c.mem[0x2c0+j]==col and c.mem[0xd008+j]==size
  expected=bytearray(256);expected[y:y+n]=raw[j*32+5:j*32+5+n]
  assert c.mem[0x1c00+j*256:0x1d00+j*256]==expected
c=IntroCPU();c.run();c.press('11');verify(c,18);c.press('\x1b'*5);assert not c.read('pmflags') and c.mem[0xd01d]==0
c=CPU();start(c)
for i in (0,1,3,5,9,13,16):
 c.mem[L['place']]=i;c.mem[L['loc']]=1;c.pc=L['landmark'];c.run();verify(c,i)
 # blank two-scanline instruction separates bitmap from text footer.
 assert c.mem[0xa000+L['landfooter']-L['landdl']-1]==0x90
 c.press(' ');assert c.mem[0xd01d]==0 and not c.read('pmflags') and c.mem[0x22f]==0x22
 c.press(' ')
print('Party and seven landmark PMG masks, positions, palette and DMA restoration passed. Footer blank transition verified.')
