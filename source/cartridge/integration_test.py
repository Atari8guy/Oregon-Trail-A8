from pathlib import Path
from test import CPU,L,DISK,test,test_classic
import build
sectors=list(map(int,Path('sectors.txt').read_text().split(',')))
# Boot test: execute boot continuation from first 4 sectors.
c=CPU();c.mem[0x2000:0x8000]=bytes(0x6000);c.mem[0xa200:0xbc00]=bytes(0x1a00);c.mem[0x0b00:0x1800]=bytes(0xd00);c.pc=0x706;c.push(0x9f);c.push(0xff);c.mem[0xa000:0xa00a]=bytes([0xa2,0x60,0xa9,7,0x8d,0xa2,3,0x4c,0x56,0xe4]);c.run();assert c.c==0 and c.word(0x0a)==L['start'];assert c.mem[0x2000:L['mainend']]==build.low;assert c.mem[0xa200:L['landend']]==build.high;assert c.mem[0x0b00:L['auxend']]==build.aux
print('Disk bootstrap loads low and high code correctly.')
# Establish classic game with actual high OS screen address.
def start(c):
 c.mem[0x58:0x5a]=bytes([0x40,0xbc]);c.mem[0x22f]=0x22;c.run();c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
def screen(c,i,mapmode=False):
 raw=Path(f'asset{i}.bin').read_bytes();assert c.read('sceneactive')==1 and c.read('landwhich')==i,(i,c.out,c.read('landwhich'))
 assert c.mem[0xa100:0xa180]==raw[:128]
 if not mapmode:
  assert c.mem[0x8000:0x8c80]==raw[128:3328],i;assert c.mem[0x9000:0x9c80]==raw[3328:],i
 assert c.word(0x230)==0xa000 and c.word(0x200)==L['landdli'];assert c.mem[0x22f]==(0x3a if i in (0,1,3,5,9,13,16) else 0x22)
 c.press(' ');assert not c.read('sceneactive') and c.mem[0x22f]==0x22 and c.mem[0x2f4]==0x80

def check(c):
 start(c)
 for i in range(17):
  c.mem[L['place']]=i;c.mem[L['loc']]=1;c.pc=L['landmark'];c.run();screen(c,i)
 print('All 17 illustrations loaded, exact decoded bitmaps and palettes; display restored.')
 for p in range(17):
  c.mem[L['place']]=p;c.pc=L['map'];c.run();raw=Path('asset17.bin').read_bytes();a=int(Path('map_addresses.txt').read_text().split(',')[p],16);assert c.mem[a]==c.mem[a+40]==255
  expected=bytearray(raw[128:]);offset=(a-0x8000 if a<0x9000 else 3200+a-0x9000);expected[offset]=expected[offset+40]=255;assert c.mem[0x8000:0x8c80]+c.mem[0x9000:0x9c80]==expected
  footer=''.join(chr((v&127)+32) for v in c.mem[0xbc40:0xbc40+120]);assert 'MAP OF THE OREGON TRAIL' in footer and 'LAST STOP:' in footer
  screen(c,17,True)
 print('All 17 map marker positions, footer, exact bitmap and return paths verified.')
 return c
c=check(CPU());c.fail_sector=sectors[1]+1;c.mem[L['place']]=1;c.mem[L['loc']]=1;c.pc=L['landmark'];c.run();assert 'ARTWORK DISK READ ERROR' in c.out and not c.read('sceneactive');c.press(' ');print('Disk read error restores display.')
