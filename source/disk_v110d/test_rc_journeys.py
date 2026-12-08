"""Integrated disk journeys, using actual shipped 6502 bytes and modeled I/O."""
from test_disk import DiskCPU,L,T
from test_single import Single
import sys

def mainframe(base,rate,seed):
 class Text(base):
  def rd(self,a):
   if a==0xd014:return 14 if rate==60 else 0
   return super().rd(a)
 c=Text();c.random.seed(seed);c.run();c.press('2\rN\r1\r300\r150\r50\r80\r70\r')
 for i in range(180):
  tail=c.textout[-450:]
  if 'PLAY AGAIN (YES/NO)? ' in tail:break
  if tail.endswith(('WOULD YOU LIKE A MINISTER? ','WOULD YOU LIKE A FANCY FUNERAL? ','WOULD YOU LIKE US TO INFORM YOUR NEXT OF KIN? ')):key='N'
  elif tail.endswith('OR (3) CONTINUE? '):key='2' if c.t16('food')<85 and c.t16('bullets')>=40 else '3'
  elif tail.endswith('OR (2) CONTINUE? '):key='1' if c.t16('food')<85 and c.t16('bullets')>=40 else '2'
  elif tail.endswith('OR (3) WELL? '):key='2' if c.t16('food')>=18 else '1'
  elif 'TACTICS:' in tail and tail.endswith('? '):key='2'
  elif tail.endswith(' ? ') and 'TYPE ' in tail:key=tail.rsplit('TYPE ',1)[1].split()[0]
  else:raise AssertionError(tail)
  c.press(key+'\r')
 else:raise AssertionError('no ending')
 win='YOU FINALLY ARRIVED' in c.textout
 print(base.__name__,rate,seed,'win' if win else 'death',c.t16('miles'),flush=True)
 c.press('N\r');assert c.mode=='graph' and 'SELECT GAME MODE' in c.out
 if base==Single:assert c.swaps==[2,1,2],c.swaps
 return win
if __name__=='__main__':
 rate=int(sys.argv[1]);base=Single if sys.argv[2]=='single' else DiskCPU
 for seed in range(1,9):
  if mainframe(base,rate,seed):break
 else:raise AssertionError('no victory')
 print('PASS full Mainframe victory and menu return',flush=True)
