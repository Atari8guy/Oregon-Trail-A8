"""CPU model: simulated physical disk swaps at the real keyboard wait loop."""
from test_disk import DiskCPU, D1, D2, L, Stop
from pathlib import Path
import build
# Assemble the exact shipped swap code for label addresses.
bl=build.labels.copy(); build.origin=0x400;build.lines=Path('disk_swap.asm').read_text().splitlines();build.labels={};build.run(False);S=build.labels.copy();build.labels=bl
class Idle(Exception):pass
class Single(DiskCPU):
 def __init__(self,data=None,wrong_first=False):
  super().__init__();self.media=[bytearray(D1),bytearray(D2) if data is None else data];self.disks=[self.media[0],None];self.swaps=[];self.wrong_first=wrong_first;self.injected=False
 def swaptrace(self):
  if self.pc==S['waitreturn'] and self.mem[0x2fc]==255:
   wanted=self.mem[S['wanted']]; assert wanted in (1,2)
   assert self.mem[0x8c7+16]==16+wanted and self.mem[0x8c7+22]==17
   if self.wrong_first and not self.injected:
    self.disks[0]=bytearray(1040*128); self.injected=True;self.swaps.append('wrong')
   else:self.disks[0]=self.media[wanted-1];self.swaps.append(wanted)
   self.mem[0x2fc]=12
 def trace(self):
  self.swaptrace()
  # Mock OS keyboard interrupt for the history reader, which polls CH before CIO.
  if self.pc==0x907a:
   if not self.keys:raise Idle()
   self.mem[0x2fc]=0
  super().trace()
 def run(self,limit=4000000):
  try:return super().run(limit)
  except Idle:return
 def call(self,name):
  self.pc=L[name];self.push(0x1f);self.push(0xfd);old=self.trace
  def trace():
   if self.pc==0x1ffe:raise Stop()
   self.swaptrace()
  self.trace=trace
  try:self.run(5000000)
  except Stop:pass
  else:raise AssertionError(name)
  finally:self.trace=old
if __name__=='__main__':
 c=Single(wrong_first=True);c.run();assert c.mem[0x8f5]==0 and c.read('hsstatus')==1 and 'v1.1' in c.out
 assert c.swaps==['wrong',2]; print('PASS single-drive auto detection, wrong-media rejection, boot and score load; prompts:',c.swaps)
 # Score and grave save to correct disk only.
 c.mem[L['hsnames']:L['hsnames']+9]=b'TESTER\0\0\0';c.put('hslo',123);c.call('hspersist');assert c.read('hsstatus')==1
 c.mem[L['name0']:L['name0']+9]=b'PIONEER\0\0';c.put('place',14);c.put('routejump',2);c.put('loc',0);c.put('remain',35);c.put16('miles',1555);c.put('graveepitaph',2);c.call('gravewrite');d=c.media[1]
 assert d[1035*128:1037*128]==d[1037*128:1039*128];assert d[1036*128+8:1036*128+17]==b'PIONEER\0\0';assert bytes(c.media[0])==D1
 assert d[:1035*128]==D2[:1035*128] and d[1039*128:]==D2[1039*128:]
 c=Single(d);c.run();assert c.read('hslo')==123;c.call('graveinit');assert c.read('gravevalid')==1
 assert c.swaps==[2],c.swaps
 print('PASS single-drive score and grave writes, mirror, cold boot, no writes to boot disk')
 c.score_readonly=True;c.put('hslo',125);before=bytes(d);c.call('hspersist');assert c.read('hsstatus')==2 and bytes(d)==before;c.score_readonly=False
 print('PASS single-drive write protection')
 # Both menu switching paths and data loads. Fresh boot after direct-call tests.
 c=Single(d);c.run();c.press('2');assert c.textout.endswith('PRESS RETURN TO BEGIN');c.press('\rY\r');assert 'INSTRUCTIONS 1/3' in c.textout
 for i in (2,3):c.press('\r');assert f'INSTRUCTIONS {i}/3' in c.textout
 c.press('\r1\r250\r200\r40\r80\r50\r');assert c.t16('cash')==80;c.press('2\r2\r');assert c.t16('miles')>0;c.press('\x1b');assert c.mode=='graph' and 'SELECT GAME MODE' in c.out and c.read('hslo')==123
 c.press('3');assert c.read('introactive');c.press('\x1b');assert 'SELECT GAME MODE' in c.out
 print('PASS single-drive Mainframe travel, ESC return, history, score retention; swaps:',c.swaps)
