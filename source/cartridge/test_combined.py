"""Exercise real banked cartridge bytes using the headless CPU/OS model."""
from pathlib import Path
import sys, re, struct
sys.argv.append('--intro-only')
exec(Path('cart_test.py').read_text().split('# CPU mock')[0])
T={k:int(v,16) for k,v in re.findall(r'^(\w+) = \$([0-9a-fA-F]+)$',Path('mainframe/symbols.txt').read_text(),re.M)}
# New addressing modes used by the text engine.
import test
test.D.update({0xd1:('CMP','indy'),0x31:('AND','indy'),0x5d:('EOR','absx')})
from collections import deque
xex=Path('mainframe/Oregon_Trail_Mainframe_v0991c.xex').read_bytes()
_,lo,hi=struct.unpack('<HHH',xex[:6]); payload=xex[6:6+hi-lo+1]
assert ROM[0x50000:0x50000+len(payload)]==payload
# Verify the exact ANTIC fetch paths for both display lists.
def video(c):
 start=c.word(0x230); pc=start; rows=[]; addr=0
 def fetch():
  nonlocal pc
  v=c.mem[pc];pc=(pc&0xfc00)|((pc+1)&0x3ff);return v
 for i in range(210):
  op=fetch()
  if op==0x41:
   assert fetch()+256*fetch()==start and len(rows)==192
   break
  if op==0x70:continue
  assert op in (0x4f,0x0f),hex(op)
  if op==0x4f:addr=fetch()+256*fetch()
  assert (addr&4095)+40<=4096
  rows.append(addr);addr=(addr&0xf000)|((addr+40)&4095)
 else:raise AssertionError('missing JVB')
 expected=[]
 for i in range(24):
  r=(c.mem[T['top']]+i)%25; a=0x8000+(r%12)*320+(r//12)*4096
  expected.extend(a+j*40 for j in range(8))
 assert rows==expected and start in (0x7e00,0x7f00) and c.mem[0x22f]==34
 assert c.mem[0x2c6]==0x20 and c.mem[0x2c5]==0x2e and c.mem.bank is None
 return b''.join(c.mem[a:a+40] for a in rows)
class Combined(CartCPU):
 def __init__(self,bank):
  super().__init__(bank=bank);self.textout='';self.mode='graph';self.loads=0
 def trace(self):
  if self.pc==0x0890:self.mode='loading'
  if self.pc==0x1800 and self.mode=='loading':
   assert self.mem[lo:hi+1]==payload
   self.mode='text';self.loads+=1;self.textout=''
  if self.pc==0x08a0:self.mode='graph'
  if self.mode=='text' and self.pc==T['put']:
   self.textout+='\n' if self.a in (10,155) else chr(self.a)
 def rd(self,ad):
  if self.mode=='text' and 0x12<=ad<=0x14:return ((self.count//1000)>>(8*(0x14-ad)))&255
  return super().rd(ad)
 def press(self,keys,limit=15000000):
  self.keys.extend(map(ord,keys));self.run(limit)
 def t16(self,k):return self.word(T[k])
for bank in (0,127):
 c=Combined(bank);c.run(); assert 'SELECT GAME MODE' in c.out
 # Set a non-default session score and name, without D2.
 c.mem[L['hsnames']:L['hsnames']+9]=b'TESTER\0\0\0'; c.mem[L['hslo']]=123
 scores=bytes(c.mem[L['hsnames']:L['hsnames']+110]); sp=c.sp
 c.press('2');assert 'ATARI MAINFRAME' in c.textout and c.textout.endswith('PRESS RETURN TO BEGIN'); title=video(c)
 c.press('ABC ');assert video(c)==title
 c.press('\r');assert 'ESC RETURNS TO THE MENU.' in c.textout
 c.press('Y\r');assert 'INSTRUCTIONS 1/3' in c.textout;video(c)
 for i in (2,3):
  c.press('\r');assert f'INSTRUCTIONS {i}/3' in c.textout and c.mem[T['top']]==0;video(c)
 c.press('\r');assert 'HOW GOOD A SHOT' in c.textout;video(c)
 c.press('1\r250\r200\r40\r80\r50\r');assert c.t16('cash')==80 and c.t16('bullets')==2000;video(c)
 c.press('2\r2\r');assert c.t16('miles')>0;video(c)
 c.press('\x1b');assert c.mode=='graph' and 'SELECT GAME MODE' in c.out and c.sp==sp
 assert bytes(c.mem[L['hsnames']:L['hsnames']+110])==scores
 c.press('3'); assert c.read('introactive') and c.mem[c.word(0x58):c.word(0x58)+768]==Path('history_pages.bin').read_bytes()[:768]
 c.press('\x1b');assert 'SELECT GAME MODE' in c.out
 # Test death, replay, and NO returning rather than looping forever.
 c.press('2');c.press('\rN\r5\r200\r0\r0\r0\r0\r2\r');assert 'STARVED TO DEATH' in c.textout
 c.press('N\rN\rY\r');assert 'PLAY AGAIN' in c.textout
 c.press('Y\r');assert c.textout.endswith('PRESS RETURN TO BEGIN');assert video(c)==title
 c.press('\rN\r5\r200\r0\r0\r0\r0\r2\rN\rN\rN\rN\r');assert c.mode=='graph' and 'SELECT GAME MODE' in c.out
 assert bytes(c.mem[L['hsnames']:L['hsnames']+110])==scores and c.sp==sp
 c.press('1');assert c.read('introactive') and 'BANKER FROM BOSTON' in ''.join(chr((v&127)+32) for v in c.mem[c.word(0x58):c.word(0x58)+800]);assert not c.mem.romwrites
 print('PASS bank',bank,'entry, exact loaded payload, amber video, purchases, travel, ESC, session scores, history, death, replay, NO, graphical menu',flush=True)
# A successful mainframe journey through the real loaded cartridge payload.
for seed in range(1,9):
 c=Combined(127);c.random.seed(seed);c.run();c.press('2\rN\r1\r300\r150\r50\r80\r70\r')
 for i in range(150):
  tail=c.textout[-450:]
  if 'PLAY AGAIN (YES/NO)? ' in tail:break
  if tail.endswith(('WOULD YOU LIKE A MINISTER? ','WOULD YOU LIKE A FANCY FUNERAL? ','WOULD YOU LIKE US TO INFORM YOUR NEXT OF KIN? ')):key='N'
  elif tail.endswith('OR (3) CONTINUE? '):key='2' if c.t16('food')<85 and c.t16('bullets')>=40 else '3'
  elif tail.endswith('OR (2) CONTINUE? '):key='1' if c.t16('food')<85 and c.t16('bullets')>=40 else '2'
  elif tail.endswith('OR (3) WELL? '):key='2' if c.t16('food')>=18 else '1'
  elif 'TACTICS:' in tail and tail.endswith('? '):key='2'
  elif tail.endswith(' ? ') and 'TYPE ' in tail:key=tail.rsplit('TYPE ',1)[1].split()[0]
  else:raise AssertionError(tail)
  c.press(key+'\r');video(c)
 else:raise AssertionError('no ending')
 if 'YOU FINALLY ARRIVED' in c.textout:
  c.press('N\r');assert c.mode=='graph' and 'SELECT GAME MODE' in c.out
  print('PASS full successful mainframe journey and NO return, seed',seed,flush=True);break
else:raise AssertionError('no successful journey')
