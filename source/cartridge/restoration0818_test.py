"""Restored text and ferry confirmation tests. Atari OS and video are mocked."""
import ast,json,re,hashlib,sys
from pathlib import Path
sys.argv.append('--intro-only')
from test import CPU,L,DISK
from cart_test import CartCPU
from panel_test import begin
import build
root=Path(__file__).resolve().parent
manifest=json.loads((root/'restoration_manifest.json').read_text())
for filename,strings in manifest['text'].items():
 source=(root/filename).read_text()
 actual={k:ast.literal_eval(v) for k,v in re.findall(r'(?m)^(\w+):\n\.text ([^\n]+)',source)}
 for label,value in strings.items():assert actual.get(label)==value,(filename,label)
 print('PASS: all',len(strings),'original text strings match',filename)
for filename,digest in manifest['art_sha256'].items():
 assert hashlib.sha256((root/filename).read_bytes()).hexdigest()==digest,filename
print('PASS:',len(manifest['art_sha256']),'protected graphics assets match current manifest')
for i,sector in enumerate(map(int,(root/'sectors.txt').read_text().split(','))):
 b=(root/f'packed{i}.bin').read_bytes();assert DISK[(sector-1)*128:(sector-1)*128+len(b)]==b
for i in range(19):
 b=(root/f'overlay{i}.bin').read_bytes();assert DISK[(948+i)*128:(948+i)*128+len(b)]==b
assert DISK[930*128:948*128]==(root/'party_art.bin').read_bytes()
assert DISK[1014*128:1029*128]==(root/'supplies_art.bin').read_bytes()
print('PASS: all packed landmark/map, PMG, party and inventory assets match disk')

def ferry(c,delay):
 begin(c); c.mem[L['place']]=1;c.mem[L['loc']]=1
 c.press('1 ');assert 'RIVER CROSSING' in c.out,c.out
 depth=c.read('depth'); money=c.read16('money');days=c.read16('days');food=c.read16('food')
 orig=c.rd;rolls=iter([7,6,delay-1,delay-1]);
 def controlled(ad):
  if ad==0xd20a and c.word(0x100+((c.sp+1)&255))==L['ferryroll']+2:return next(rolls)
  return orig(ad)
 c.rd=controlled;c.press('3');assert f'{delay} days.' in c.out,c.out
 assert c.read16('money')==money and c.read16('days')==days and c.read('depth')==depth
 c.press('n');assert 'RIVER CROSSING' in c.out and c.read('loc')==1
 assert c.read16('money')==money and c.read16('days')==days and c.read16('food')==food and c.read('depth')==depth
 c.press('3y');assert c.read('loc')==0 and c.read('crossmethod')==2
 assert c.read16('money')==money-10 and c.read16('days')==days+delay+1,(delay,c.read16('days'),days)
 assert c.read16('food')==food-15*(delay+1)
 print(type(c).__name__,'PASS ferry',delay,'days; rejected out-of-range RNG, declined unchanged, accepted wait plus crossing day')
for delay in range(1,7):ferry(CPU(),delay)
for bank,delay in [(0,1),(127,6)]:ferry(CartCPU(bank=bank),delay)
