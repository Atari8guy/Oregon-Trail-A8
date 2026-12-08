"""Location menu tests (mocked 6502 CPU/OS, no ANTIC simulation)."""
import sys
sys.argv.append('--intro-only')
from test import CPU,L
from cart_test import CartCPU
from panel_test import begin

def check(c):
 begin(c)
 for place in range(16):
  c.mem[L['place']]=place;c.mem[L['loc']]=1;c.pc=L['main'];c.run()
  rows=c.out.splitlines();assert 'THE OREGON TRAIL' in rows[0],rows
  assert [r.split(':')[0] for r in rows[4:8]]==['Weather','Health','Pace','Rations'],rows
  assert all(v&128 for v in c.mem[0xbc40+160:0xbc40+320])
  assert '7. Attempt to trade' in c.out
  store=c.mem[L['types']+place]==1
  assert ('9. Buy supplies' in c.out)==store
  c.press('7');assert 'TRADING WITH TRAVELLERS' in c.out
  c.press('3');assert '7. Attempt to trade' in c.out
  if store:
   c.press('9');assert c.read('mattvisual') and c.read('mattsummarymode')
   c.press('6y');assert '7. Attempt to trade' in c.out
 c.mem[L['place']]=3;c.mem[L['loc']]=0;c.pc=L['main'];c.run()
 assert '8. Hunt for food' in c.out and 'Q. Abandon journey' in c.out and '9. Buy supplies' not in c.out
 print(type(c).__name__, 'PASS: title, four status rows, inverse bits, trade at all 16 locations, store at eligible locations, trail menu')
for c in (CPU(),CartCPU(bank=0),CartCPU(bank=127)):check(c)
