"""Headless CPU/logic smoke tests; CIO and Atari hardware are mocked."""
import build, random
from pathlib import Path
DISK=(Path(__file__).resolve().parent.parent/"Oregon_Trail_A8_v090_raft.atr").read_bytes()[16:]
from collections import deque
L=build.labels; data=build.data
D={v:(k,m) for k,ms in build.OPS.items() for m,v in ms.items()}
class CPU:
 def __init__(self,keys=''):
  self.mem=bytearray(65536); self.mem[build.origin:build.origin+len(data)]=data;self.a=self.x=self.y=0;self.pc=L['start'];self.c=self.n=self.z=0;self.sp=255;self.keys=deque(map(ord,keys));self.out='';self.random=random.Random(12);self.count=0;self.mem[0x58]=0;self.mem[0x59]=0x90;self.mem[0x700:0x900]=DISK[:512];self.score_disk=None;self.score_writes=[];self.score_readonly=False;self.sio_reads=[];self.fail_sector=None;self.mem[0xd010]=1;self.fire_at=None;self.pause_at=None
 def push(self,v):self.mem[0x100+self.sp]=v&255;self.sp=(self.sp-1)&255
 def pop(self):self.sp=(self.sp+1)&255;return self.mem[0x100+self.sp]
 def flag(self,v):v&=255;self.n=bool(v&128);self.z=(v==0);return v
 def rd(self,ad):
  if ad==0x2fc and self.pause_at is not None and self.pc in range(L["classicwait"],L["classicpaused"]) and self.read16("miles")>=self.pause_at:
   self.pause_at=None;return 12
  if ad==0xd010 and self.fire_at is not None and self.read("target")==self.fire_at:return 0
  return self.random.randrange(256) if ad==0xd20a else ((self.count//10)&255 if ad==0x14 else self.mem[ad])
 def word(self,ad):return self.mem[ad]+256*self.mem[(ad+1)&65535]
 def read(self,n):return self.mem[L[n]]
 def read16(self,n):return self.word(L[n])
 def run(self,limit=4000000):
  for _ in range(limit):
   self.count+=1
   if hasattr(self,"trace"):self.trace()
   if self.pc==0xe459:
    sector=self.word(0x30a); dest=self.word(0x304); n=self.word(0x308)
    if self.mem[0x301]==2:
     assert sector==720 and n==128 and self.mem[0x300]==0x31
     cmd=self.mem[0x302]
     if self.score_disk is None:self.y=0x90
     elif cmd==0x52:
      self.mem[dest:dest+n]=self.score_disk;self.y=1
     elif cmd==0x57:
      if self.score_readonly:self.y=0x90
      else:
       self.score_disk[:]=self.mem[dest:dest+n];self.score_writes.append(bytes(self.score_disk));self.y=1
     else:raise AssertionError(cmd)
     self.pc=(self.pop()+256*self.pop()+1)&65535;continue
    assert self.mem[0x300:0x304]==bytes([0x31,1,0x52,0x40]) and n==128
    self.sio_reads.append((sector,dest))
    if sector==self.fail_sector: self.y=0x90
    else:
     assert 1<=sector<=1040;self.mem[dest:dest+n]=DISK[(sector-1)*128:sector*128];self.y=1
    self.pc=(self.pop()+256*self.pop()+1)&65535;continue
   if self.pc==0xe456:
    if self.x==0 and self.mem[0x342]==3:
     assert self.mem[0x6a]==0xc0 and self.mem[0x34a]==12
     self.mem[0x58:0x5a]=bytes([0x40,0xbc]);self.screenopened=True;self.y=1
    elif self.x==0 and self.mem[0x342]==11:
     if self.a==125:self.out=''
     else:self.out+='\n' if self.a==155 else chr(self.a)
    elif self.x==0x60 and self.mem[0x3a2]==7:
     if not self.keys:return
     self.a=self.keys.popleft();self.y=1
    self.pc=(self.pop()+256*self.pop()+1)&65535;continue
   op,mode=D[self.mem[self.pc]];self.pc+=1;ad=None;v=None
   if mode in ('imm','zp','indy','rel'):
    b=self.mem[self.pc];self.pc+=1
    if mode=='imm' or mode=='rel':v=b
    elif mode=='zp':ad=b
    else:ad=(self.mem[b]+256*self.mem[(b+1)&255]+self.y)&65535
   elif mode in ('abs','absx','absy'):
    ad=self.word(self.pc);self.pc+=2
    if mode=='absx':ad=(ad+self.x)&65535
    if mode=='absy':ad=(ad+self.y)&65535
   if ad is not None:v=self.rd(ad)
   if op=='LDA':self.a=self.flag(v)
   elif op=='LDX':self.x=self.flag(v)
   elif op=='LDY':self.y=self.flag(v)
   elif op in ('STA','STX','STY'):self.mem[ad]=getattr(self,op[-1].lower())
   elif op=='TXS':self.sp=self.x
   elif op=='PHA':self.push(self.a)
   elif op=='PLA':self.a=self.flag(self.pop())
   elif op in ('TAX','TAY','TXA','TYA'):setattr(self,op[2].lower(),self.flag(getattr(self,op[1].lower())))
   elif op in ('INX','INY','DEX','DEY'):
    r=op[-1].lower();setattr(self,r,self.flag(getattr(self,r)+(1 if op.startswith('IN') else -1)))
   elif op in ('INC','DEC'):self.mem[ad]=self.flag(v+(1 if op=='INC' else -1))
   elif op in ('CMP','CPX','CPY'):
    r=getattr(self,{'CMP':'a','CPX':'x','CPY':'y'}[op]);self.c=r>=v;self.flag(r-v)
   elif op=='ADC':r=self.a+v+self.c;self.c=r>255;self.a=self.flag(r)
   elif op=='SBC':r=self.a-v-(1-self.c);self.c=r>=0;self.a=self.flag(r)
   elif op=='AND':self.a=self.flag(self.a&v)
   elif op=='ORA':self.a=self.flag(self.a|v)
   elif op=='EOR':self.a=self.flag(self.a^v)
   elif op=='CLC':self.c=0
   elif op=='SEC':self.c=1
   elif op=='ASL':
    r=self.a if mode=='acc' else v;self.c=bool(r&128);r=self.flag(r<<1)
    if mode=='acc':self.a=r
    else:self.mem[ad]=r
   elif op=='LSR':
    r=self.a if mode=='acc' else v;self.c=r&1;r=self.flag(r>>1)
    if mode=='acc':self.a=r
    else:self.mem[ad]=r
   elif op=='ROL':
    r=self.a if mode=='acc' else v;old=self.c;self.c=bool(r&128);r=self.flag((r<<1)|old)
    if mode=='acc':self.a=r
    else:self.mem[ad]=r
   elif op=='ROR':
    r=self.a if mode=='acc' else v;old=self.c;self.c=r&1;r=self.flag((r>>1)|(old<<7))
    if mode=='acc':self.a=r
    else:self.mem[ad]=r
   elif op=='ROL':
    r=self.a if mode=='acc' else v;old=self.c;self.c=bool(r&128);r=self.flag((r<<1)|old)
    if mode=='acc':self.a=r
    else:self.mem[ad]=r
   elif op=='JMP':self.pc=ad
   elif op=='JSR':r=self.pc-1;self.push(r>>8);self.push(r);self.pc=ad
   elif op=='RTS':self.pc=(self.pop()+256*self.pop()+1)&65535
   elif op in ('BEQ','BNE','BCC','BCS','BMI','BPL'):
    if {'BEQ':self.z,'BNE':not self.z,'BCC':not self.c,'BCS':self.c,'BMI':self.n,'BPL':not self.n}[op]:self.pc=(self.pc+(v if v<128 else v-256))&65535
   elif op in ('CLD','SEI','CLI','NOP'):pass
   else:raise Exception(op)
  raise Exception(f'CPU limit at {self.pc:04x}: {self.out}')
 def press(self,keys):self.keys.extend(map(ord,keys));self.run()

def test():
 c=CPU();c.run();assert 'SELECT AN EDITION' in c.out;c.press('2');assert 'Instructions' in c.out and '1600' in c.out,c.out
 c.press('1'+'\x1b'*5+'1');assert 'SUPPLY STORE' in c.out,c.out
 c.press('11'+'2'*12+'3'*4+'4'*5+'5'*2+'6');assert c.read16('food')==1200 and c.read('oxen')==4 and c.read16('money')==1202,(c.read16('money'),c.out)
 print('Title, name selection, shop, and initial inventory OK')
 c.press('2');assert 'Leader: 100/100' in c.out,c.out;c.press(' ')
 c.press('1');assert c.read16('miles')==60 and c.read16('food')==1125,c.out
 c.press('1');assert c.read('place')==1 and c.read('loc')==1,c.out
 c.press('1');assert 'RIVER CROSSING' in c.out;c.press('3');assert c.read('loc')==0,c.out
 c.press('8');assert 'Willamette Valley' in c.out;c.press(' ')
 print('Travel, daily food consumption, arrival, ferry, map OK')
 # End-to-end journey: replenish supplies at forts, ferry crossings, rest if needed
 for i in range(220):
  if 'JOURNEY COMPLETE' in c.out:break
  if c.read('loc') and c.mem[L['types']+c.read('place')]==1:
   c.press('6')
   for _ in range(12):
    if c.read16('food')>=1500 or c.read16('money')<20:break
    c.press('2')
   c.press('6')
  if c.read('loc') and c.mem[L['types']+c.read('place')]==2:c.press('1 3')
  else:c.press('1')
  if c.read('sceneactive') and c.read('remain')==0:c.press('n')
  if 'JOURNEY COMPLETE' in c.out:break
  if c.read16('food')<60 and c.read16('money')>=10:
   c.press('61')
 print(c.out)
 assert 'You reached the Willamette Valley!' in c.out,c.out
 print('End-to-end victory verified with mocked Atari OS and RNG.')
 h=CPU();h.run();h.press('21'+'Alice\x1b'+'\x1b'*4+'2'+'1'+'2'*3+'3'+'6');h.press('1');assert h.read('loc')==0
 h.fire_at=20;before=h.read16('food');h.press('5 ');assert 'Good shot!' in h.out and h.read16('food')==before+85,h.out
 h.fire_at=4;before=h.read16('food');h.press('5 ');assert 'deer escaped' in h.out and h.read16('food')==before-15,h.out
 h.press('2');assert 'Alice: 100/100' in h.out,h.out
 print('Named party and hunting hit/miss paths verified.')
def test_classic():
 c=CPU();c.run();c.press('1');assert c.read('edition')==0 and c.mem[0x2c6]==0
 c.press('52');assert 'future release' in c.out
 c.press(' 1');assert c.read('edition')==0
 c.press('1'+'\x1b'*5+'1'+' '+ '2\r1200\r5\r4\r2\r2\r2\r6y')
 assert 'What is your choice?' in c.out
 c.press('42');assert c.read('pace')==2 and 'What is your choice?' in c.out
 c.press('41');c.press('52');assert c.read('ration')==2 and 'What is your choice?' in c.out
 c.press('53');c.pause_at=24;c.press('1');assert c.read16('miles')==24 and c.read('loc')==0 and 'What is your choice?' in c.out,c.out
 c.press('1');assert c.read('sceneactive')==1 and c.read('remain')==0 and c.read16('miles')==102,c.out
 c.press('n');assert c.read('place')==1 and c.read('sceneactive')==0,c.out
 c.press('1 3');assert c.read('loc')==0
 c.press('3')
 if c.word(0x58)>=0xb000:
  assert c.read('sceneactive') and c.read('landwhich')==17
 else:
  assert 'Willamette Valley' in c.out
 c.press(' ')
 for i in range(220):
  if 'JOURNEY COMPLETE' in c.out:break
  if c.read('loc') and c.mem[L['types']+c.read('place')]==1:
   c.press('7')
   qty=min(1500-c.read16('food'),c.read16('money')*20//9)
   if qty>0:c.press('2'+str(qty)+'\r')
   c.press('6y')
  if c.read('loc') and c.mem[L['types']+c.read('place')]==2:c.press('1 3')
  else:c.press('1')
  if c.read('sceneactive') and c.read('remain')==0:c.press('n')
  if 'JOURNEY COMPLETE' in c.out:break
  if c.read16('food')<60 and c.read16('money')>=10:c.press('71')
 assert 'You reached the Willamette Valley!' in c.out,c.out
 print('Classic: edition selection, independent pace/rations, daily travel, pause/resume, ferry, map and victory verified.')
 print(c.out)
if __name__=='__main__':test_classic()
