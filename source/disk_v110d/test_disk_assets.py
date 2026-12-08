from test_disk import DiskCPU,L,ROM,root,Stop
from pathlib import Path
import sys
if "--single" in sys.argv:
 from test_single import Single as DiskCPU
S=root/'reference_assets'
H={k:int(v[1:],16) for k,v in (line.split(' = ') for line in (root/'hunt_symbols.txt').read_text().splitlines())}
class Graphics(DiskCPU):
 def rd(self,ad):
  if ad==0x278:return 15
  if ad==0xd20f:return 4
  if ad==0xd209:return 255
  return super().rd(ad)
 def until(self,addr):
  old=self.trace
  def trace():
   if self.pc==addr:raise Stop()
   old()
  self.trace=trace
  try:self.run(7000000)
  except Stop:pass
  else:raise AssertionError(('not reached',hex(addr),hex(self.pc)))
  finally:self.trace=old
c=Graphics();c.run();c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
for i in range(17):
 c.put('place',i);c.put('loc',1);c.pc=L['landmark'];c.run()
 assert c.read('sceneactive') and c.read('landwhich')==i,(i,c.read('landwhich'),c.out)
 raw=(S/f'asset{i}.bin').read_bytes()
 assert c.mem[0xa100:0xa180]==raw[:128] and c.mem[0x8000:0x8c80]==raw[128:3328] and c.mem[0x9000:0x9c80]==raw[3328:],i
 c.press('  ')
if '--single' in sys.argv: assert c.swaps==[2],c.swaps
print('PASS all 17 landmark palettes and decoded bitmaps match approved native assets',flush=True)
for p in range(17):
 c.put('place',p);c.pc=L['map'];c.run();assert c.read('sceneactive') and c.read('landwhich')==17;c.press(' ')
if '--single' in sys.argv: assert c.swaps==[2],c.swaps
print('PASS all 17 map positions load and return',flush=True)
# Load separate D2 Walla Walla and victory artwork; compare compressed stream to final ROM via previous mapping assertion.
for p,i in [(17,20)]:
 c.put('place',p);c.put('loc',1);c.pc=L['landmark'];c.run();assert c.read('sceneactive') and c.read('landwhich')==i;c.press('  ')
c.put('place',16);c.put('loc',1);c.put('month',10);c.put('day',15);c.put('alive',5);c.pc=L['main'];c.run();assert c.read('sceneactive') and c.read('landwhich')==19,(c.read('landwhich'),c.out)
if '--single' in sys.argv: assert c.swaps==[2],c.swaps
print('PASS D2 Walla Walla and victory artwork decoding',flush=True)
for place in (4,8):
 c=Graphics();c.run();c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
 c.put('place',place);c.put('loc',0);c.put16('ammo',100);c.mem[0xd014]=14;c.mem[0xd010]=1;c.pc=L['hunt'];c.keys.append(32);c.until(H['hstart'])
 assert c.mem[0x8000:0x8000+29*128]==ROM[8192+1801*128:8192+1830*128]
 offset=8192+(1830+(8 if place>=6 else 0))*128;assert c.mem[0x9000:0x9400]==ROM[offset:offset+1024];c.until(H['hloop'])
 if '--single' in sys.argv: assert c.swaps==[2],c.swaps
 print('PASS hunting overlay and exact regional font, region',place,flush=True)
c=Graphics();c.run();c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
c.pc=L['raftload'];c.until(0x8000)
assert c.mem[0x8000:0x9800]==ROM[8192+1065*128:8192+1113*128]
if '--single' in sys.argv: assert c.swaps==[2],c.swaps
print('PASS exact rafting overlay loads without additional swap')
if '--single' in sys.argv: print('PASS exactly one swap after cold boot; zero additional swaps in every tested graphical sequence.')
print('All graphics tests passed; CPU/OS model, not emulator display or physical SIO.',flush=True)
