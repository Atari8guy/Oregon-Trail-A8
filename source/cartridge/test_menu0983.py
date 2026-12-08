"""Check occupation menu text order and high-score key on both ROM banks."""
import sys
sys.argv.append('--intro-only')
from pathlib import Path
exec(Path("cart_test.py").read_text().split("# CPU mock")[0])
from pathlib import Path
for bank in (0,127):
 c=CartCPU(bank=bank);c.run();c.press('1')
 addr=c.word(0x58)
 def rows():
  return [''.join(chr((v&127)+32) for v in c.mem[addr+i*40:addr+(i+1)*40]).strip() for i in range(17)]
 r=rows();i=r.index('5. SELECT GAME MODE');assert r[i:i+4]==['5. SELECT GAME MODE','H. HIGH SCORES','','WHAT IS YOUR CHOICE?'],r
 assert sum('HIGH SCORES' in x for x in r)==1
 c.press('H');assert 'HIGH SCORES' in c.out and 'B FORD' in c.out
 c.press(' ');assert rows()==r
 c.press('h');assert 'HIGH SCORES' in c.out
 c.press(' ');c.press('5');assert 'SELECT GAME MODE' in c.out
 assert not c.mem.romwrites
 print('PASS bank',bank,'menu rows, uppercase/lowercase H, return, mode menu',flush=True)
