"""Forced random events using CPU/OS mocks, with actual disk/cartridge boot code."""
import sys
sys.argv.append('--intro-only')
from test import CPU,L
from panel_test import begin,text
import build
class EventMixin:
 def rd(self,ad):
  if ad==0xd20a:
   caller=self.mem[0x100+((self.sp+1)&255)]+256*self.mem[0x100+((self.sp+2)&255)]
   if caller==L['randomevent']+2:return self.event
   return 0
  return super().rd(ad)
class EventCPU(EventMixin,CPU):pass

def check(c,event,dead=False):
 c.event=event;begin(c)
 c.mem[L['place']]=4;c.mem[L['loc']]=0;c.mem[L['remain']]=150
 if dead:c.mem[L['health']]=20
 before=c.read16('food');days=c.read16('days');ox=c.read('oxen');alive=c.read('alive')
 c.press('1')
 screen='\n'.join(text(c));expected={0:'LEADER HAS DIED OF ILLNESS' if dead else 'LEADER HAS FALLEN ILL',2:'SOME OF YOUR FOOD SPOILED',3:'A THIEF STOLE SOME FOOD',4:'SEVERE WEATHER. LOST ONE DAY',5:'AN OX WAS INJURED.'}[event]
 assert expected in screen,screen
 assert 'PRESS SPACE TO CONTINUE' in screen and 'MILES TRAVELED:' in screen
 assert c.read('sceneactive') and c.word(0x230)==0x8800
 assert c.mem[0x880d:0x8812]==bytes([2]*5)
 kind={0:0,2:1,3:2,4:3,5:4}[event]
 assert c.mem[0x8700:0x8740]==build.data[L['trailart'+str(kind)]-build.origin:L['trailart'+str(kind)]-build.origin+64]
 base=c.word(0x58);assert c.mem[base+250:base+254]==bytes(range(96,100));assert c.mem[base+290:base+294]==bytes(range(100,104))
 delay=int(event in (4,5));assert c.read16('days')==days+5+delay
 assert c.read16('food')==before-(5+delay)*15-(40 if event in (2,3) else 0)
 assert c.read('oxen')==ox and c.read('alive')==alive-int(dead)
 if event==0:assert c.mem[L['health']]==(0 if dead else 70)
 if event==4:assert c.read('weather')==3
 c.press('x');assert c.read('sceneactive')
 c.press(' ');assert not c.read('sceneactive') and 'What is your choice?' in c.out
 print(expected, 'art, effect, acknowledgment and menu OK')
if __name__=='__main__':
 for event in (0,2,3,4,5):check(EventCPU(),event)
 check(EventCPU(),0,True)
 if '--disk-only' not in sys.argv:
  from cart_test import CartCPU
  class EventCart(EventMixin,CartCPU):pass
  for bank in (0,127):
   for event in (0,2,3,4,5):check(EventCart(bank=bank),event)
