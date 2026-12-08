"""Execute assembled cartridge 6502 code with a NOR command-state model.
Models both 11-bit AMD and 15-bit SST unlock decode, not electrical hardware.
"""
import sys
sys.argv.append('--intro-only')
from diagonal_test import MiniCPU,L,ROM,BankMemory
from pathlib import Path
from functools import reduce
from operator import xor
BASE=0x40000; END=0x50000
class FlashMemory(BankMemory):
 def __init__(self,base,bank,rom,mask=0x7ff,readonly=False,cut=None):
  super().__init__(base,bank);self.flash=rom;self.mask=mask;self.state=0;self.readonly=readonly;self.cut=cut;self.programs=[];self.busy=None
 def __getitem__(self,key):
  if isinstance(key,int) and self.bank is not None and 0xa000<=key<0xc000:
   p=self.bank*8192+key-0xa000
   if self.busy is not None and self.busy[0]==p:
    pos,w,n=self.busy
    if n:
     self.busy=(pos,w,n-1);return w^0x80
    self.busy=None
   return self.flash[p]
  return super().__getitem__(key)
 def __setitem__(self,key,value):
  if isinstance(key,int) and self.bank is not None and 0xa000<=key<0xc000:
   p=self.bank*8192+key-0xa000
   assert BASE<=p<END,('write outside reserve',hex(p),value)
   a=p&self.mask
   if self.state==3:
    self.state=0
    if not self.readonly and (self.cut is None or len(self.programs)<self.cut):
     assert self.flash[p]==255
     self.flash[p]&=value;self.programs.append((p,value));self.busy=(p,value,3)
    return
   if value==0xf0:self.state=0;return
   expect=[(0x5555&self.mask,0xaa),(0x2aaa&self.mask,0x55),(0x5555&self.mask,0xa0)][self.state]
   assert (a,value)==expect,(self.state,hex(a),hex(value),expect)
   self.state+=1;return
  super().__setitem__(key,value)
def boot(rom,bank=0,mask=0x7ff,**kw):
 c=MiniCPU(bank=bank);c.keyboard=None;c.stick=15;c.mem=FlashMemory(c.mem,bank,rom,mask,**kw);c.run();assert 'SELECT GAME MODE' in c.out;assert c.mem.bank is None;return c
def ranking(c):
 n=L['hsnames'];lo=L['hslo'];hi=L['hshi']
 return [(bytes(c.mem[n+i*9:n+(i+1)*9]).split(b'\0')[0].decode(),c.mem[lo+i]+256*c.mem[hi+i]) for i in range(3)]
def qualify(c,name,points):
 c.mem[L['name0']:L['name0']+9]=name.encode().ljust(9,b'\0')
 for k,v in dict(place=16,alive=3,month=8,profession=2).items():c.mem[L[k]]=v
 c.mem[L['score']:L['score']+2]=points.to_bytes(2,'little')
 c.pc=L['enddetails'];c.sp=255;c.push(6);c.push(255)
 c.mem[0x700:0x705]=bytes([0xa2,0x60,0x4c,0x56,0xe4]);c.mem[0x3a2]=7;c.run()
 assert c.mem.bank is None and not c.score_writes and not c.sio_reads
 assert c.mem.flash[:BASE]==ROM[:BASE] and c.mem.flash[END:]==ROM[END:]
if __name__=='__main__':
 for bank,mask in [(0,0x7ff),(127,0x7fff)]:
  rom=bytearray(ROM);c=boot(rom,bank,mask);assert c.read('hsstatus')==1
  assert ranking(c)==[('B FORD',0),('E KIM',0),('H JORDAN',0)]
  for name,p in [('ALICE',1200),('BOB',900),('CAROL',1500),('DAVE',1000),('ED',800)]:qualify(c,name,p)
  expected=[('CAROL',1500),('ALICE',1200),('DAVE',1000)]
  assert ranking(c)==expected and c.read('hsstatus')==1
  assert [rom[BASE+63+i*64] for i in range(5)]==[0,0,0,0,255]
  fresh=boot(rom,bank,mask);assert ranking(fresh)==expected
  fresh.press('1h');assert 'CAROL' in fresh.out and 'Saving enabled (cartridge)' in fresh.out
  # Engraving uses persisted names.
  fresh.mem[L['place']]=6;fresh.mem[L['loc']]=1;fresh.mem[L['edition']]=0;fresh.pc=L['landmark'];fresh.run()
  asset=Path('asset6.bin').read_bytes()[3328:];actual=bytes(fresh.mem[0x9000:0x9c80]);diff=[i for i,(a,b) in enumerate(zip(actual,asset)) if a!=b]
  assert diff and all(36<=i//40<=52 and 28<=i%40<=36 for i in diff)
  # Failed write after 5 programmed bytes must preserve last committed table.
  c=boot(rom,bank,mask,cut=5);qualify(c,'FORD',2000);assert c.read('hsstatus')==2 and ranking(c)[0]==('FORD',2000)
  assert rom[BASE+4*64]!=255 and rom[BASE+4*64+63]==255
  c=boot(rom,bank,mask);assert ranking(c)==expected
  qualify(c,'KIM',2100);assert rom[BASE+5*64+63]==0 and ranking(boot(rom,bank,mask))[0]==('KIM',2100)
  # Corrupt committed latest record -> previous valid record.
  bad=bytearray(rom);bad[BASE+5*64+8]^=1;assert ranking(boot(bad,bank,mask))==expected
  # Read-only cartridges retain current session, cannot alter old data.
  before=bytes(rom);c=boot(rom,bank,mask,readonly=True);qualify(c,'NEW',2200);assert c.read('hsstatus')==2 and ranking(c)[0]==('NEW',2200) and rom==before
  # Boundary rollover; fill preceding slots with torn markers.
  roll=bytearray(ROM)
  for i in range(128):roll[BASE+i*64]=0x4f
  c=boot(roll,bank,mask);qualify(c,'NEXTBANK',2000);assert roll[BASE+8192+63]==0 and ranking(boot(roll,bank,mask))[0]==('NEXTBANK',2000)
  # Exhausted journal must refuse to write outside reserved region.
  full=bytearray(ROM)
  for i in range(1024):full[BASE+i*64]=0x4f
  c=boot(full,bank,mask);assert c.read('hsstatus')==2;before=bytes(full);qualify(c,'FULL',3000);assert c.read('hsstatus')==2 and full==before
  print('PASS boot bank',bank,'unlock mask',hex(mask),'scores, cold reboot, engravings, interrupted write, read-only, corruption, rollover, full, unchanged game region',flush=True)
