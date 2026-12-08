from pathlib import Path
import json,re,numpy as np
from inspect_sprites import atlas,maps,decode
p=Path('trail.asm');s=p.read_text();s=s.replace(".text '9. Abandon journey\\n0. Talk to people\\nWhat is your choice? '",".text '0. Talk to people\\nQ. Abandon journey\\nWhat is your choice? '")
s=s.replace('CMP #57\nBEQ quit\nJMP main','CMP #81\nBEQ quit\nCMP #113\nBEQ quit\nJMP main',1).replace('BCS shop\nJMP quit\nclassic8:','BCS shop\nJMP main\nclassic8:',1)
# Keep the original wording, except for the explicitly requested menu change.
manifest=json.loads(Path('restoration_manifest.json').read_text());manifest['text']['trail.asm']['str35']='0. Talk to people\nQ. Abandon journey\nWhat is your choice? ';Path('restoration_manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
# Hunter isolated dot tiles (all four consist solely of the isolated dot).
mp=maps(); a=atlas()
for i,j in [(2,14),(3,0),(6,7),(10,4)]:
 assert np.count_nonzero(a[mp[i,j]])==1;mp[i,j]=0
h=Path('hunt.asm');t=h.read_text()
def emit(l,v):return l+':\n'+''.join('.byte '+','.join(map(str,v[i:i+16]))+'\n' for i in range(0,len(v),16))
t=re.sub(r'^hspritemap:\n(?:\.byte .*\n)+',emit('hspritemap',mp.ravel().tolist()),t,flags=re.M)
# Retain upper 24 scanlines, author alternate foot positions for each facing.
# Each gait row fits the existing 4x4 sprite, using nearest mono atlas glyphs.
# Left and right poses are independent because the existing atlas contours differ slightly.
legs={
5:['....########....','.....#######....','......###.##....','.......#####....','.....####.......','...###..###.....','..###.....##....','................'],
7:['##.##...##......','..###...###.....','...###...##.....','....##....##....','...##......##...','..##........##..','..##........###.','................'],
14:['......##...##.##','.....###...###..','.....##...###...','....##....##....','...##......##...','..##........##..','.###........##..','................'],
9:['###.##...####...','.####....###....','..###...###.....','...##...##......','...##....##.....','..##......##....','.###......###...','................'],
15:['....###...#####.','...###...####...','..###....###....','..##......##....','.##.......##....','.###.......##...','...........###..','................'],
}
bearlegs={9:['..###########...','..###...#####...','...###...###....','....##...###....','....##....##....','...###.....##...','...###.....###..','................'],15:['...###########..','...#####...###..','....###...###...','....###...##....','.....##...##....','....##.....###..','...###.....###..','................']}
# Use atlas glyphs only, no change to approved body or landscape glyphs.
# Penalize false ink and enforce changed leg silhouette.
results=[]
for m in (False,True):
 at=atlas(m); ma=maps(m); gait=ma[:,12:16].copy(); legal=[k for k,v in at.items() if set(v.ravel())<={0,2}]
 for i,rows in (legs | (bearlegs if m else {})).items():
  target=np.array([[2*(c=='#') for c in row] for row in rows],np.uint8)
  for j in range(4):
   q=target[:,4*j:4*j+4]
   gait[i,j]=min(legal,key=lambda k:(np.count_nonzero(q!=at[k]),np.count_nonzero((q==0)&(at[k]!=0))))
  assert not np.array_equal(gait[i],ma[i,12:16]),(m,i)
  print('mount',m,'sprite',i,'gait',gait[i].tolist())
  print('\n'.join(''.join('#' if x else '.' for x in r) for r in np.hstack([at[c] for c in gait[i]])))
 results.append(gait)
# Store tables in spare resident space rather than reducing the text or extending disk allocation.
s=s.replace('mainend:\n',emit('huntgaitplains',results[0].ravel().tolist())+emit('huntgaitmount',results[1].ravel().tolist())+'mainend:\n',1);p.write_text(s)
# Replace fake animation (alternating facing) with actual gait, based on horizontal step parity.
start=t.index('hnormalanimal:\n');end=t.index('hnextanimal:\n',start)
t=t[:start]+'''hnormalanimal:
LDA hadir,X
CMP #255
BNE.S haeven
LDA hleftcodes,X
STA hcode
haeven:
JSR hdraw
; Only live animals animate. Alternate feet on each horizontal movement.
LDX hindex
LDA hdead
BEQ.S hgaitlive
CPX hkill
BEQ.S hnextanimal
hgaitlive:
LDA hax,X
AND #1
BEQ.S hnextanimal
LDA hcode
SEC
SBC #192
TAX
LDY #120
LDA place
CMP #6
BCS.S hgaitmount
hgaitplains:
LDA huntgaitplains,X
STA (PTR),Y
INX
INY
CPY #124
BCC.S hgaitplains
JMP hnextanimal
hgaitmount:
LDA huntgaitmount,X
STA (PTR),Y
INX
INY
CPY #124
BCC.S hgaitmount
'''+t[end:]
h.write_text(t)
