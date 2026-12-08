"""Create a blank dedicated single-density score disk (not bootable). Never overwrite a save."""
from pathlib import Path
import struct, functools, operator
root=Path(__file__).resolve().parent
record=b''.join(x.ljust(9,b'\0') for x in (b'B FORD',b'E KIM',b'H JORDAN'))+bytes(6)
assert len(record)==33
sector=(b'OTHS096!'+record+bytes([sum(record)&255,functools.reduce(operator.xor,record,0)])).ljust(128,b'\0')
image=bytes(719*128)+sector
header=struct.pack('<HHHB',0x296,len(image)//16,128,0)+bytes(9)
path=root.parent/'Oregon_Trail_High_Scores.atr'
with path.open('xb') as f:f.write(header+image)
print(path)
