"""Check the restored Dalles asset, actual disk/cartridge decoding, and unchanged neighboring art."""
import sys
sys.argv.append('--intro-only')
from test import CPU,L
from cart_test import CartCPU
from pathlib import Path
root=Path(__file__).parent
raw=(root/'asset15.bin').read_bytes()
assert len(raw)==6528 and all(v in raw[:80] for v in (0x4a,0x3a,0x08,0x04))
for c in (CPU(),CartCPU(bank=0),CartCPU(bank=127)):
 if type(c) is CPU:c.mem[0x58:0x5a]=bytes([0x40,0xbc]);c.mem[0x22f]=0x22
 c.run();c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
 for i in (14,15,16):
  c.mem[L['place']]=i;c.mem[L['loc']]=1;c.pc=L['landmark'];c.run()
  assert c.read('sceneactive') and c.read('landwhich')==i
  data=(root/f'asset{i}.bin').read_bytes()
  assert c.mem[0xa100:0xa180]==data[:128]
  assert c.mem[0x8000:0x8c80]==data[128:3328]
  assert c.mem[0x9000:0x9c80]==data[3328:]
  c.press(' ');assert not c.read('sceneactive')
 print(type(c).__name__, 'Dalles and neighboring artwork byte-exact; display restored')
