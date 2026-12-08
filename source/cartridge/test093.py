"""v0.9.3 targeted CPU tests; hardware and OS are mocked."""
import sys,ast,re,zipfile
from pathlib import Path
sys.argv.append('--intro-only')
from diagonal_test import MiniCPU,L
from test import CPU
import build
from collections import deque

def setv(c,k,v):c.mem[L[k]]=v

def set16(c,k,v):c.mem[L[k]:L[k]+2]=v.to_bytes(2,'little')

def call(c,k,rolls=()):
 c.pc=L[k];c.sp=255;c.push(6);c.push(255)
 c.mem[0x700:0x705]=bytes([0xa2,0x60,0x4c,0x56,0xe4]);c.mem[0x3a2]=7
 old=c.rd;q=deque(rolls)
 c.rd=lambda ad:q.popleft() if ad==0xd20a and q else old(ad)
 c.run();c.rd=old;assert not q,(k,q)

def initial(c):
 for k,v in dict(place=1,loc=1,alive=5,oxen=6,clothes=5,wheels=2,axles=2,tongues=2,spares=6,pace=1,ration=3,month=4,day=1,riverplace=255).items():setv(c,k,v)
 for k,v in dict(food=1200,ammo=240,money=1200,days=0,miles=0).items():set16(c,k,v)
 c.mem[L['health']:L['health']+5]=bytes([100]*5)

for p,b in [(1,2),(2,1),(9,3),(12,4)]:
 c=CPU();initial(c);setv(c,'place',p);call(c,'riverconditions',[0]);assert c.read('depth')==b
 call(c,'riverconditions');assert c.read('depth')==b
 set16(c,'days',1);call(c,'riverconditions',[3]);assert c.read('depth')==b+3
 for d in [b,b+3]:
  setv(c,'depth',d)
  for r in range(16):
   call(c,'fordrisk',[r]);assert bool(c.c)==(r>=d*2)
   call(c,'floatrisk',[r]);assert bool(c.c)==(r>=((6 if d<3 else 2)+(2 if p==12 else 0)))
 print('PASS river',p,'persistent conditions and risk thresholds',flush=True)
for k in range(8):
 c=CPU();initial(c);call(c,'riverlosses',[63,1,0,k]+([63] if k==0 else []));assert c.read16('food')==1097 and c.read('oxen')==(4 if k==2 else 5)
 assert c.read('crossfoodlost')==103 and c.read('health')==70
 if k==0:assert c.read16('ammo')==157 and c.read('riveramount')==83
 if k==1:assert c.read('clothes')==4
 if 3<=k<=5:assert c.read(['wheels','axles','tongues'][k-3])==1 and c.read('spares')==5
 print('PASS loss category',k,flush=True)
c=CPU();initial(c);set16(c,'food',5);set16(c,'ammo',2);setv(c,'oxen',0);call(c,'riverlosses',[63,1,0,0,63]);assert c.read16('food')==0 and c.read16('ammo')==0 and c.read('crossfoodlost')==5 and c.read('riveramount')==2
c=CPU();initial(c);c.mem[L['health']]=20;call(c,'riverlosses',[0,0,0]);assert c.read('alive')==4 and c.read('riverextra')==6 and c.read('riverdead')==0
print('PASS clamped inventories and named fatality',flush=True)
# End-to-end fork via actual cartridge bank switching.
for bank in (0,127):
 c=MiniCPU(bank=bank);c.keyboard=None;c.stick=15;c.run();assert 'SELECT GAME MODE' in c.out
 assert c.mem[0x1800:L['extraend']]==build.extra
 c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
 setv(c,'place',7);setv(c,'loc',1);set16(c,'miles',932);c.pc=L['main'];c.run();c.press('1');assert 'SOUTH PASS' in c.out
 c.press('3');assert c.read('place')==7 and c.read16('miles')==932
 old=c.rd
 def stable(ad):
  if ad==0xd20a and c.word(0x100+((c.sp+1)&255))==L['randomevent']+2:return 15
  return old(ad)
 c.rd=stable;c.press('1');c.press('1' if bank==0 else '2');
 # Waiting at the arrival prompt, press n. The fork must select the correct landmark.
 c.press('n');assert c.read('place')==(9 if bank==0 else 8),(c.read('place'),c.read('remain'),c.out)
 assert c.read16('miles')==(1032 if bank==0 else 989) and c.read('routejump')==0 and c.read('loc')==1
 assert c.mem.bank is None and not c.mem.romwrites
 print('PASS cartridge fork',bank,c.read('place'),c.read16('miles'),flush=True)

# Ferry regression: the old disk CPU fixture cannot load cartridge-only title sectors.
# Run its existing checks using the real banked cartridge fixture instead.
exec(Path('restoration0818_test.py').read_text().split('for delay in range(1,7):ferry(CPU(),delay)')[0])
for delay in range(1,7):ferry(CartCPU(bank=0 if delay%2 else 127),delay)
