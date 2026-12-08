"""Targeted milestones 0.7.1/0.7.2 tests, mocked CPU and OS, no ANTIC rendering."""
import sys
sys.argv.append('--intro-only')
from test import CPU,L
from panel_test import begin,text
from pathlib import Path
import build
class VariantMixin:
 def rd(self,ad):
  if ad==0xd20a:
   caller=self.word(0x100+((self.sp+1)&255))
   if caller==L['randomevent']+2:return self.event
   if caller==L['disease']+7:return self.variant
   if caller in [L[k]+2 for k in ['eventfood','eventfind','eventweather','eventox']]:return self.variant
   return 0
  return super().rd(ad)
class VariantCPU(VariantMixin,CPU):pass

def events(c,event,variant,dead=False,full=False):
 c.event=event;c.variant=variant;begin(c)
 c.mem[L['place']]=4;c.mem[L['loc']]=0;c.mem[L['remain']]=150
 if dead:c.mem[L['health']]=5
 if full:c.mem[L['wheels']]=3;c.mem[L['spares']]=7
 before=c.read16('food');days=c.read16('days');wheels=c.read('wheels');spares=c.read('spares');alive=c.read('alive')
 c.press('1');screen='\n'.join(text(c));assert c.read('sceneactive') and c.word(0x230)==0x8800
 if event==0:
  names=['ILL','DYSENTERY','CHOLERA','MEASLES','TYPHOID','SNAKE','FEVER','EXHAUST']
  losses=[30,40,45,25,35,30,20,15]
  assert names[variant] in screen,screen
  assert c.mem[L['health']]==(0 if dead else 100-losses[variant]);assert c.read('alive')==alive-int(dead)
  if dead:assert 'DIED' in screen,screen
  assert c.read16('food')==before-75
 else:
  msgs={2:'FOUND WILD FRUIT',3:'ABANDONED WAGON:',4:'LOST THE TRAIL',5:'BAD WATER'}
  assert msgs[event] in screen,screen
  kind={2:5,3:6,4:7,5:8}[event];assert c.read('trailkind')==kind
  sym=['fruitart','findart','lostart','waterart'][kind-5];a=L[sym]-build.origin;assert c.mem[0x8700:0x8740]==build.data[a:a+64]
  assert c.read16('food')==before-75+({2:30,3:20 if full else 0,4:-15,5:-15}[event]);assert c.read16('days')==days+5+int(event in (4,5))
  assert c.read('wheels')==wheels+int(event==3 and not full);assert c.read('spares')==spares+int(event==3 and not full)
 assert 'PRESS SPACE TO CONTINUE' in screen
 c.press(' ');assert not c.read('sceneactive') and 'What is your choice?' in c.out
 print('Event',event,variant,'fatal',dead,'full',full,'OK')

def screens(c):
 begin(c);c.mem[L['health']+2]=0;c.mem[L['alive']]=4
 c.press('2');t=text(c);assert c.read('introactive') and c.word(0x230)==0xa000 and c.mem[0x2f4]==0xe0
 assert c.mem[0x9000:0x9780]==Path('supplies_art.bin').read_bytes();assert t[0].strip()=='YOUR SUPPLIES';assert t[2].split()==['4','1200','5','80'];assert t[4].split()==['2','2','2','1162.00'];assert 'JAMES' in t[8] and 'DECEASED' in t[8];assert 'PRESS SPACE BAR TO CONTINUE' in t[12]
 assert c.mem[0x2c6]==0 and c.mem[0x2c8]==0
 c.press(' ');assert not c.read('sceneactive') and not c.read('introactive') and c.mem[0x22f]==0x22
 for place,names in [(0,['MILES HENDRICKS','SARAH MILLER']),(1,['THOMAS REED','RUTH COOPER']),(3,['JAMES CARTER','ABIGAIL PRICE']),(6,['SAMUEL HAYES','MARTHA BELL']),(10,['DANIEL CLARK','ELIZA MORGAN']),(14,['HENRY BROOKS','JANE WALKER'])]:
  c.mem[L['place']]=place
  for name in names:
   c.press('0');assert name in '\n'.join(text(c)) and c.read('introactive');c.press(' ');assert not c.read('introactive')
 print('Supplies exact artwork/live inventory/health, all twelve conversations, return to menu OK')
if __name__=='__main__':
 for i in range(8):events(VariantCPU(),0,i)
 events(VariantCPU(),0,1,dead=True)
 for i in (2,3,4,5):events(VariantCPU(),i,1)
 events(VariantCPU(),3,1,full=True)
 screens(CPU())
 if '--disk-only' not in sys.argv:
  from cart_test import CartCPU
  class VariantCart(VariantMixin,CartCPU):pass
  for bank in (0,127):
   screens(CartCPU(bank=bank))
   events(VariantCart(bank=bank),0,2)
   events(VariantCart(bank=bank),3,1)
