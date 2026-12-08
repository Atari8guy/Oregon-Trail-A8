from PIL import Image
from pathlib import Path
from itertools import combinations

R=Path(__file__).parent
SRC=Path('/mnt/data/willamette_valley_pixel_vista.png')

# Candidate Atari-ish colors for per-band palettes.
CANDS=[
    (0x00,(0,0,0)),        # black
    (0x0E,(245,242,231)),  # white
    (0x9A,(74,156,232)),   # sky / water blue
    (0x84,(29,84,170)),    # deep blue
    (0xCA,(86,187,50)),    # bright green
    (0xA6,(28,96,36)),     # dark green
    (0x38,(173,99,47)),    # brown
    (0x26,(222,184,120)),  # tan/peach
    (0x64,(120,72,166)),   # purple
    (0x34,(166,56,48)),    # red-brown
]

# Crop away the caption band from the improved image and fit to game resolution.
def load_scene(path:Path)->Image.Image:
    im=Image.open(path).convert('RGB')
    w,h=im.size
    # first mostly-white row marks caption block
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
out=bytearray()
palette=[]

# For each 8-scanline band, choose the best 4 colors from the candidate list.
for band in range(20):
    y0=band*8
    band_pixels=[px[x,y] for y in range(y0,y0+8) for x in range(160)]
    best_subset=None
    best_cost=None
    for combo in combinations(range(len(CANDS)),4):
        cost=0
        rgbs=[CANDS[i][1] for i in combo]
        for pr,pg,pb in band_pixels:
            d=min((pr-r)**2 + (pg-g)**2 + (pb-b)**2 for r,g,b in rgbs)
            cost += d
            if best_cost is not None and cost>=best_cost:
                break
        if best_cost is None or cost<best_cost:
            best_cost=cost
            best_subset=combo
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
            out.append((row[x]<<6)|(row[x+1]<<4)|(row[x+2]<<2)|row[x+3])

asset=bytes(palette).ljust(128,b'\0') + bytes(out)
assert len(asset)==6528
(R/'victory_art.bin').write_bytes(asset)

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
            flush(); out.extend((257-(j-i), b[i])); i=j
        else:
            lit.extend(b[i:j]); i=j
            if len(lit)>=128: flush()
    flush(); out.append(128)
    return bytes(out)

p=asset[:128]+compress(asset[128:3328])+compress(asset[3328:])
p=p.ljust((len(p)+127)//128*128,b'\0')
(R/'victory_packed.bin').write_bytes(p)
preview.resize((640,320),Image.Resampling.NEAREST).save(R/'victory_preview.png')
print('Victory asset:',len(p)//128,'sectors')
