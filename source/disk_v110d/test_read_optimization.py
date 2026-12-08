"""Compare the shipped baseline boot disk with optimized streaming and exercise transient failure."""
from pathlib import Path
from test_disk import DiskCPU,D1,D2,L,root
from test_single import Single
import sys
class Graphics(DiskCPU):
 def rd(self,ad):
  if ad==0x278:return 15
  if ad==0xd20f:return 4
  if ad==0xd209:return 255
  return super().rd(ad)
 def start(self):
  self.run();self.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
 def picture(self,i):
  self.put('place',i);self.put('loc',1);self.pc=L['landmark'];self.run()
  assert self.read('sceneactive') and self.read('landwhich')==i
  raw=(root/'reference_assets'/f'asset{i}.bin').read_bytes()
  assert self.mem[0xa100:0xa180]==raw[:128] and self.mem[0x8000:0x8c80]==raw[128:3328] and self.mem[0x9000:0x9c80]==raw[3328:]
  self.press('  ')

def benchmark(old=None):
 c=Graphics()
 if old:
  c.disks[0]=bytearray(old);c.mem[0x700:0x900]=old[:512]
 c.start();a=len(c.sio_reads)
 for i in range(17):c.picture(i)
 reads=c.sio_reads[a:]; return len(reads),sum(s==1040 and cmd==0x52 for _,s,_,cmd in reads)

class FaultGraphics(Single):
 def rd(self,ad):
  if ad==0x278:return 15
  if ad==0xd20f:return 4
  if ad==0xd209:return 255
  return super().rd(ad)
 start=Graphics.start
 picture=Graphics.picture
 def __init__(self):
  super().__init__();self.armed=False;self.failed=None
 def trace(self):
  if self.pc==0xe459:
   self.fail_sector=None
   if self.armed and self.failed is None and self.word(0x304)==0x0a00 and self.mem[0x302]==0x52:
    self.failed=(self.mem[0x301],self.word(0x30a));self.fail_sector=self.failed
  super().trace()

if __name__=='__main__':
 oldpath=Path(sys.argv[1]) if len(sys.argv)>1 else root.parent/'baseline_v110c_D1.atr'
 old=oldpath.read_bytes()[16:];assert len(old)==len(D1)
 before=benchmark(old);after=benchmark();assert before[0]-after[0]==before[1]-after[1]>0
 print(f'PASS 17 landmark sequence: total SIO commands {before[0]} -> {after[0]}, identity reads {before[1]} -> {after[1]} ({100*(before[0]-after[0])/before[0]:.1f}% fewer commands)',flush=True)
 c=FaultGraphics();c.start();c.armed=True;a=len(c.sio_reads);c.picture(0)
 assert c.failed and c.swaps==[2],(c.failed,c.swaps)
 records=c.sio_reads[a:];i=next(i for i,(d,s,dest,cmd) in enumerate(records) if (d,s)==c.failed and dest==0x0a00)
 assert records[i+1][1]==1040 and records[i+2]==records[i],records[i:i+3]
 print('PASS transient compressed-stream read failure: same sector retried after media verification, no prompt, exact bitmap',flush=True)
 # Wrong media inserted between independent loads must be rejected by new verification.
 c.disks[0]=c.media[0];c.picture(1);assert c.swaps==[2,2],c.swaps
 print('PASS wrong disk between picture loads triggers swap prompt; subsequent bitmap exact',flush=True)
