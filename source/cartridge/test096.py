"""CPU-level tests with mocked SIO and actual cartridge bank loading."""
import sys
sys.argv.append('--intro-only')
from diagonal_test import MiniCPU,L
from pathlib import Path
from functools import reduce
from operator import xor
initial=Path('../Oregon_Trail_High_Scores.atr').read_bytes()[-128:]
def boot(bank,disk=None,readonly=False):
 c=MiniCPU(bank=bank);c.keyboard=None;c.stick=15;c.score_disk=disk;c.score_readonly=readonly;c.run();assert 'SELECT GAME MODE' in c.out
 return c
def ranking(c):
 n=L['hsnames'];lo=L['hslo'];hi=L['hshi']
 return [(bytes(c.mem[n+i*9:n+(i+1)*9]).split(b'\0')[0].decode(),c.mem[lo+i]+256*c.mem[hi+i]) for i in range(3)]
def qualify(c,name,points):
 c.mem[L['name0']:L['name0']+9]=name.encode().ljust(9,b'\0')
 for k,v in dict(place=16,alive=3,month=8,profession=2).items():c.mem[L[k]]=v
 c.mem[L['score']:L['score']+2]=points.to_bytes(2,'little')
 c.pc=L['enddetails'];c.sp=255;c.push(6);c.push(255)
 c.mem[0x700:0x705]=bytes([0xa2,0x60,0x4c,0x56,0xe4]);c.mem[0x3a2]=7;c.run()
for bank in (0,127):
 disk=bytearray(initial);c=boot(bank,disk);assert c.read('hsstatus')==1
 assert ranking(c)==[('B FORD',0),('E KIM',0),('H JORDAN',0)]
 for name,p in [('ALICE',1200),('BOB',900),('CAROL',1500),('DAVE',1000),('ED',800)]:qualify(c,name,p)
 expected=[('CAROL',1500),('ALICE',1200),('DAVE',1000)]
 assert ranking(c)==expected and len(c.score_writes)==4 and c.read('hsstatus')==1
 assert disk[41]==sum(disk[8:41])&255 and disk[42]==reduce(xor,disk[8:41],0)
 fresh=boot(bank,disk);assert ranking(fresh)==expected
 fresh.press('1h');assert 'CAROL' in fresh.out and 'Saving enabled' in fresh.out
 # Artwork uses loaded score names, not default names.
 fresh.mem[L['place']]=6;fresh.mem[L['loc']]=1;fresh.mem[L['edition']]=0;fresh.pc=L['landmark'];fresh.run()
 asset=Path('asset6.bin').read_bytes()[3328:];actual=bytes(fresh.mem[0x9000:0x9c80]);diff=[i for i,(a,b) in enumerate(zip(actual,asset)) if a!=b]
 assert diff and all(36<=i//40<=52 and 28<=i%40<=36 for i in diff)
 assert not fresh.mem.romwrites
 print('PASS bank',bank,'automatic write, readback, cold restart, high-score screen, engraving',flush=True)
 # Read-only disk preserves previous table and current in-memory improvement.
 c=boot(bank,disk,True);before=bytes(disk);qualify(c,'FORD',2000);assert ranking(c)[0]==('FORD',2000) and c.read('hsstatus')==2 and bytes(disk)==before
 # No disk and corrupt/foreign disks never get written.
 for bad in (None,bytearray(128),bytearray(initial)):
  if bad is not None and bad[:8]==initial[:8]:bad[10]^=1
  c=boot(bank,bad);assert c.read('hsstatus')==0;qualify(c,'KIM',300);assert ranking(c)[0]==('KIM',300) and not c.score_writes
 # Swapped valid disk with different scores is not overwritten.
 c=boot(bank,disk);other=bytearray(initial);c.score_disk=other;qualify(c,'JORDAN',2500);assert c.read('hsstatus')==2 and other==initial
 print('PASS bank',bank,'read-only, absent, corrupt, foreign, swapped disk',flush=True)
