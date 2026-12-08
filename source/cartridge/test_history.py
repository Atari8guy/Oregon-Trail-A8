from pathlib import Path
import sys,json
sys.argv.append('--intro-only')
exec(Path('cart_test.py').read_text().split('# CPU mock')[0])
P=Path('history_pages.bin').read_bytes(); count=int(Path('history_count.inc').read_text()); menu=count
starts=json.loads(Path('history_chapters.json').read_text())
class HistoryCPU(CartCPU):
 def rd(self,ad):
  # Model pending OS keyboard input independently of hardware fire.
  if ad==0x2fc and 0x9000<=self.pc<0x9200:
   # With no queued input, allow mock CIO to yield control as usual.
   return 0
  return super().rd(ad)
for bank in (0,127):
 c=HistoryCPU(bank=bank);c.run(); assert 'SELECT GAME MODE' in c.out
 c.press('3');addr=c.word(0x58)
 def verify(i):
  assert c.mem[addr:addr+768]==P[i*768:(i+1)*768],i
  assert c.read('introactive') and c.mem.bank is None and c.word(0x230)==0xa000
  assert c.mem[0x2f4]==0xe0
 verify(0);c.press(chr(126));verify(0)
 c.press(' ');verify(menu);c.press(chr(126));verify(0)
 c.press(' ');verify(menu);c.press('8');verify(menu)
 for j,i in enumerate(starts,1):
  c.press(str(j));verify(i);c.press(chr(126));verify(menu)
 c.press(' ');verify(1)
 for i in range(2,count):c.press(' ');verify(i)
 c.press(' ');verify(menu)
 # SELECT edge, including a held button and SELECT from the intro.
 for j,i in enumerate(starts,1):
  c.press(str(j));verify(i)
  c.mem[0xd01f]=5;c.press('x');verify(menu)
  c.press(str(j));verify(i) # held SELECT must not retrigger
  c.mem[0xd01f]=7;c.press('x');verify(i)
  c.mem[0xd01f]=5;c.press('x');verify(menu)
  c.mem[0xd01f]=7;c.press('x');verify(menu)
 c.press(chr(126));verify(0)
 c.mem[0xd01f]=5;c.press('x');verify(menu)
 c.mem[0xd01f]=7;c.press('x');verify(menu)
 # FIRE advances once until release. Resume at pending mock CIO call using
 # an ignored key; hardware polling then recognizes the new press.
 c.mem[0xd010]=0;c.press('x');verify(1)
 c.press('x');verify(1) # still held
 c.mem[0xd010]=1;c.press('x');verify(1)
 c.mem[0xd010]=0;c.press('x');verify(2)
 c.mem[0xd010]=1;c.press('x');verify(2)
 c.press(chr(126));verify(1);c.press(chr(126));verify(menu)
 c.press(chr(27));assert 'SELECT GAME MODE' in c.out
 c.press('3');verify(0);c.press(chr(27));assert 'SELECT GAME MODE' in c.out
 c.press('1');assert c.read('introactive');assert 'BANKER FROM BOSTON' in ''.join(chr((v&127)+32) for v in c.mem[addr:addr+800])
 assert not c.mem.romwrites
 print('PASS bank',bank,': introduction, all 7 chapter links, all article pages, SPACE, BACKSPACE, FIRE and SELECT edges, ESC, graphical return',flush=True)
