"""Exercise dual-drive retry prompts on missing/incorrect media and read error."""
from test_single import Single, S
from test_disk import D1, D2, L
class Dual(Single):
 def __init__(self):
  super().__init__();self.disks=self.media.copy()
 def swaptrace(self):
  if self.pc==S['waitreturn'] and self.mem[0x2fc]==255:
   wanted=self.mem[S['wanted']];assert wanted in (1,2)
   assert self.mem[0x8c7+16]==16+wanted and self.mem[0x8c7+22]==16+wanted
   self.disks[wanted-1]=self.media[wanted-1];self.fail_sector=None;self.swaps.append(wanted);self.mem[0x2fc]=12
c=Dual();c.run();assert c.mem[0x8f5]==1 and c.swaps==[]
c.disks[1]=bytearray(D1);c.mem[L['hsnames']:L['hsnames']+9]=b'TESTER\0\0\0';c.put('hslo',100);c.call('hspersist');assert c.swaps==[2] and c.read('hsstatus')==1
c.fail_sector=(2,820);c.call('hspersist');assert c.swaps==[2,2] and c.read('hsstatus')==1
assert bytes(c.media[0])==D1 and c.media[1][1035*128+8:1035*128+17]==b'TESTER\0\0\0'
print('PASS dual-drive wrong-media and transient sector failure, retry same sector and save to correct media')
