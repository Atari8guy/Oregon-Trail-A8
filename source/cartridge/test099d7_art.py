"""CPU regression for approved artwork and overlays in actual MaxFlash binaries."""
from pathlib import Path
import sys,struct
sys.argv.append('--intro-only')
exec(Path('test099c2a.py').read_text().split('for bank,mask in [(0,0x7ff)')[0])
from panel_test import text
# Check exact data against the standalone viewer's XEX segments.
x=Path('approved_art_viewer.xex').read_bytes();p=2;segs={}
while p<len(x):
 lo,hi=struct.unpack_from('<HH',x,p);p+=4;segs[lo]=x[p:p+hi-lo+1];p+=hi-lo+1
assert segs[0x3000]==b''.join(Path(n).read_bytes() for n in ['walla_art.bin','victory_art.bin','asset17.bin'])
assert segs[0x2900]==Path('walla_pmg.bin').read_bytes()+Path('victory_pmg.bin').read_bytes()+bytes(128)

def check(c,name):
 a=Path(name+'_art.bin').read_bytes();r=Path(name+'_pmg.bin').read_bytes()
 assert bytes(c.mem[0xa100:0xa180])==a[:128]
 assert bytes(c.mem[0x8000:0x8c80])==a[128:3328]
 assert bytes(c.mem[0x9000:0x9c80])==a[3328:]
 assert c.mem[0xd407]==0x18 and c.mem[0xd01d]==2 and c.mem[0x26f]==1 and c.mem[0x22f]==0x3a
 for j in range(4):
  x,col,size,y,n=r[j*32:j*32+5];ram=bytearray(256);ram[y:y+n]=r[j*32+5:j*32+5+n]
  assert bytes(c.mem[0x1c00+j*256:0x1d00+j*256])==ram
  assert c.mem[0xd000+j]==x and c.mem[0x2c0+j]==col and c.mem[0xd008+j]==size

def fresh(bank,mask):
 c=EventCart(bank);c.event=255;c.mem=FlashMemory(c.mem,bank,bytearray(ROM),mask=mask);begin(c);return c
for bank,mask in [(0,0x7ff),(127,0x7fff)]:
 c=fresh(bank,mask);put(c,'place',17);put(c,'loc',1);c.pc=L['landmark'];c.run();check(c,'walla');assert 'FORT WALLA WALLA' in '\n'.join(text(c))
 c.press(' ');assert not c.read('pmflags') and c.mem[0xd01d]==0 and c.mem[0x22f]==0x22
 c.pc=L['map'];c.run();assert c.read('landwhich')==17 and not c.read('pmflags') and c.mem[0xd01d]==0 and c.mem[0x8647]==255 and c.mem[0x866f]==255
 c.press(' ')
 put(c,'place',16);put(c,'loc',1);put(c,'month',10);put(c,'day',15);put(c,'alive',5);c.pc=L['main'];c.run();check(c,'victory');assert 'OCTOBER 15, 1848' in '\n'.join(text(c))
 c.press(' ');assert not c.read('pmflags') and c.mem[0xd01d]==0 and c.mem[0x22f]==0x22 and 'JOURNEY COMPLETE' in c.out
 c.press(' ');assert 'The Oregon Top Ten' in c.out
 print('PASS bank',bank,'exact approved viewer artwork, all PMG masks and registers, map, arrival date, overlay cleanup and scores',flush=True)
