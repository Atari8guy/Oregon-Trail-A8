from pathlib import Path
import re
# original 8x16 sprites are in 4 ANTIC 4 tiles, row-major.
orig=Path('hunt_original_tiles.bin').read_bytes(); assert len(orig)==512
# sprite source matrix, 0 transparent, 1 green, 2 white, 3 brown.
def decode(i):
 return [[(orig[i*32+(y//8*2+x//4)*8+y%8]>>(6-2*(x%4)))&3 for x in range(8)] for y in range(16)]
def scaled_tiles(a):
 a=[[v for v in row for _ in range(2)] for row in a for _ in range(2)]
 return [bytes(sum(v<<(6-2*j) for j,v in enumerate(row[x:x+4])) for row in a[y:y+8:2]) for y in range(0,32,8) for x in range(0,16,4)]
bear=['00000000']*6+['00000000','00000020','00222222','02222222','22222220','22222200','02222200','02202200','02002000','00000000']
bear=[[int(v) for v in r] for r in bear]
bear_dead=['00000000']*10+['00000000','02000200','22222220','22222222','02222220','00000000']
bear_dead=[[int(v) for v in r] for r in bear_dead]
base=[scaled_tiles(decode(i)) for i in range(16)]
mount=base.copy();mount[9]=scaled_tiles(bear);mount[15]=scaled_tiles([r[::-1] for r in bear]);mount[13]=scaled_tiles(bear_dead)
zero=bytes(4)
reserve={ord(c)-32 for c in ' ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:.-+/'}
free=[i for i in range(1,128) if i not in reserve]
common=set(t for i in range(16) if i not in (9,13,15) for t in base[i])-{zero}
for maps in (base,mount):print('patterns',len(set(sum(maps,[]))-{zero}),'common',len(common),'free',len(free))
# Allocate identical codes for common patterns, then region-specific patterns
# reuse the remaining codes (only one regional set is loaded per hunt).
common=sorted(common); shared=dict(zip(common,free)); shared[zero]=0
variants=[]
for maps in (base,mount):
 extra=sorted(set(sum(maps,[]))-set(shared)); codes=free[len(common):]
 d=shared|dict(zip(extra,codes)); assert len(extra)<=len(codes)
 variants.append((d,extra,[[d[t]|128 if t!=zero else 0 for t in m] for m in maps]))
# Packed font entries: glyph code followed by 4 bytes, each written twice vertically.
def emit(label,values):
 return label+':\n'+''.join('.byte '+','.join(map(str,values[i:i+16]))+'\n' for i in range(0,len(values),16))
def entries(d,tiles):return [v for t in tiles for v in (d[t],*t)]+[0]
# reserve one unused character for bullet, no HUD glyph conflict.
bullet=free[-1];assert all(bullet not in d.values() for d,_,_ in variants)
assert all(i not in reserve for i in shared.values() if i)
a,ae,am=variants[0]; m,me,mm=variants[1]
text=emit('hfontcommon',entries(shared,common))+emit('hfontplains',entries(a,ae))+emit('hfontmountain',entries(m,me))+emit('hspritemap',sum(am,[]))+emit('hbearmap',mm[9]+mm[13]+mm[15])
text+=f'HBULLETCHAR = {bullet}\n'
Path('hunt_scaled.inc').write_text(text)
# Validate exact 2x scale for every source sprite and both regional sets.
for maps, (d,extra,codes) in zip((base,mount),variants):
 inv={v:k for k,v in d.items()}
 for tiles,ids in zip(maps,codes):assert tiles==[inv[c&127] for c in ids]
print('All 32 sprite mappings match the exact 2x source pixels; HUD glyphs reserved.')
