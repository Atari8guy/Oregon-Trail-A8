"""CPU-level test of actual ROM boot and bank-switching; OS and video mocked."""
import struct
import sys
from pathlib import Path
import test
from test import CPU,L,DISK
import build
ROOT=Path(__file__).resolve().parent
CART=(ROOT.parent/'Oregon_Trail_A8_v100.car').read_bytes()
ROM=CART[16:]; assert CART[:4]==b'CART' and struct.unpack('>III',CART[4:16])==(42,sum(ROM)&0xffffffff,0)
NEW=(ROOT.parent/'Oregon_Trail_A8_v100_MaxFlash_New.car').read_bytes()
assert NEW[16:]==ROM and struct.unpack('>I',NEW[4:8])[0]==75
assert ROM[8192:8192+len(DISK)]==DISK
class BankMemory(bytearray):
    def __init__(self,base,bank):
        super().__init__(base);self.bank=bank;self.switches=[];self.romwrites=[]
    def __getitem__(self,key):
        if isinstance(key,int):
            if key==0xd013:return int(self.bank is not None)
            if self.bank is not None and 0xa000<=key<0xc000:return ROM[self.bank*8192+key-0xa000]
        return super().__getitem__(key)
    def __setitem__(self,key,value):
        if isinstance(key,int):
            if 0xd500<=key<=0xd5ff:
                self.bank=None if key&128 else key&127
                self.switches.append(self.bank);return
            if self.bank is not None and 0xa000<=key<0xc000:
                self.romwrites.append((key,value));return
        super().__setitem__(key,value)
class CartCPU(CPU):
    def __init__(self,keys='',bank=127):
        super().__init__(keys)
        # Do not preload any program, resident reader or assets into RAM.
        self.mem[0x700:0xc000]=bytes(0xb900)
        self.mem=BankMemory(self.mem,bank)
        self.mem[0x58:0x5a]=bytes([0x40,0x9c]);self.mem[0x6a]=0xa0
        self.mem[0x2e4]=0xa0;self.mem[0x3fa]=1;self.mem[0x22f]=0x22
        self.mem[0xd301]=0xfd;self.mem[0xd01f]=7
        self.pc=self.word(0xbffa)
        self.screenopened=False
    def run(self,limit=4000000):
        return super().run(limit)
# CPU mock's CIO handling includes re-opening E: after the cartridge is disabled.
for bank in (() if "--intro-only" in sys.argv else (0,127)):
 c=CartCPU(bank=bank);c.run()
 assert 'SELECT GAME MODE' in c.out and c.mem.bank is None
 assert c.mem[0x6a]==0xc0 and c.mem[0x2e4]==0xc0 and c.mem[0x3fa]==0 and c.mem[0xd301]&2
 assert c.word(0x58)==0xbc40 and c.screenopened
 mutable={L[k] for k in ('strptr','sceneactive','txtcol','txtmargin','oldfont','oldlistlo','oldlisthi','oldpf0','oldpf2','oldpf3','olddlilo','olddlihi','introactive','introolddma','introoldpf1','introoldbk','intropatch','introkind')}|{L['strptr']+1}
 assert all(a==b or 0x2000+i in mutable for i,(a,b) in enumerate(zip(c.mem[0x2000:L['mainend']],build.low))) and all(a==b or 0xa200+i in mutable for i,(a,b) in enumerate(zip(c.mem[0xa200:L['landend']],build.high))) and c.mem[0x0b00:L['auxend']]==build.aux
 assert not c.sio_reads and not c.mem.romwrites
 print(f'Power-on bank {bank}: ROM boot, all engine bytes, editor reopening and RAM restore OK')
 c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
 for i,p in enumerate(range(17)):
  c.mem[L['place']]=p;c.mem[L['loc']]=1;c.pc=L['landmark'];c.run()
  assert c.read('sceneactive')==1 and c.read('landwhich')==i
  raw=(ROOT/f'asset{i}.bin').read_bytes()
  assert c.mem[0xa100:0xa180]==raw[:128]
  assert c.mem[0x8000:0x8c80]==raw[128:3328]
  assert c.mem[0x9000:0x9c80]==raw[3328:]
  assert c.mem.bank is None and not c.sio_reads and not c.mem.romwrites
  assert c.mem[0x3fa]==0 and c.mem[0xd40e]==0xc0
  c.press(' ');assert c.read('sceneactive')==0 and c.mem[0x2f4]==0x80 and c.mem[0x22f]==0x22
  c.press(' ')
 print(f'Power-on bank {bank}: all 17 on-demand bitmaps and palette data byte-exact, no SIO, display restored')
 for p in range(17):
  c.mem[L['place']]=p;c.pc=L['map'];c.run()
  assert c.read('sceneactive') and c.read('landwhich')==17
  addr=int((ROOT/'map_addresses.txt').read_text().split(',')[p],16)
  assert c.mem[addr]==c.mem[addr+40]==255 and c.mem.bank is None and not c.sio_reads
  c.press(' ')
 print(f'Power-on bank {bank}: all 17 map marker positions verified')
 # Cross immediately after displaying a bitmap, with the ROM unmapped.
 c.mem[L['place']]=1;c.mem[L['loc']]=1;c.pc=L['landmark'];c.run();c.press('  ')
 assert c.mem.bank is None and not c.read('sceneactive')
 observed=[];orig_rd=c.rd
 def capture(ad):
  if ad==0x14 and c.pc==L['crosswaitloop']+3 and c.read('animtick')==90 and not observed:
   observed.append((c.mem[0x2f4],c.mem[0xd40e],c.mem[0x2c6],c.mem[0x2c7],c.mem[0x8804],c.mem[0x8812],bytes(c.mem[0x8fc8:0x8fd0])))
  return orig_rd(ad)
 c.rd=capture;c.press('1 3y')
 assert observed==[(0x8c,0x40,0,0x36,2,4,b'\x55'*8)] and c.mem.bank is None and not c.sio_reads
 assert not c.read('sceneactive') and c.mem[0x22f]==0x22
 print(f'Power-on bank {bank}: landmark to crossing transition uses single font and no DLI')
# Run the existing end-to-end journey tests, replacing CPU construction only.
from intro_test import check
for bank in (0,127):
 check(CartCPU(bank=bank))
import sys
if "--quick" not in sys.argv and "--intro-only" not in sys.argv:
 test.CPU=CartCPU
 test.test_classic()
