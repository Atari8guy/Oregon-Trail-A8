"""Verify actual hunting atlas bytes, protected HUD glyphs, and disk allocations."""
from pathlib import Path
from hunt_test import HuntCPU,H,L,begin
from test import DISK
from PIL import Image
root=Path(__file__).parent
bin=(root/'hunt.bin').read_bytes();pos=H['hfontcommon']-0x8000
expected={}
while bin[pos]:
 code=bin[pos];rows=bin[pos+1:pos+5];pos+=5
 if code&128:out=bytes(v for b in rows for v in (b,b))
 else:out=bytes(sum(2<<(6-2*x) for x in range(4) if n&(8>>x)) for b in rows for n in (b>>4,b&15))
 expected[code&127]=out
assert any(g[::2]!=g[1::2] for g in expected.values()),'No independent vertical detail'
reserve={ord(c)-32 for c in ' ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:.-+/'}
assert not reserve.intersection(expected)
mountain={}
pos=H['hmountainfont']-0x8000
while bin[pos]:
 code=bin[pos]; rows=bin[pos+1:pos+5];pos+=5
 if code&128:out=bytes(v for b in rows for v in (b,b))
 else:out=bytes(sum(2<<(6-2*x) for x in range(4) if n&(8>>x)) for b in rows for n in (b>>4,b&15))
 mountain[code&127]=out
assert not reserve.intersection(mountain)
for place in (2,8):
 c=HuntCPU();c.script='move';begin(c);c.mem[L['place']]=place;c.mem[L['loc']]=0
 for i in reserve:
  if i:c.mem[0xe000+i*8:0xe008+i*8]=bytes([i]*8)
 c.press('8 ')
 assert c.read('sceneactive')==1
 for i,g in (expected| (mountain if place>=6 else {})).items():assert c.mem[0x9000+i*8:0x9008+i*8]==g,(place,i)
 for i in reserve:
  if i:assert c.mem[0x9000+i*8:0x9008+i*8]==bytes([i]*8),(place,i)
 base=H['hspritemap']-0x8000;maps=bytearray(bin[base:base+256])
 if place>=6:
  p=H['hbearmap']-0x8000;maps[144:160]=bin[p:p+16];maps[208:224]=bin[p+16:p+32];maps[240:256]=bin[p+32:p+48];maps[:16]=bin[p+48:p+64]
 assert c.mem[H['hspritemap']:H['hspritemap']+256]==maps
 print('PASS: native glyphs, independent scanlines, directional sprite maps, regional big game, HUD preserved; place',place)
# Check both disk sectors and the archived source assets.
for i,sector in enumerate(map(int,(root/'sectors.txt').read_text().split(','))):
 b=(root/f'packed{i}.bin').read_bytes();assert DISK[(sector-1)*128:(sector-1)*128+len(b)]==b
for i in range(19):
 b=(root/f'overlay{i}.bin').read_bytes();assert DISK[(948+i)*128:(948+i)*128+len(b)]==b
print('PASS: all 18 packed landmark/map assets and 19 PMG overlays intact')
