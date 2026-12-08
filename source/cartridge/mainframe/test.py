import build, random
from collections import deque
L=build.labels; data=build.data
D={v:(k,m) for k,ms in build.OPS.items() for m,v in ms.items()}
class CPU:
 def __init__(self,keys=''):
  self.mem=bytearray(65536); self.mem[build.origin:build.origin+len(data)]=data;self.a=self.x=self.y=0;self.pc=L['start'];self.c=self.n=self.z=0;self.sp=255;self.keys=deque(map(ord,keys));self.out='';self.random=random.Random(12);self.count=0;self.mem[0x58]=0;self.mem[0x59]=0x90;self.score_disk=None;self.score_writes=[];self.score_readonly=False;self.sio_reads=[];self.fail_sector=None;self.mem[0xd010]=1;self.fire_at=None;self.pause_at=None
 def push(self,v):self.mem[0x100+self.sp]=v&255;self.sp=(self.sp-1)&255
 def pop(self):self.sp=(self.sp+1)&255;return self.mem[0x100+self.sp]
 def flag(self,v):v&=255;self.n=bool(v&128);self.z=(v==0);return v
 def rd(self,ad):
  return self.random.randrange(256) if ad==0xd20a else (((self.count//1000)>>(8*(0x14-ad)))&255 if 0x12<=ad<=0x14 else self.mem[ad])
 def word(self,ad):return self.mem[ad]+256*self.mem[(ad+1)&65535]
 def read(self,n):return self.mem[L[n]]
 def read16(self,n):return self.word(L[n])
 def run(self,limit=4000000):
  for _ in range(limit):
   self.count+=1
   if self.pc==L['put']:
    self.out+='\n' if self.a in (10,155) else chr(self.a)
   if self.pc==0xe456:
    if self.mem[0x3a2]==7:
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
if __name__=='__main__':
 c=CPU();c.run();assert 'PRESS RETURN TO BEGIN' in c.out;c.press('X\r');assert 'INSTRUCTIONS' in c.out
 c.press('N\r1\r250\r200\r40\r80\r50\r');print(c.out[-600:]);assert c.read16('cash')==80 and c.read16('bullets')==2000
 assert c.read16('food')==200 and c.read16('ox')==250
 assert c.mem[0x22f]==34 and c.mem[0x2c6]==0x20
 c.press('2\r2\r'); print(c.out[-600:]);assert c.read16('miles')>0
 print('CPU smoke test passed')
