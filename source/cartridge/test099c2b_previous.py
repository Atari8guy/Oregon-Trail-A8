"""Regression checks for player-reported fixes. Execute actual cartridge 6502 bytes.
ANTIC/VBI rendering is mocked: visual glitches still require emulator/hardware confirmation.
"""
from pathlib import Path
import sys, functools, operator
sys.argv.append('--intro-only')
from test_flash0985 import boot,qualify,FlashMemory,BASE,END,ROM
from diagonal_test import MiniCPU,L
from panel_test import begin,text
from misfortune_test import EventMixin
from diagonal_test import CartCPU
class EventCart(EventMixin,CartCPU):
 def __init__(self,bank):
  super().__init__(bank=bank);self.mem=FlashMemory(self.mem,bank,bytearray(ROM))
def put(c,k,v):c.mem[L[k]]=v
def call(c,addr):
 c.pc=L[addr] if isinstance(addr,str) else addr;c.sp=255;c.push(6);c.push(255)
 c.mem[0x700:0x705]=bytes([0xa2,0x60,0x4c,0x56,0xe4]);c.mem[0x3a2]=7;c.run()
def ranking(c):
 n,lo,hi=[L[k] for k in ['hsnames','hslo','hshi']]
 return [(bytes(c.mem[n+i*9:n+(i+1)*9]).split(b'\0')[0].decode(),c.mem[lo+i]+256*c.mem[hi+i]) for i in range(10)]
def oldrecord(names,points):
 data=b''.join(n.encode().ljust(9,b'\0') for n in names)+bytes(p&255 for p in points)+bytes(p>>8 for p in points)
 return (b'OTHS096!'+data+bytes([sum(data)&255,functools.reduce(operator.xor,data,0)])).ljust(63,b'\xff')+b'\0'
H={k:int(v[1:],16) for k,v in (l.split(' = ') for l in Path('hunt_symbols.txt').read_text().splitlines())}
for bank,mask in [(0,0x7ff),(127,0x7fff)]:
 # Real Atari CIO EOL code, not Python carriage return. Return must stop at current event.
 c=EventCart(bank);c.event=3;begin(c);put(c,'place',4);put(c,'loc',0);put(c,'remain',150)
 c.press('1');r=text(c);assert 'PRESS RETURN TO SIZE UP THE SITUATION' in r[15],r
 days=c.read16('days');miles=c.read16('miles');c.press(chr(155))
 assert c.read16('days')==days and c.read16('miles')==miles and not c.read('sceneactive') and 'What is your choice?' in c.out,c.out
 # Distinguish Return from ESC at the low-level CIO wrapper.
 c.keys.append(155);call(c,'key');assert c.a==13
 c.keys.append(27);call(c,'key');assert c.a==27
 # Disease death shown once in modal, no pending second exhaustion message.
 put(c,'loc',0);put(c,'alive',4);c.mem[L['health']+1]=0;c.mem[L['deathpending']+1]=3;put(c,'sickperson',1);put(c,'diseasekind',4);put(c,'eventflag',1)
 call(c,'sceneinit');call(c,'classictravelview');c.a=0;call(c,'trailnotice')
 assert c.mem[L['deathpending']+1]==0
 assert 'DIED OF TYPHOID' in '\n'.join(text(c)),'\n'.join(text(c))
 c.press(chr(155));assert c.read('eventflag')==1
 # Check ten scores with legacy migration, sorting, power loss, and new slots.
 rom=bytearray(ROM);rom[BASE:BASE+64]=oldrecord(['OLD','FARMER','THIRD'],[3500,2000,1000]);rom[BASE+64:BASE+128]=oldrecord(['LEGACY','OLD','FARMER'],[5000,3500,2000])
 c=boot(rom,bank,mask);assert ranking(c)[:3]==[('LEGACY',5000),('OLD',3500),('FARMER',2000)],ranking(c)
 for i in range(12):qualify(c,f'P{i}',3000+i*500)
 expected=sorted([('LEGACY',5000),('OLD',3500),('FARMER',2000)]+[(f'P{i}',3000+i*500) for i in range(12)],key=lambda x:x[1],reverse=True)[:10]
 # Ties preserve earlier scores; P4 5000 and P1 3500 equal legacy entries.
 assert ranking(c)==expected,(ranking(c),expected)
 assert ranking(boot(rom,bank,mask))==expected
 assert rom[BASE+255]==0
 c=boot(rom,bank,mask);c.press('1h');assert 'The Oregon Top Ten' in c.out and 'Trail guide' in c.out and 'Adventurer' in c.out,c.out
 c.press('y');assert 'POINTS ARE EARNED FOR' in c.out
 c.press(' ');assert c.read('introactive')
 before=bytes(rom);c=boot(rom,bank,mask,readonly=True);qualify(c,'READONLY',12000);assert c.read('hsstatus')==2 and bytes(rom)==before
 c=boot(rom,bank,mask,cut=5);qualify(c,'TORN',12000);assert c.read('hsstatus')==2 and ranking(boot(rom,bank,mask))==expected
 # Hunt repeatedly: three initial animals can be replaced; rabbit-heavy species distribution.
 c=boot(bytearray(ROM),bank,mask);c.mem[0x8000:0x8c80]=Path('hunt.bin').read_bytes()
 total=0;counts={20:0,60:0,200:0}
 for seed in range(20):
  c.random.seed(seed);c.mem[H['hax']:H['hax']+3]=b'\xff'*3;c.mem[H['hspawn']:H['hspawn']+3]=bytes([18,90,162]);c.mem[H['hdead']]=0
  sightings=0
  for i in range(225):
   prev=bytes(c.mem[H['hax']:H['hax']+3]);c.mem[H['hphase']]=i&255;call(c,H['hanimals'])
   for j in range(3):
    if prev[j]==255 and c.mem[H['hax']+j]!=255:
     sightings+=1;counts[c.mem[H['hweights']+j]]+=1
  total+=sightings
 assert 60<=total<=80 and counts[20]>counts[200],(total,counts)
 print('PASS bank',bank,'real CIO Return, separate ESC, single disease death, ten scores + migration + torn writes, rating and help; hunting',total,'sightings/20 hunts',counts,flush=True)
