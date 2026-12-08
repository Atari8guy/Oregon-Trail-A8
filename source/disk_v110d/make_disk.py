"""Build two 1050 enhanced-density ATRs from a verified v1.0 CAR (no ROM dependency at runtime)."""
import pathlib, struct, sys, hashlib
import build
from layout import RANGES, SAVE_SECTORS, ID_SECTOR
ROOT=pathlib.Path(__file__).resolve().parent
car=pathlib.Path(sys.argv[1]) if len(sys.argv)>1 else ROOT.parent/'Oregon_Trail_A8_v100.car'
b=car.read_bytes(); rom=b[16:]; assert len(rom)==1048576 and struct.unpack('>4sIII',b[:16])==(b'CART',42,sum(rom)&0xffffffff,0)
labels=dict(build.labels)
def assemble(file,origin,base={}):
 build.origin=origin; build.lines=(ROOT/file).read_text().splitlines(); build.labels=dict(base);build.run(False);return bytes(build.run(True))
def physical(logical):
 for lo,hi,d,p in RANGES:
  if lo<=logical<=hi:return d-1,p+logical-lo
 raise ValueError(logical)
disks=[bytearray(1040*128),bytearray(1040*128)]
def put(d,s,b):
 assert 1<=s<=1040 and (s-1)*128+len(b)<=len(disks[d]); disks[d][(s-1)*128:(s-1)*128+len(b)]=b
for s in [s for lo,hi,d,p in RANGES for s in range(lo,hi+1)]:
 d,p=physical(s);put(d,p,rom[8192+(s-1)*128:8192+s*128])
# Leave unused old legacy Mainframe allocation untouched; no gameplay code depends on it.
boot=assemble('disk_boot.asm',0x700); assert len(boot)==512;put(0,1,boot)
swap=assemble('disk_swap.asm',0x400); assert len(swap)==768; put(0,278,swap)
put(1,ID_SECTOR,b'OTD11C!!'.ljust(128,b'\0'))
# Patch only the JSR operand in the compressed bitmap sector reader.
# Its first palette load still uses the normal media-verifying entry.
addr=labels['landget']
assert addr==0xa4e3
patch=(200-1)*128+0xa4f9-0xa200
assert disks[0][patch:patch+3]==bytes.fromhex('20 80 07')
disks[0][patch:patch+3]=bytes.fromhex('20 86 04')
# Update menu label, without relocating any code.
old=b'v1.0     ';new=b'v1.1     ';assert len(old)==len(new) and disks[0].count(old)==1
p=disks[0].index(old);disks[0][p:p+len(old)]=new
for file,sector,count in [('disk_scores.asm',1152,6),('disk_graves.asm',1734,8)]:
 blob=assemble(file,0x8e00,labels);assert len(blob)<=count*128,(file,len(blob));d,p=physical(sector);put(d,p,blob.ljust(count*128,b'\0'));print(file,len(blob))
# Score and grave records, each with a primary and backup sector on D2.
for s,magic in zip(SAVE_SECTORS,[b'OTDS110!',b'OTDG110!',b'OTDS110!',b'OTDG110!']):
 put(1,s,magic.ljust(128,b'\0'))
for disk,name in zip(disks,['Oregon_Trail_A8_v110_D1_Boot.atr','Oregon_Trail_A8_v110_D2_Data.atr']):
 header=struct.pack('<HHHH',0x296,len(disk)//16,128,0)+bytes(8)
 out=ROOT.parent/name;out.write_bytes(header+disk);print(out.name,len(disk)+16,hashlib.sha256(out.read_bytes()).hexdigest())
# Binary invariants: only boot, version label and save overlays may differ from v1.0 logical sectors.
for s in [s for lo,hi,d,p in RANGES for s in range(max(5,lo),hi+1)]:
 if 278<=s<=283 or 1152<=s<=1157 or 1734<=s<=1741 or (s-1)*128<=disks[0].find(new)<s*128 and s<=1040:continue
 d,p=physical(s)
 expected=bytearray(rom[8192+(s-1)*128:8192+s*128])
 if s==200+(0xa4f9-0xa200)//128:
  pos=(0xa4f9-0xa200)%128; assert expected[pos:pos+3]==bytes.fromhex('20 80 07');expected[pos:pos+3]=bytes.fromhex('20 86 04')
 assert disks[d][(p-1)*128:p*128]==expected,s
print('All other logical sectors byte-identical to v1.0; bitmap reader patch verified')
