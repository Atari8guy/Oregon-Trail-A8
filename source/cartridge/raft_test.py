import sys
sys.argv.append('--intro-only')
from test import L
from cart_test import CartCPU
from pathlib import Path
R={k:int(v[1:],16) for k,v in (l.split(' = ') for l in Path('raft_symbols.txt').read_text().splitlines())}
class RaftCPU(CartCPU):
 def rd(self,ad):
  if ad==0x14 and R['rloop']<=self.pc<R['rscroll'] or ad==0x14 and R['rfinish']<=self.pc<R['rmenu']:
   # Clock advances in polling as well as rendering; use 1000 instructions/tick.
   if not hasattr(self,'rclock'):self.rclock=self.count
   return ((self.count-self.rclock)//1000)&255
  if ad==0x278 and R['rloop']<=self.pc<R['rscroll']:
   return self.stick
  return super().rd(ad)
 def run(self,limit=15000000):return super().run(limit)
def begin(c):
 c.run();assert 'SELECT GAME MODE' in c.out
 assert bytes(c.mem[0x9000:0x93c0])==Path('title_bitmap.bin').read_bytes()
 assert c.read('sceneactive') and c.read('introactive')
 c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
 assert 'What is your choice?' in c.out,c.out
 c.mem[L['place']]=15;c.mem[L['loc']]=1;c.mem[L['remain']]=0
 c.mem[L['miles']:L['miles']+2]=(1849).to_bytes(2,'little')
 c.pc=L['main'];c.run();c.press('1');assert 'Raft down the Columbia River' in c.out,c.out
for bank,stick in [(0,15),(127,11)]:
 c=RaftCPU(bank=bank);c.stick=stick;begin(c)
 before=c.read16('food');days=c.read16('days');money=c.read16('money')
 c.press('3');assert c.read('place')==15 and c.read('loc')==1 and c.read16('food')==before
 c.press('1');c.press('1');assert 'RAFTING THE COLUMBIA' in c.out
 c.press('\x1b');assert c.read('place')==15 and c.read16('days')==days
 c.press('1');c.press('1');c.press(' ')
 assert c.read('sceneactive') and c.mem[R['rsteps']]==0 and c.mem.bank is None
 hits=c.mem[R['rhits']];loss=c.word(R['rloss']);assert loss==min(before,20*hits)
 assert c.read16('food')==before-loss
 hud=c.word(0xa01a);text='\n'.join(''.join(chr((v&127)+32) for v in c.mem[hud+i*40:hud+(i+1)*40]) for i in range(4));assert 'YOU REACHED THE END OF THE RIVER!' in text and str(loss)+' LB' in text,text
 print(bank,'raft completed, hits',hits,'loss',loss,'position',c.mem[R['rx']],flush=True)
 if stick==11:assert c.mem[R['rx']]==0 and hits>0
 c.press(' ');assert c.read('place')==16 and c.read16('miles')==1949 and c.read16('days')==days+2 and c.read16('food')==before-loss-30 and c.read16('money')==money
 assert not c.read('sceneactive') and c.mem[0x2f4]==0x80 and c.mem[0x22f]==0x22 and c.mem.bank is None
 assert 'JOURNEY COMPLETE' in c.out,c.out
print('PASS both cart variants: route choice, cancel, raft scrolling/collisions, results and victory')
c=RaftCPU(bank=127);c.stick=15;begin(c);c.pause_at=1861;c.press('2');assert c.read('place')==15 and not c.read('loc') and c.read16('miles')>1849;print('PASS overland route resumes ordinary trail travel')
