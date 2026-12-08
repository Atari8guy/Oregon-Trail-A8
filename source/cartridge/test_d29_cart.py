from pathlib import Path
import sys,struct,numpy as np
sys.argv.append('--intro-only')
from test_flash0985 import boot as flashboot,qualify,ROM,FlashMemory,BASE,END
from panel_test import begin
from diagonal_test import MiniCPU,L
H={k:int(v[1:],16) for k,v in (l.split(' = ') for l in Path('hunt_symbols.txt').read_text().splitlines())}
class Stop(Exception):pass
def until(c,addr):
 def trace():
  if c.pc==addr:raise Stop()
 c.trace=trace
 try:c.run(3000000)
 except Stop:pass
 else:raise AssertionError(('not reached',hex(addr),hex(c.pc)))
 finally:del c.trace
def call(c,name):
 c.push(0x1f);c.push(0xfe);c.pc=H[name];until(c,0x1fff)
def setv(c,k,v):c.mem[H[k]]=v
def get(c,k):return c.mem[H[k]]
def glyph(c,code):
 if code==0:return np.zeros((8,4),np.uint8)
 return np.array([[(b>>(6-2*j))&3 for j in range(4)] for b in c.mem[0x9000+(code&127)*8:0x9000+(code&127)*8+8]],np.uint8)
def pose(c,code,odd,place):
 i=code-192;codes=list(c.mem[H['hspritemap']+i*4:H['hspritemap']+i*4+16]);
 if odd:codes[12:]=c.mem[L['huntgaitmount' if place==8 else 'huntgaitplains']+i:L['huntgaitmount' if place==8 else 'huntgaitplains']+i+4]
 return np.vstack([np.hstack([glyph(c,x) for x in codes[j:j+4]]) for j in range(0,16,4)])
def shot(c,x,y,dx,dy):
 for k,v in [('hbx',x),('hby',y),('hbdx',dx&255),('hbdy',dy&255),('hbullet',1),('hdead',0),('hmeat',0)]:setv(c,k,v)
 c.mem[H['hmeat']+1]=0;call(c,'hbulletstep');return get(c,'hbullet'),c.word(H['hmeat'])
font=Path('region_fonts.bin').read_bytes(); overlay=Path('hunt.bin').read_bytes()
def enter(c,place):
 c.mem[L['place']]=place;c.mem[L['loc']]=0;c.mem[L['ammo']:L['ammo']+2]=b'\x64\x00';c.mem[0xd014]=14;c.mem[0xd010]=1;c.stick=15
 c.pc=L['hunt'];c.keys.append(32);until(c,H['hstart']);assert bytes(c.mem[0x8000:0x8000+len(overlay)])==overlay
 f=font[1024 if place>=6 else 0:2048 if place>=6 else 1024];assert c.mem[0x9000:0x9400]==f
 until(c,H['hloop']);assert c.mem.bank is None and not c.sio_reads
 assert c.mem[0x2f4]==0x90 and c.word(0x200)==H['hhuddli'];assert c.mem[0xd40e]==0xc0
 assert c.mem[0x9000:0x93f0]==f[:1008]
 return c
def fresh(bank,mask):
 c=MiniCPU(bank=bank);c.keyboard=None;c.stick=15;c.mem=FlashMemory(c.mem,bank,bytearray(ROM),mask=mask);begin(c);return c
def boot(place):return enter(fresh(0,0x7ff),place)
if __name__=='__main__':
 for bank,mask in [(0,0x7ff),(127,0x7fff)]:
  c=fresh(bank,mask)
  for place in (4,8,4,8):
   enter(c,place)
   # Exhaustive controlled spawn rolls, including slot 1 (no test-only forced encounter).
   # Override rng's result through the hardware RNG stream, preserving rest of CPU code.
   class Fixed:
    def __init__(self,v):self.v=v
    def randrange(self,*a):return self.v
   saved=c.random
   for roll in range(8):
    c.random=Fixed(roll);c.x=1;setv(c,'hbigseen',0);call(c,'hspawnanimal');assert c.mem[H['hweights']+1]==(20 if roll<5 else 60 if roll<7 else 200),(roll,c.mem[H['hweights']+1])
   c.random=saved
   # Validate walking and pixel collision at runtime in a cleared field.
   c.mem[0x9400:0x9800]=bytes(1024);c.mem[H['hax']:H['hax']+3]=bytes([255]*3);setv(c,'hbullet',0)
   for direction in (5,6,7,9,10,11,13,14):
    code=c.mem[H['hdirart']+direction];base=pose(c,code,False,place);setv(c,'hdircode',direction);setv(c,'hpx',18);setv(c,'hpy',10)
    def render(page,walking,phase):
     setv(c,'hpage',page);setv(c,'hwalking',walking);setv(c,'hwalkphase',phase);call(c,'hrender');a=page*256+10*40+18;codes=[c.mem[a+y*40+x] for y in range(4) for x in range(4)];return np.vstack([np.hstack([glyph(c,x) for x in codes[i:i+4]]) for i in range(0,16,4)])
    assert np.array_equal(render(0x98,0,0),base)
    a=render(0x98,1,0);b=render(0x9c,1,9);assert not np.array_equal(a,b) and np.array_equal(a[:24],base[:24]) and np.array_equal(b[:24],base[:24])
   # Confirm exact food capacity and day accounting (one hunt costs one day).
   c.mem[L['food']:L['food']+2]=(1970).to_bytes(2,'little');c.mem[H['hmeat']:H['hmeat']+2]=(200).to_bytes(2,'little');days=c.read16('days');c.pc=H['hfinish'];c.keys.append(32);until(c,L['stoppedday']);assert c.read16('food')==2000;assert c.mem[0x22f]==0x22 and c.mem[0x2f4]==0x80
   until(c,L['main']);assert c.read16('days')==days+1 and c.mem.bank is None
   print('PASS bank',bank,'region',place,'real ROM loads, normal spawn rolls, 8 directions, carry limit, one-day return',flush=True)
  rom=bytearray(ROM);c=flashboot(rom,bank,mask);qualify(c,'HUNTTEST',6000);assert rom[BASE:END]!=ROM[BASE:END];assert b'HUNTTEST' in rom[BASE:END];freshboot=flashboot(rom,bank,mask);assert b'HUNTTEST' in bytes(freshboot.mem[L['hsnames']:L['hsnames']+90]);print('PASS flash score save and cold reload',bank,flush=True)
