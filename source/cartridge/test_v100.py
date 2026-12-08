"""Final ROM invariance and all three entry modes. CPU model, not real hardware."""
from pathlib import Path
import struct
root=Path(__file__).resolve().parent
roms=[]
for suffix,typ in [('',42),('_MaxFlash_New',75)]:
 b=(root.parent/f'Oregon_Trail_A8_v100{suffix}.car').read_bytes(); rom=b[16:]; roms.append(rom)
 assert len(rom)==1048576 and struct.unpack('>4sIII',b[:16])==(b'CART',typ,sum(rom)&0xffffffff,0)
 assert rom[0x40000:0x50000]==b'\xff'*65536
 old=root.parent/f'Oregon_Trail_A8_v0992a{suffix}.car'
 if old.exists():
  baseline=old.read_bytes()[16:]; i=baseline.index(b'v0.9.9.2a'); assert rom==baseline[:i]+b'v1.0     '+baseline[i+9:]; print(f'PASS type {typ}: exactly seven ROM bytes changed from RC',flush=True)
assert roms[0]==roms[1]
# Run the previously established integration test through the complete mode-switching suite.
exec((root/'test_combined.py').read_text().split('# A successful mainframe journey through')[0])
