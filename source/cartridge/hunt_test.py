"""Headless tests of loaded 6502 hunting overlay; no ANTIC/video simulation."""
import sys
sys.argv.append('--intro-only')
from test import CPU,L,DISK
import test
test.D.update({0x31:('AND','indy'),0x5d:('EOR','absx'),0xd1:('CMP','indy')})
from panel_test import begin
from pathlib import Path
import build
H={k:int(v[1:],16) for k,v in (l.split(' = ') for l in Path('hunt_symbols.txt').read_text().splitlines())}
class HuntMixin:
 def rd(self,ad):
  # A separately advancing VBI clock, only during the hunting overlay.
  # The core harness otherwise uses a deliberately fast clock for travel/UI.
  if ad==0x14 and H['hstart']<=self.pc<H['hfontcommon']:
   if not hasattr(self,'hunt_clock_origin'):self.hunt_clock_origin=self.count
   t=(self.count-self.hunt_clock_origin)//1000
   if H['hloop']<=self.pc<H['hclockwait']:self.last_hunt_tick=t
   return (t+247)&255
  # Drive joystick at the beginning of each update, when CH is polled.
  if ad==0x2fc and self.pc==H['hloop']+0: pass
  if ad==0x2fc and H['hloop']<=self.pc<H['hnotspace']:
   phase=self.mem[H['hphase']]
   # choose a controlled hit: position hunter below the bison, aim up, then release.
   if self.script in ('hit','deer') and phase==0:
    slot=2 if self.script=='hit' else 0
    self.mem[H['hpx']]=18;self.mem[H['hpy']]=10;self.mem[H['hax']+slot]=18;self.mem[H['hspawn']+slot]=0;self.mem[H['hadir']+slot]=1
    self.mem[0x278]=14;self.mem[0xd010]=0
   elif self.script=='miss' and phase==0:
    self.mem[0x278]=7;self.mem[0xd010]=0
   elif self.script=='move' and phase<3:
    self.mem[0x278]=14;self.mem[0xd010]=1
   else:
    self.mem[0x278]=15;self.mem[0xd010]=1
   if self.script!='timeout' and phase>=12:return 28
  return super().rd(ad)
class HuntCPU(HuntMixin,CPU):pass

def run_hunt(c,script,pal=True):
 c.script=script;begin(c);c.mem[L['loc']]=0;c.mem[0x278]=15;c.mem[0xd014]=0 if pal else 0x0e
 before=c.read16('food');ammo=c.read16('ammo');days=c.read16('days');c.press('8');assert 'HUNTING ON THE TRAIL' in c.out,c.out
 c.press(' ');assert c.read('sceneactive')==1, (c.out,c.pc)
 assert c.mem[0x2f4]==0x90 and c.word(0x230)==0xa000 and c.mem[0x2c8]==0
 base=c.word(0xa004);hud=c.word(0xa01a);assert base in (0x9800,0x9c00) and hud==base+800,(hex(base),hex(hud))
 txt='\n'.join(''.join(chr((v&127)+32) for v in c.mem[hud+i*40:hud+(i+1)*40]) for i in range(4));print(script,txt,flush=True)
 reward={'hit':100,'deer':60}.get(script,0)
 assert 'HUNT OVER.' in txt and f'FOOD ADDED TO WAGON: {reward} LB' in txt,txt
 assert ('YOU CAN ONLY CARRY 100 LB' in txt)==(script=='hit'),txt
 assert c.mem[H['hcarrylb']]==reward,(script,c.mem[H['hcarrylb']],txt)
 assert c.read16('food')==before+reward and c.read16('ammo')==ammo-int(script in ('hit','deer','miss'))
 if script=='move':assert c.mem[H['hpy']]==9
 if script=='timeout':
  hz=50 if pal else 60
  assert c.mem[H['htime']]==0 and c.mem[H['hhz']]==hz
  assert c.mem[H['hsecclock']]==(247+30*hz)&255
  assert 30*hz<=c.last_hunt_tick<=30*hz+25,(c.last_hunt_tick,hz)
  print(f'PASS: {hz} Hz nominal 30-second deadline, observed clock tick {c.last_hunt_tick}')
 c.press(' ');assert c.read16('days')==days+1 and c.read16('food')==before+reward-15
 assert c.read('sceneactive')==0 and c.mem[0x2f4]==0x80 and c.mem[0x22f]==0x22 and c.mem[0xd201]==0
 assert 'returned from hunting' in c.out,c.out
 # Map after hunting proves overlay and font workspace can be reused.
 c.press('3');assert c.read('sceneactive') and c.read('landwhich')==17;c.press(' ');assert not c.read('sceneactive')
 print('PASS:',script,flush=True)
if __name__=='__main__':
 if '--cart' in sys.argv:
  from cart_test import CartCPU
  class HuntCart(HuntMixin,CartCPU):pass
  for bank in (0,127):run_hunt(HuntCart(bank=bank),'hit')
 else:
  for script in ('hit','deer','miss','move','timeout'):run_hunt(HuntCPU(),script)
  run_hunt(HuntCPU(),'timeout',pal=False)
  c=HuntCPU();c.script='miss';begin(c);c.mem[L['loc']]=0;c.mem[L['ammo']:L['ammo']+2]=b'\0\0';c.press('8');assert 'need ammunition' in c.out
  c.mem[L['ammo']]=1;c.fail_sector=278;c.press('8 ');assert 'could not load' in c.out and c.mem[0x2f4]==0x80 and c.mem[0x22f]==0x22
  print('PASS: no ammo and disk error recovery')
