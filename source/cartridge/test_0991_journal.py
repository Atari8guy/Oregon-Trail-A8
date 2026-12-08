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

for bank,mask in [(0,0x7ff),(127,0x7fff)]:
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
