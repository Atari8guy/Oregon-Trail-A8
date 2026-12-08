"""Improved Fort Walla Walla scenery from upgraded pixel-art source, packed into
native ANTIC E raster data. Retains the existing map patch logic."""
from PIL import Image,ImageDraw
from pathlib import Path
from itertools import combinations

P=Path(__file__).parent
SRC=Path('/mnt/data/fort_walla_walla_trading_camp.png')
CANDS=[
    (0x00,(0,0,0)),        # black
    (0x0E,(245,242,231)),  # white
    (0x9A,(74,156,232)),   # sky blue
    (0x84,(29,84,170)),    # deep blue
    (0xCA,(86,187,50)),    # bright green
    (0xA6,(28,96,36)),     # dark green
    (0x38,(173,99,47)),    # brown
    (0x26,(222,184,120)),  # tan/skin
    (0x64,(120,72,166)),   # purple
    (0x34,(166,56,48)),    # red blanket / flag stripe
    (0x1C,(240,152,64)),   # orange / fire
]

def load_scene(path:Path)->Image.Image:
    im=Image.open(path).convert('RGB')
    w,h=im.size
    cutoff=h
    for y in range(h):
        samp=[im.getpixel((x,y)) for x in range(0,w,20)]
        white=sum(1 for r,g,b in samp if r>220 and g>220 and b>220)
        if white/len(samp) > 0.60:
            cutoff=y-6
            break
    im=im.crop((0,0,w,cutoff))
    return im.resize((160,160), Image.Resampling.NEAREST)

im=load_scene(SRC)
px=im.load()
preview=Image.new('RGB',(160,160))
palette=[]; data=bytearray()
for band in range(20):
    y0=band*8
    band_pixels=[px[x,y] for y in range(y0,y0+8) for x in range(160)]
    best_subset=None; best_cost=None
    for combo in combinations(range(len(CANDS)),4):
        cost=0; rgbs=[CANDS[i][1] for i in combo]
        for pr,pg,pb in band_pixels:
            d=min((pr-r)**2 + (pg-g)**2 + (pb-b)**2 for r,g,b in rgbs)
            cost += d
            if best_cost is not None and cost>=best_cost:
                break
        if best_cost is None or cost<best_cost:
            best_cost=cost; best_subset=combo
    codes=[CANDS[i][0] for i in best_subset]
    rgbs=[CANDS[i][1] for i in best_subset]
    palette.extend(codes)
    for y in range(y0,y0+8):
        row=[]
        for x in range(160):
            pr,pg,pb=px[x,y]
            idx=min(range(4), key=lambda i:(pr-rgbs[i][0])**2 + (pg-rgbs[i][1])**2 + (pb-rgbs[i][2])**2)
            row.append(idx)
            preview.putpixel((x,y), rgbs[idx])
        for x in range(0,160,4):
            data.append((row[x]<<6)|(row[x+1]<<4)|(row[x+2]<<2)|row[x+3])
asset=bytes(palette).ljust(128,b'\0') + bytes(data)
assert len(asset)==6528
(P/'walla_art.bin').write_bytes(asset)
preview.resize((640,320),Image.Resampling.NEAREST).save(P/'walla_preview.png')

def compress(b):
    out=bytearray(); i=0; lit=bytearray()
    def flush():
        while lit:
            chunk=lit[:128]; del lit[:128]
            out.append(len(chunk)-1); out.extend(chunk)
    while i<len(b):
        j=i+1
        while j<len(b) and b[j]==b[i] and j-i<128: j+=1
        if j-i>=3:
            flush(); out.extend((257-(j-i),b[i])); i=j
        else:
            lit.extend(b[i:j]); i=j
            if len(lit)>=128: flush()
    flush(); out.append(128)
    return bytes(out)

def pack(b):
    p=b[:128]+compress(b[128:3328])+compress(b[3328:])
    return p.ljust((len(p)+127)//128*128,b'\0')
(P/'walla_packed.bin').write_bytes(pack(asset))

# existing map route patch retained
b=(P/'asset17.bin').read_bytes(); pixels=Image.new('L',(160,160)); pixels.putdata([(v>>shift)&3 for v in b[128:] for shift in (6,4,2,0)])
d=ImageDraw.Draw(pixels); mask=Image.new('1',(160,160)); md=ImageDraw.Draw(mask); md.line([(29,49),(29,41),(21,54)],fill=1)
for y in range(39,55):
    for x in range(20,31):
        if mask.getpixel((x,y)) and (x+y)%3!=0: d.point((x,y),fill=0)
d.rectangle((27,39,32,42),fill=2); d.rectangle((28,40,31,42),outline=0)
r=list(pixels.getdata()); packed=bytes((r[i]<<6)|(r[i+1]<<4)|(r[i+2]<<2)|r[i+3] for i in range(0,len(r),4)); mapb=b[:128]+packed
mp=pack(mapb); size=len((P/'packed17.bin').read_bytes()); assert len(mp)<=size,(len(mp),size)
(P/'asset17.bin').write_bytes(mapb); (P/'packed17.bin').write_bytes(mp.ljust(size,b'\0'))
print('Walla artwork',len(pack(asset))//128,'sectors; map detour added')
