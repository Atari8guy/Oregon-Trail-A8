"""CPU tests for title bitmap, display list, and opening navigation."""
import sys
sys.argv.append('--intro-only')
from pathlib import Path
from test import CPU,L
from intro_test import IntroCPU,text
from cart_test import CartCPU
import build
bitmap=Path('title_bitmap.bin').read_bytes()
def logo(c,offset):
 assert c.read('introactive') and c.read('sceneactive')
 assert bytes(c.mem[0x9000:0x93c0])==bitmap
 dl=bytearray(build.data[L['logodl']-build.origin:L['logodlend']-build.origin]); t=L['logotext']-L['logodl'];addr=c.word(0x58)+offset;dl[t+1:t+3]=addr.to_bytes(2,'little')
 assert bytes(c.mem[0xa000:0xa000+len(dl)])==dl
 assert dl[:4]==bytes([0x70,0x4f,0,0x90]) and dl[4:27]==bytes([15]*23)
 assert dl[27:37]==bytes([0x4e,0,0x99]+[14]*7)
 assert dl[t+3:t+20]==bytes([2]*17)
 assert c.word(0x230)==0xa000 and c.mem[0x2c4]==0x9a and c.mem[0x2c5]==14 and c.mem[0x2c6]==0
 assert c.mem[0x9900:0x9a40]==build.data[L['introborder']-build.origin:L['introborder']-build.origin+320]
for c in (IntroCPU(),CartCPU(bank=0),CartCPU(bank=127)):
 c.run();logo(c,80);assert 'SELECT GAME MODE' in c.out
 c.press('1');logo(c,0);assert 'BANKER FROM BOSTON' in text(c)
 c.press('4');assert 'SCORE MULTIPLIER' in text(c);assert c.mem[0xa002]==0x4e
 c.press(' ');logo(c,0)
 c.press('5');logo(c,80)
 c.press('2');assert not c.read('introactive') and 'future release' in c.out
 c.press(' ');logo(c,80)
 c.press('1');logo(c,0);c.press('1');assert c.read('introkind')==1 and 'NAME YOUR PARTY' in text(c)
 assert c.mem[0x9000:0x9900]==Path('party_art.bin').read_bytes()
 c.press('\x1b'*5);assert 'ASK FOR ADVICE' in text(c) and c.mem[0xa002]==0x4e
 print(type(c).__name__,'PASS logo pixels, both menus, help, mode return, party and departure',flush=True)
c=IntroCPU();c.fail_sector=968;c.run();assert c.read('introactive') and c.mem[0xa002]==0x4e;c.press('1');assert 'BANKER FROM BOSTON' in text(c);print('PASS title read-error fallback')
