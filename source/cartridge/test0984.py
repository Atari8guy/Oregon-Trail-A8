"""Actual MaxFlash ROM CPU regression: travel events, flag masks, hunt cancel, victory art."""
from pathlib import Path
import sys
sys.argv.append('--intro-only')
exec(Path('cart_test.py').read_text().split('# CPU mock')[0])
from panel_test import begin,text
from misfortune_test import EventMixin
from test_flash0985 import FlashMemory
class EventCart(EventMixin,CartCPU):
 def __init__(self,bank):
  super().__init__(bank=bank);self.mem=FlashMemory(self.mem,bank,bytearray(ROM))

def setv(c,k,v): c.mem[L[k]]=v
def set16(c,k,v): c.mem[L[k]:L[k]+2]=v.to_bytes(2,'little')
def rows(c): return text(c)
def call(c,k):
 c.pc=L[k]; c.sp=255; c.push(6);c.push(0xff)
 c.mem[0x700:0x705]=bytes([0xa2,0x60,0x4c,0x56,0xe4]);c.mem[0x3a2]=7
 c.run()
for bank in (0,127):
 c=EventCart(bank=bank);c.event=3;begin(c)
 setv(c,'place',2);setv(c,'loc',0);setv(c,'remain',75)
 call(c,'sceneinit');call(c,'classictravelview')
 assert c.read('scflagactive')==1 and c.mem[0x22f]==0x3a and c.mem[0xd407]==0x18, (c.read('scflagactive'),c.mem[0x22f])
 assert c.mem[0xd000]==c.mem[0xd001]==c.mem[0xd002]==c.read('scflagx')!=0
 assert c.mem[0x1c42:0x1c49]==bytes([0x1c,0,0x1c,0,0xfc,0,0xfc])
 assert c.mem[0x1d42:0x1d49]==bytes([0,0x1c,0,0x1c,0,0xfc,0])
 assert c.mem[0x1e42:0x1e46]==bytes([0xe0]*4)
 assert c.mem[0x2c0:0x2c3]==bytes([0x44,0x0e,0x94])
 assert c.mem[0x86d0+(107-90)*8]==255 # brown wall color index 3
 assert c.mem[0x2c6]==0x26
 assert 'PRESS SPACE BAR TO CONTINUE' in rows(c)[23]
 # ANTIC blank instructions 00,00,50 = 8 blank scanlines; flag starts at row 6 + 2.
 assert 8+sum(((v>>4)&7)+1 for v in c.mem[0x8800:0x8803])+6*8+2==66
 assert c.mem[0x881c]==2 and c.mem[0x881d:0x8820]==bytes([65,0,136])
 call(c,'sceneexit');assert c.mem[0x22f]==0x22 and c.mem[0xd01d]==0 and not c.read('scflagactive')
 # Set up a forced theft on a longer trail leg. Space advances one day and
 # an injected regular pause opens the menu only after that advance.
 c=EventCart(bank=bank);c.event=3;begin(c);setv(c,'place',4);setv(c,'loc',0);setv(c,'remain',150)
 c.press('1');r=rows(c)
 assert 'A THIEF STOLE SOME FOOD' in '\n'.join(r)
 assert 'PRESS RETURN TO SIZE UP THE SITUATION' in r[15] and 'PRESS SPACE BAR TO CONTINUE' in r[23],r
 assert c.mem[0x8814]==2 and c.read('sceneactive') and c.read('eventflag')==1
 miles=c.read16('miles');days=c.read16('days');food=c.read16('food')
 c.press('x');assert c.read16('days')==days
 c.pause_at=miles+1;c.press(' ')
 assert c.read16('days')==days+1 and c.read16('miles')>miles and c.read16('food')<food
 assert not c.read('sceneactive') and c.read('eventflag')==0
 # Return stops immediately without moving another day.
 c=EventCart(bank=bank);c.event=3;begin(c);setv(c,'place',4);setv(c,'loc',0);setv(c,'remain',150)
 c.press('1');days=c.read16('days');miles=c.read16('miles');c.press('\r')
 assert c.read16('days')==days and c.read16('miles')==miles and not c.read('sceneactive') and 'What is your choice?' in c.out
 # Hunting intro, Return cancel and no load/food/turn effects.
 days=c.read16('days');ammo=c.read16('ammo');c.pc=L['hunt'];c.run()
 assert 'Press SPACE to hunt.' in c.out and 'Press RETURN to go back.' in c.out
 c.press('x');assert 'Press RETURN to go back.' in c.out
 c.press('\r');assert c.read16('days')==days and c.read16('ammo')==ammo and 'What is your choice?' in c.out
 # Direct successful arrival -> new asset and real calendar date -> score.
 setv(c,'place',16);setv(c,'loc',1);setv(c,'month',8);setv(c,'day',27);setv(c,'alive',5)
 c.pc=L['main'];c.run();asset=Path('victory_art.bin').read_bytes()
 assert c.read('landismap')==3 and c.read('landwhich')==19 and c.read('sceneactive')
 assert c.mem[0xa100:0xa180]==asset[:128] and c.mem[0x8000:0x8c80]==asset[128:3328] and c.mem[0x9000:0x9c80]==asset[3328:]
 r=rows(c);assert 'THE WILLAMETTE VALLEY, OREGON' in r[0] and 'AUGUST 27, 1848' in r[1] and 'PRESS SPACE BAR TO CONTINUE' in r[4],r[:5]
 assert all(v&128 for v in c.mem[c.word(0x58):c.word(0x58)+80])
 c.press('\r');assert c.read('sceneactive') and c.read('landwhich')==19
 c.press(' ');assert not c.read('sceneactive') and 'JOURNEY COMPLETE' in c.out and c.mem[0x22f]==0x22
 c.press(' ');assert 'HIGH SCORES' in c.out
 assert c.mem.bank is None and not c.mem.romwrites
 print('PASS bank',bank,'brown building, PMG flag, cleanup, independent SPACE/RETURN event paths, hunt cancellation, exact victory asset/date, score screen',flush=True)

# Direct final-mile overland approach must not stop for a redundant landmark prompt.
for bank in (0,127):
 c=EventCart(bank=bank);c.event=15;begin(c)
 setv(c,'place',15);setv(c,'loc',0);setv(c,'remain',1);c.pc=L['travelstart'];c.run()
 assert c.read('place')==16 and c.read('landwhich')==19 and c.read('landismap')==3
 c.press(' ');assert 'JOURNEY COMPLETE' in c.out
 print('PASS bank',bank,'final overland mile to victory screen and summary',flush=True)
