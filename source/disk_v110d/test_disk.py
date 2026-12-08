from pathlib import Path
import re,struct
import test
from test import CPU,L
root=Path(__file__).resolve().parent
D1=(root.parent/'Oregon_Trail_A8_v110_D1_Boot.atr').read_bytes()[16:]
D2=(root.parent/'Oregon_Trail_A8_v110_D2_Data.atr').read_bytes()[16:]
ROM=(root.parent/'Oregon_Trail_A8_v100.car').read_bytes()[16:]
T={k:int(v,16) for k,v in re.findall(r'^(\w+) = \$([0-9a-fA-F]+)$',(root/'mainframe/symbols.txt').read_text(),re.M)}
test.D.update({0xd1:('CMP','indy'),0x31:('AND','indy'),0x5d:('EOR','absx')})
class Stop(Exception):pass
class DiskCPU(CPU):
 def __init__(self,d2=None):
  super().__init__();self.disks=[bytearray(D1),bytearray(D2) if d2 is None else d2];self.mem[0x700:0xc000]=bytes(0xb900);self.mem[0x700:0x900]=D1[:512];self.mem[0x58:0x5a]=bytes([0x40,0xbc]);self.mem[0x6a]=0xc0;self.mem[0xd301]=0xff;self.mem[0xd01f]=7;self.mode='graph';self.textout='';self.loads=0;self.pc=0x706
  self.push(0x1f);self.push(0xff)
 def trace(self):
  if self.pc==0x0890:self.mode='loading'
  if self.pc==0x1800 and self.mode=='loading':
   assert self.mem[0x1800:0x7ff6]==ROM[0x50000:0x567f6];self.mode='text';self.textout='';self.loads+=1
  if self.pc==0x08a0:self.mode='graph'
  if self.mode=='text' and self.pc==T['put']:self.textout+='\n' if self.a in (10,155) else chr(self.a)
 def rd(self,ad):
  if self.mode=='text' and 0x12<=ad<=0x14:return ((self.count//1000)>>(8*(0x14-ad)))&255
  return super().rd(ad)
 def press(self,keys,limit=15000000):self.keys.extend(map(ord,keys));self.run(limit)
 def t16(self,k):return self.word(T[k])
 def call(self,name):
  self.pc=L[name];self.push(0x1f);self.push(0xfd);old=self.trace
  def trace():
   if self.pc==0x1ffe:raise Stop()
  self.trace=trace
  try:self.run(4000000)
  except Stop:pass
  else:raise AssertionError(name)
  finally:self.trace=old
 def put(self,k,v):self.mem[L[k]]=v
 def put16(self,k,v):self.mem[L[k]:L[k]+2]=v.to_bytes(2,'little')
if __name__=='__main__':
 c=DiskCPU();c.run();assert 'SELECT GAME MODE' in c.out and 'v1.1' in c.out and c.read('hsstatus')==1
 print('PASS boot via four sectors, resident game, disk reader, editor and score load',flush=True)
 c.mem[L['hsnames']:L['hsnames']+9]=b'TESTER\0\0\0';c.put('hslo',123);c.call('hspersist');assert c.read('hsstatus')==1
 c.mem[L['name0']:L['name0']+9]=b'PIONEER\0\0';c.put('place',14);c.put('routejump',2);c.put('loc',0);c.put('remain',35);c.put16('miles',1555);c.put('graveepitaph',2);c.call('gravewrite')
 disk=c.disks[1];assert disk[1035*128:1035*128+8]==b'OTDS110!' and disk[1036*128+8:1036*128+17]==b'PIONEER\0\0';assert disk[1035*128:1037*128]==disk[1037*128:1039*128]
 assert disk[:1035*128]==D2[:1035*128] and disk[1039*128:]==D2[1039*128:]
 c=DiskCPU(disk);c.run();assert c.read('hslo')==123 and c.mem[L['hsnames']:L['hsnames']+9]==b'TESTER\0\0\0';c.call('graveinit');assert c.read('gravevalid')==1 and c.mem[L['gravedata']:L['gravedata']+15]==b'PIONEER\0\0'+(1555).to_bytes(2,'little')+bytes([14,2,2,35]);print('PASS disk writes, cold reboot, score and grave, backup mirrors, no asset writes',flush=True)
 bad=bytearray(disk);bad[1035*128]=0;bad[1036*128]=0;c=DiskCPU(bad);c.run();c.call('graveinit');assert c.read('hslo')==123 and c.read('gravevalid')==1;print('PASS recovery from corrupted primary records',flush=True)
 c.score_readonly=True;c.put('hslo',125);before=bytes(bad);c.call('hspersist');assert c.read('hsstatus')==2 and bytes(bad)==before;print('PASS write-protected data disk does not change data',flush=True)
 c=DiskCPU(disk);c.run();scores=bytes(c.mem[L['hsnames']:L['hsnames']+110]);c.press('2');assert c.textout.endswith('PRESS RETURN TO BEGIN');c.press('\rY\r');assert 'INSTRUCTIONS 1/3' in c.textout
 for i in (2,3):c.press('\r');assert f'INSTRUCTIONS {i}/3' in c.textout
 c.press('\r1\r250\r200\r40\r80\r50\r');assert c.t16('cash')==80;c.press('2\r2\r');assert c.t16('miles')>0;c.press('\x1b');assert c.mode=='graph' and 'SELECT GAME MODE' in c.out and bytes(c.mem[L['hsnames']:L['hsnames']+110])==scores
 c.press('3');assert c.read('introactive') and c.mem[c.word(0x58):c.word(0x58)+768]==(root/'history_pages.bin').read_bytes()[:768];c.press('\x1b');assert 'SELECT GAME MODE' in c.out
 print('PASS Mainframe exact payload, instructions, purchases, travel, ESC return, session scores and history',flush=True)
 c.press('1');assert c.read('introactive');print('PASS graphical title and occupation menu',flush=True)
