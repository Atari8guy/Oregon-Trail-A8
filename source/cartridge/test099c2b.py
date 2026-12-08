"""CPU regression for hunting yield, encounter pacing, river RNG, and final summary.
Real ROM bytes; OS/POKEY/ANTIC and flash electrically mocked.
"""
from pathlib import Path
import sys
sys.argv.append('--intro-only')
# Reuse previous harness without running historical assertions.
exec(Path('test099c2a.py').read_text().split('for bank,mask in [(0,0x7ff)')[0])
from collections import Counter
from panel_test import text

def put16(c,k,v):c.mem[L[k]:L[k]+2]=v.to_bytes(2,'little')
def huntmodule(c):
 # Load from the actual three ROM sector ranges, not a generated standalone file.
 c.mem[0x8000:0x8c80]=b''.join(ROM[8192+(s-1)*128:8192+(s-1+n)*128] for s,n in [(278,11),(1030,11),(197,3)])
 assert bytes(c.mem[0x8000:0x8c80])==Path('hunt.bin').read_bytes()

for bank,mask in [(0,0x7ff),(127,0x7fff)]:
 c=boot(bytearray(ROM),bank,mask);huntmodule(c)
 # Check actual configured initial encounter delays by executing initialization.
 # Also reproduce the former 225-update pacing simulation using the new delays.
 counts=Counter();total=0
 for seed in range(20):
  c.random.seed(seed);c.mem[H['hax']:H['hax']+3]=b'\xff'*3;c.mem[H['hspawn']:H['hspawn']+3]=bytes([18,90,162]);c.mem[H['hdead']]=0
  for i in range(225):
   prev=bytes(c.mem[H['hax']:H['hax']+3]);c.mem[H['hphase']]=i&255;call(c,H['hanimals'])
   for j in range(3):
    if prev[j]==255 and c.mem[H['hax']+j]!=255:
     total+=1;counts[c.mem[H['hweights']+j]]+=1
 assert 60<=total<=80,(total,counts)
 print('PASS bank',bank,'hunt pacing:',total,'sightings / 20 hunts',dict(counts),flush=True)
 # Isolate actual arithmetic and exhaustively check capacities near wagon limit.
 c.mem[H['hfoodok']]=0x60
 for initial in [0,500,1800,1900,1950,1970,1999,2000,2050]:
  for meat in [0,1,20,30,60,100,200,400]:
   put16(c,'food',initial);c.mem[H['hmeat']:H['hmeat']+2]=meat.to_bytes(2,'little');call(c,H['hfinish'])
   expected=min(100,meat,max(0,2000-initial));assert c.read16('food')==initial+expected and c.mem[H['hcarrylb']]==expected,(initial,meat,expected,c.read16('food'),c.mem[H['hcarrylb']])
 print('PASS bank',bank,'72 capacity cases incl 1970 + 100/200 = 2000, award 30',flush=True)
 # Full actual hunting module, real result screen and return to trail; inject a known kill yield
 # at the finish entry rather than assume a successful joystick shot under the mocked CPU.
 c=EventCart(bank);c.event=15;begin(c);put(c,'place',4);put(c,'loc',0);put(c,'remain',100);put16(c,'food',1970);put16(c,'ammo',100);put(c,'alive',5);put(c,'ration',3)
 c.pc=L['hunt'];c.run();assert 'Press SPACE to hunt.' in c.out
 injected=[]
 def trace():
  if c.pc==H['hfinish'] and not injected:
   c.mem[H['hmeat']:H['hmeat']+2]=(200).to_bytes(2,'little');injected.append(True)
 c.trace=trace;c.press(' ');assert injected
 assert c.read16('food')==2000 and c.mem[H['hcarrylb']]==30,(c.read16('food'),c.mem[H['hcarrylb']])
 # Hunting result uses hidden text buffer, now visible via display-list LMS.
 page=c.mem[0xa005]*256
 result='\n'.join(''.join(chr((v&127)+32) for v in c.mem[page+r*40:page+(r+1)*40]) for r in range(20,24))
 assert 'FOOD ADDED TO WAGON: 30 LB' in result,result
 c.press(' ');assert c.read16('food')==1985,c.read16('food')
 print('PASS bank',bank,'full hunt result shows 30 lb; 15 lb normal daily ration after return',flush=True)
 # POKEY raw hardware read is modeled; each new day samples and reopening is stable.
 c=boot(bytearray(ROM),bank,mask);orig=c.rd
 for river in (1,2,9,12):
  put(c,'place',river);put(c,'riverplace',255);put(c,'rainpack',0);counts=Counter();reads=[]
  for d in range(64):
   put16(c,'days',d);raw=(d*37)&255
   def mock(a):
    if a==0xd20a:reads.append(raw);return raw
    return orig(a)
   c.rd=mock;call(c,'riverconditions');v=c.read('depth');base={1:1,2:1,9:20,12:6}[river];assert v==base+(raw&3);counts[v]+=1
   call(c,'riverconditions');assert c.read('depth')==v
  assert len(reads)==64 and len(counts)==4 and set(counts.values())=={16},(counts,len(reads))
  put(c,'rainpack',6);put16(c,'days',64);raw=0;call(c,'riverconditions');assert c.read('depth')==base+3
  print('PASS bank',bank,'river',river,'depth distribution',dict(counts),'same-day cached; rainfall +3',flush=True)
 # Arrival picture, then summary including date; DMA must remain zero during all summary text
 # and all flash commands until the final prompt is drawn.
 c=EventCart(bank);c.event=15;begin(c);put(c,'place',16);put(c,'loc',1);put(c,'alive',5);put(c,'month',10);put(c,'day',15);put16(c,'trailyear',1849)
 c.pc=L['main'];c.run();assert 'OCTOBER 15, 1849' in text(c)[1],text(c)[:5]
 observed=[]
 def transitiontrace():
  if c.pc in (L['endsummary'],L['enddetailsimpl'],L['hsinsert'],L['hspersist'],L['summaryshow']):
   observed.append((c.pc,c.mem[0x22f],c.mem[0xd400]));assert c.mem[0x22f]==0 and c.mem[0xd400]==0,observed
 c.trace=transitiontrace;c.press(' ');assert 'JOURNEY COMPLETE' in c.out and 'Arrived: OCTOBER 15, 1849' in c.out,c.out
 assert c.mem[0x22f]==0x22 and c.mem.bank is None and len(observed)>=3,observed
 print('PASS bank',bank,'arrival date and summary DMA/flash transition',observed,flush=True)
