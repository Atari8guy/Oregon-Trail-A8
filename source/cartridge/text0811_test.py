"""Test both abandoned-wagon outcomes, including glyph codes and intact borders."""
import sys
sys.argv.append('--intro-only')
from milestone072_test import VariantCPU,VariantMixin,events
from panel_test import begin,text
from cart_test import CartCPU
from test import L
class VariantCart(VariantMixin,CartCPU):pass

def check(c,full):
 c.event=3;c.variant=1;begin(c)
 c.mem[L['place']]=4;c.mem[L['loc']]=0;c.mem[L['remain']]=150
 if full:c.mem[L['wheels']]=3;c.mem[L['spares']]=7
 food=c.read16('food');wheels=c.read('wheels');spares=c.read('spares')
 c.press('1');assert c.read('sceneactive')
 t=text(c);assert t[9][5:36].strip()=='ABANDONED WAGON:',t
 assert t[10][5:36].strip()==('FOUND 20 LB FOOD.' if full else 'FOUND 1 WHEEL.'),t
 assert t[11][5:36].strip()=='PRESS SPACE TO CONTINUE.',t
 base=c.word(0x58)
 for row in (9,10,11):
  assert c.mem[base+row*40+3]==123 and c.mem[base+row*40+36]==123
  assert all(v in [0,14,26,*range(16,26),*range(33,59)] for v in c.mem[base+row*40+5:base+row*40+36])
 assert c.read16('food')==food-75+(20 if full else 0)
 assert c.read('wheels')==wheels+int(not full) and c.read('spares')==spares+int(not full)
 c.press(' ');assert not c.read('sceneactive')
 print(type(c).__name__, 'food' if full else 'wheel', 'message, glyphs, border, reward and dismissal OK',flush=True)
for factory in (VariantCPU,lambda:VariantCart(bank=0),lambda:VariantCart(bank=127)):
 for full in (False,True):check(factory(),full)
