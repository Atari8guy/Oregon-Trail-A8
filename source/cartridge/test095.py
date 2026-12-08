"""CPU-level tests for v0.9.5. ANTIC, OS and sound are mocked."""
import sys
sys.argv.append('--intro-only')
from diagonal_test import MiniCPU,L
from pathlib import Path
import build

def setv(c,k,v):c.mem[L[k]]=v
def set16(c,k,v):c.mem[L[k]:L[k]+2]=v.to_bytes(2,'little')
def call(c,k):
 c.pc=L[k];c.sp=255;c.push(6);c.push(255)
 c.mem[0x700:0x705]=bytes([0xa2,0x60,0x4c,0x56,0xe4]);c.mem[0x3a2]=7
 c.run()
def names(c):return [bytes(c.mem[L['hsnames']+i*9:L['hsnames']+(i+1)*9]).split(b'\0')[0].decode() for i in range(3)]
def scores(c):return [c.mem[L['hslo']+i]+256*c.mem[L['hshi']+i] for i in range(3)]
for bank in (0,127):
 c=MiniCPU(bank=bank);c.keyboard=None;c.stick=15;c.run();assert 'SELECT GAME MODE' in c.out
 c.press('1');c.press('h');assert 'HIGH SCORES' in c.out and 'B FORD' in c.out and 'E KIM' in c.out and 'H JORDAN' in c.out,c.out
 c.press(' ')
 # Insert qualifying results through real cartridge overlay loader.
 for name,points in [('ALICE',1200),('BOB',900),('CAROL',1500),('DAVE',1000),('ED',800)]:
  c.mem[L['name0']:L['name0']+9]=name.encode().ljust(9,b'\0')
  setv(c,'place',16);setv(c,'alive',3);setv(c,'month',8);setv(c,'profession',2);set16(c,'score',points)
  call(c,'enddetails')
 assert names(c)==['CAROL','ALICE','DAVE'] and scores(c)==[1500,1200,1000],(names(c),scores(c))
 # Render newly engraved names only inside the target artwork rectangle.
 setv(c,'place',6);setv(c,'loc',1);setv(c,'edition',0);c.pc=L['landmark'];c.run()
 asset=Path('asset6.bin').read_bytes();base=asset[3328:];actual=bytes(c.mem[0x9000:0x9c80]);diff=[i for i,(a,b) in enumerate(zip(actual,base)) if a!=b]
 assert diff and all(36<=i//40<=52 and 28<=i%40<=36 for i in diff),diff[:20]
 c.press(' ')
 # Starvation causes a queued death; notification shown before game-over or travel.
 setv(c,'place',5);setv(c,'loc',0);setv(c,'remain',30);setv(c,'alive',1);setv(c,'month',8);setv(c,'day',1);setv(c,'pace',1);setv(c,'ration',3);set16(c,'food',0)
 c.mem[L['health']:L['health']+5]=bytes([1,0,0,0,0]);call(c,'daily')
 assert c.read('alive')==0 and c.read('deathpending')==1
 c.pc=L['main'];c.run();assert c.read('sceneactive')==1 and c.read('deathpending')==1
 c.press(' ');assert c.read('introactive')==1 and c.read('introkind')==3
 # native bitmap tombstone asset differs only in name strip
 tomb=Path('tomb_art.bin').read_bytes();actual=bytes(c.mem[0x9000:0x9000+2240]);diff=[i for i,(a,b) in enumerate(zip(actual,tomb)) if a!=b]
 assert diff and all(25<=i//40<=29 and 16<=i%40<=24 for i in diff)
 c.press(' ');assert 'Your entire party has perished' in c.out,c.out
 c.press(' ');assert 'HIGH SCORES' in c.out and 'CAROL' in c.out,c.out
 assert not c.mem.romwrites and c.mem.bank is None
 print('PASS bank',bank,'scores, ordering, dynamic engravings, death dialog, tombstone and replay',flush=True)
# Exact score arithmetic and all occupation multipliers; preserve the ranking on winter/failure.
c=MiniCPU(bank=127);c.keyboard=None;c.stick=15;c.run()
c.mem[L['health']:L['health']+5]=bytes([100,60,30,10,0])
for k,v in dict(alive=4,oxen=6,clothes=5,wheels=2,axles=2,tongues=1).items():setv(c,k,v)
for k,v in dict(food=124,ammo=249,money=124).items():set16(c,k,v)
base=1400+24+20+4+4+24
for multiplier in (1,2,3):
 setv(c,'profession',multiplier);call(c,'scorecalc');assert c.read16('pointshealth')==1400 and c.read16('pointssupply')==52 and c.read16('pointscash')==24 and c.read16('score')==base*multiplier,(multiplier,c.read16('score'),base)
print('PASS scoring breakdown and all three multipliers')
