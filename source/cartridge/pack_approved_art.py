"""Pack the approved native d7 artwork without re-quantizing or modifying it."""
from pathlib import Path
R=Path(__file__).resolve().parent

def compress(data):
    out=bytearray(); lit=bytearray(); i=0
    def flush():
        while lit:
            chunk=lit[:128];del lit[:128]
            out.append(len(chunk)-1);out.extend(chunk)
    while i<len(data):
        j=i+1
        while j<len(data) and data[j]==data[i] and j-i<128:j+=1
        if j-i>=3:flush();out.extend((257-(j-i),data[i]));i=j
        else:
            lit.extend(data[i:j]);i=j
            if len(lit)>=128:flush()
    flush();out.append(128);return bytes(out)
for name in ['walla','victory']:
    a=(R/(name+'_art.bin')).read_bytes();assert len(a)==6528
    p=a[:128]+compress(a[128:3328])+compress(a[3328:]);p=p.ljust((len(p)+127)//128*128,b'\0')
    (R/(name+'_packed.bin')).write_bytes(p)
    print(name,len(p)//128,'sectors')
