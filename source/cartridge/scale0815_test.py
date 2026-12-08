"""Check the loaded font + sprite maps for exact 2x enlargement and disk allocation."""
import sys
sys.argv.append('--intro-only')
from hunt_test import HuntCPU,H,L,begin
from pathlib import Path
from PIL import Image
import scale_hunt as art
root=Path(__file__).parent
palette=[(0,0,0),(0,165,62),(238,238,238),(170,108,34)]
# ROM is mocked by the CPU harness; seed HUD glyphs so accidental overwrite is detectable.
reserved=art.reserve
scenes=[]
class Snapshot(HuntCPU):
 def rd(self,ad):
  if ad==0x2fc and H['hloop']<=self.pc<H['hnotspace']:
   # Exit on the first update, without moving or firing.
   return 28
  return super().rd(ad)
for place,expected in [(2,art.base),(8,art.mount)]:
 c=Snapshot();c.script='move';begin(c);c.mem[L['place']]=place;c.mem[L['loc']]=0
 for i in reserved:
  if i: c.mem[0xe000+i*8:0xe008+i*8]=bytes([i]*8)
 c.press('8 ')
 assert c.read('sceneactive')==1
 for i in reserved:
  if i: assert c.mem[0x9000+i*8:0x9008+i*8]==bytes([i]*8),i
 atlas=Image.new('RGB',(16*4,32*4))
 for i,sprite in enumerate(expected):
  codes=c.mem[H['hspritemap']+i*16:H['hspritemap']+(i+1)*16]
  out=Image.new('RGB',(16,32))
  for j,(code,packed) in enumerate(zip(codes,sprite)):
   rows=c.mem[0x9000+(code&127)*8:0x9008+(code&127)*8]
   assert rows==bytes(v for v in packed for _ in (0,1)),(place,i,j,code,rows,packed)
   for y,b in enumerate(rows):
    for x in range(4):out.putpixel((j%4*4+x,j//4*8+y),palette[(b>>(6-2*x))&3])
  atlas.paste(out,((i%4)*16,(i//4)*32))
 scenes.append(atlas)
 print('PASS: all 16 loaded sprite maps, exact doubled pixels, preserved HUD glyphs, region',place)
# Verify all packed assets and overlays on actual output disk, not just source.
from test import DISK
for i,sector in enumerate(map(int,(root/'sectors.txt').read_text().split(','))):
 b=(root/f'packed{i}.bin').read_bytes();assert DISK[(sector-1)*128:(sector-1)*128+len(b)]==b
for i in range(19):
 b=(root/f'overlay{i}.bin').read_bytes();assert DISK[(948+i)*128:(948+i)*128+len(b)]==b
print('PASS: all 18 packed landmark/map assets and 19 PMG overlays intact on disk')
# Save a preview of actual loaded glyphs with correct Atari wide-pixel aspect.
from PIL import ImageDraw
out=Image.new('RGB',(768,450),(0,0,0));d=ImageDraw.Draw(out)
d.text((18,12),'PLAINS - NATIVE SCALED SPRITES',fill='white');d.text((402,12),'MOUNTAINS - NATIVE SCALED SPRITES',fill='white')
for j,im in enumerate(scenes):out.paste(im.resize((384,384),Image.Resampling.NEAREST),(j*384,44))
out.save('/mnt/data/Oregon_Trail_A8_v0815_sprite_preview.png')
