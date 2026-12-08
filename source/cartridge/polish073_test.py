"""Test footer layout and box borders on the actual assembled program (mock OS/CPU)."""
import sys
sys.argv.append('--intro-only')
from test import CPU,L
from panel_test import begin,text
from pathlib import Path
from milestone072_test import VariantCPU
from misfortune_test import EventCPU
from cart_test import CartCPU

def centered(row):
 t=row.strip(); assert t and row.index(t)==(40-len(t))//2,repr(row)

def string(c,p):
 return bytes(c.mem[p:c.mem.index(0,p)]).decode().upper()

def screens(c,places):
 begin(c)
 for i in places:
  c.mem[L['place']]=i;c.mem[L['loc']]=1;c.pc=L['landmark'];c.run()
  t=text(c); assert c.read('sceneactive') and c.read('landwhich')==i
  desc=string(c,c.mem[L['desclo']+i]+256*c.mem[L['deschi']+i]); assert ' '.join(x.strip() for x in t[2:4]).strip()==' '.join(desc.split()),t[:5]
  assert t[4].strip()=='PRESS SPACE BAR TO CONTINUE'; assert t[0].strip()==string(c,c.mem[L['placelo']+i]+256*c.mem[L['placehi']+i]);
  for row in t[:5]:
   if row.strip(): centered(row)
  raw=Path(f'asset{i}.bin').read_bytes();assert c.mem[0x8000:0x8c80]+c.mem[0x9000:0x9c80]==raw[128:]
  c.press(' ');assert not c.read('sceneactive') and ('What is your choice?' in c.out or i==16),(i,c.out)
  c.pc=L['map'];c.run();t=text(c);assert t[1].strip().startswith('LAST STOP: ')
  for row in t[:3]:centered(row)
  c.press(' ');assert not c.read('sceneactive')
 print('Landmark description, one acknowledgment, intact artwork, centered footer and map:',places,flush=True)

def borders(c,event,variant=None):
 c.event=event
 if variant is not None:c.variant=variant
 begin(c);c.mem[L['place']]=4;c.mem[L['loc']]=0;c.mem[L['remain']]=150
 c.press('1');t=text(c);base=c.word(0x58)
 for y in (9,10,11):assert c.mem[base+y*40+3]==123 and c.mem[base+y*40+36]==123,(y,t[y])
 assert 'PRESS SPACE TO CONTINUE' in '\n'.join(t)
 if event==5 and variant is None:assert 'AN OX WAS INJURED.' in t[9] and 'LOST ONE DAY.' in t[10]
 c.press(' ');assert not c.read('sceneactive')
 print('Event borders intact:',event,variant,flush=True)
if __name__=='__main__':
 if '--cart' in sys.argv:
  for bank in (0,127): screens(CartCPU(bank=bank),[4,6])
 else:
  screens(CPU(),list(range(17)))
  borders(EventCPU(),5)
  for ev,var in [(0,5),(2,1),(3,1),(4,1),(5,1)]:borders(VariantCPU(),ev,var)
