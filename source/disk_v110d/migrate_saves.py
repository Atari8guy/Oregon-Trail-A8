"""Copy v1.1a/b score/grave sectors to a NEW v1.1c data ATR."""
from pathlib import Path
import sys
if len(sys.argv)!=4:
 raise SystemExit('Usage: python migrate_saves.py old_D2.atr new_v110c_D2.atr output_D2.atr')
a,b,out=map(Path,sys.argv[1:]); old=a.read_bytes();new=bytearray(b.read_bytes())
if out.exists():raise SystemExit('Output already exists; choose a new filename.')
if len(old)!=133136 or len(new)!=133136 or old[:2]!=b'\x96\x02' or new[:2]!=b'\x96\x02':raise SystemExit('Expected enhanced-density ATRs.')
def offset(s):return 16+(s-1)*128
if new[offset(1040):offset(1040)+8]!=b'OTD11C!!':raise SystemExit('Destination is not v1.1c Data.')
for sectors,magic in [((1015,1017),b'OTDS110!'),((1016,1018),b'OTDG110!')]:
 if not any(old[offset(s):offset(s)+8]==magic for s in sectors):raise SystemExit('Source is not a recognized Data disk or both records are damaged.')
new[offset(1036):offset(1040)]=old[offset(1015):offset(1019)]
out.write_bytes(new);print('Created',out,'; original disks unchanged. Records will be validated by the game.')
