"""v0.9.9d tests against actual cartridge binaries. OS, ANTIC, POKEY and NOR mocked."""
from pathlib import Path
import sys
sys.argv.append('--intro-only')
exec(Path('test099c2a.py').read_text().split('for bank,mask in [(0,0x7ff)')[0])
from panel_test import text

def put16(c,k,v):c.mem[L[k]:L[k]+2]=v.to_bytes(2,'little')
def rows(c):return '\n'.join(text(c))

def fresh(bank,mask,rom=None,**kw):
 c=EventCart(bank);c.event=255
 c.mem=FlashMemory(c.mem,bank,bytearray(ROM) if rom is None else rom,mask=mask,**kw)
 begin(c);return c

def patch(c,k):c.mem[L[k]]=0x60

for bank,mask in ([(127,0x7fff)] if "--new" in sys.argv else [(0,0x7ff)] if "--old" in sys.argv else [(0,0x7ff),(127,0x7fff)]):
 c=fresh(bank,mask);put(c,'place',14);put(c,'loc',1)
 c.pc=L['main'];c.run();c.press('1');assert 'BLUE MOUNTAINS - THE TRAIL DIVIDES' in c.out,c.out
 patch(c,'travelstart');c.keys.append(ord('2'));call(c,'bluekey')
 assert c.read('routejump')==2 and c.read('remain')==55 and c.read('loc')==0
 call(c,'reachplace');assert c.read('place')==17 and c.read('routejump')==0
 put(c,'loc',1);call(c,'locationstore');assert c.c
 call(c,'leave');assert c.read('remain')==120 and c.read('loc')==0
 call(c,'reachplace');assert c.read('place')==15
 put(c,'place',14);put(c,'loc',1);c.keys.append(ord('1'));call(c,'bluekey');assert c.read('remain')==125 and not c.read('routejump');call(c,'reachplace');assert c.read('place')==15
 # New fort's actual bitmap and marker load; store factor.
 c=fresh(bank,mask);put(c,'place',17);put(c,'loc',1);c.pc=L['landmark'];c.run();b=Path('walla_art.bin').read_bytes()
 assert c.read('landwhich')==20 and bytes(c.mem[0xa100:0xa180])==b[:128] and bytes(c.mem[0x8000:0x8c80])==b[128:3328] and bytes(c.mem[0x9000:0x9c80])==b[3328:]
 assert 'FORT WALLA WALLA' in rows(c),rows(c)
 c.press(' ');c.pc=L['map'];c.run();assert c.read('landwhich')==17 and c.mem[0x8647]==255 and c.mem[0x866f]==255
 c.press(' ');c.pc=L['shop'];c.run();assert c.read('mattfactor')==10
 print('PASS bank',bank,'Walla branch, 55+120 vs 125 miles, store x2.5, artwork and map marker',flush=True)
 # Toll selection from actual loaded rafting module; then cash arithmetic in isolated calls.
 c=fresh(bank,mask);put(c,'place',15);put(c,'loc',1);put(c,'oxen',5);put16(c,'money',100);put(c,'cashfrac',0)
 c.pc=L['raftload'];c.run();assert 'Take the Barlow Toll Road' in c.out
 c.press('2');assert 'BARLOW TOLL ROAD' in c.out and '$7.50' in c.out,c.out
 c.press('n');assert c.read16('money')==100 and c.read('loc')==1
 patch(c,'leave');patch(c,'main')
 for ox,cash,frac,ans,expected in [(6,8,0,'y',(0,0)),(5,8,0,'y',(0,10)),(5,7,10,'y',(0,0)),(5,7,9,'y ',(7,9)),(0,4,19,'y ',(4,19)),(20,400,5,'y',(385,5)),(5,100,0,'n',(100,0))]:
  put(c,'oxen',ox);put16(c,'money',cash);put(c,'cashfrac',frac);c.keys.extend(map(ord,ans));call(c,'barlowpay')
  assert (c.read16('money'),c.read('cashfrac'))==expected,(ox,cash,frac,c.out,c.read16('money'),c.read('cashfrac'))
 print('PASS bank',bank,'Barlow menu, exact cash, half-dollar change, insufficient funds, cancel',flush=True)
 # Dialogue rotations, all 18 locations including inaccessible final valley via direct test.
 c=fresh(bank,mask);raw=Path('dialogue.bin').read_bytes();seen=set()
 for place in range(18):
  put(c,'place',place);put(c,'loc',1)
  for j in range(3):
   c.pc=L['talkpeople'];c.run();body=raw[(place*3+j)*128:(place*3+j+1)*128].split(b'\0')[0].decode()
   # text screen uses uppercase native font; every line is preserved.
   r=rows(c)
   for line in body.splitlines():
    if line:assert line.upper() in r,(place,j,line,r)
   seen.add(body);c.press(' ')
  assert c.mem[L['talkseen']+place]==0
 assert len(seen)==54
 print('PASS bank',bank,'54 distinct dialogue records, 3 per location and correct wraparound',flush=True)
 # Separate grave records in shared journal, interleaved with scores and reboot.
 rom=bytearray(ROM);c=fresh(bank,mask,rom);qualify(c,'SCORE',3500)
 c.mem[L['name0']:L['name0']+9]=b'PIONEER\0\0';put(c,'place',14);put(c,'routejump',2);put(c,'loc',0);put(c,'remain',35);put16(c,'miles',1555);put(c,'graveepitaph',2)
 call(c,'gravewrite');assert rom[BASE+128:BASE+136]==b'OTGR099\0' and rom[BASE+255]==0
 c=fresh(bank,mask,rom);assert ranking(c)[0]==('SCORE',3500) and c.read('gravevalid')==1,(ranking(c),c.read('gravevalid'),rom[BASE:BASE+256].hex())
 assert bytes(c.mem[L['gravedata']:L['gravedata']+15])==b'PIONEER\0\0'+(1555).to_bytes(2,'little')+bytes([14,2,2,35])
 # Wrong branch / too early: do not show. Correct branch: show once and continue.
 put(c,'place',14);put(c,'routejump',0);put(c,'remain',20);call(c,'gravecheck');assert not c.read('graveseen')
 put(c,'routejump',2);put(c,'remain',40);call(c,'gravecheck');assert not c.read('graveseen')
 put(c,'remain',30);call(c,'gravecheck');assert c.read('graveseen') and 'PIONEER' in rows(c) and 'MAY THOSE WHO FOLLOW FARE BETTER.' in rows(c),rows(c)
 c.press(' ');call(c,'gravecheck');assert not c.read('introactive') and c.read('graveseen')
 qualify(c,'NEXT',4000);c=fresh(bank,mask,rom);assert ranking(c)[0]==('NEXT',4000) and c.read('gravevalid')
 old=bytes(rom);c=fresh(bank,mask,rom,cut=3);c.mem[L['name0']:L['name0']+9]=b'TORN\0\0\0\0\0';call(c,'gravewrite');c=fresh(bank,mask,rom);assert bytes(c.mem[L['gravedata']:L['gravedata']+7])==b'PIONEER' and ranking(c)[0]==('NEXT',4000)
 assert rom[:BASE]==ROM[:BASE] and rom[END:]==ROM[END:]
 print('PASS bank',bank,'grave save, cold reboot, route-sensitive encounter, score coexistence, interrupted write',flush=True)
 # Audio ends in silence, mute path does not touch audio control.
 put(c,'musicflag',1);put(c,'place',0);call(c,'musicplay');assert c.mem[0xd201]==0
 put(c,'place',1);call(c,'musicplay');assert c.mem[0xd201]==0
 put(c,'musicflag',0);c.mem[0xd201]=0x55;call(c,'musicplay');assert c.mem[0xd201]==0x55
 print('PASS bank',bank,'period cue selection and mute',flush=True)
