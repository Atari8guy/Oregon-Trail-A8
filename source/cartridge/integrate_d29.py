from pathlib import Path
import re, shutil, build
p=Path('.'); d=Path('../d28work'); s=Path('trail.asm').read_text(); orig=dict(build.labels)
# Keep every resident label at its prior address. Reuse the space of the old three reads.
old=s[s.index('LDA #<278\n',s.index('\nhunt:\n')):s.index('JSR $8000\n',s.index('\nhunt:\n'))]
# 29 sectors of code at $8000, then selected 8-sector font at $9000.
new='''LDA #<1802
STA $08F0
LDA #>1802
STA $08F1
LDA #0
STA $08F2
LDA #$80
STA $08F3
LDA #29
STA $08F4
JSR $0780
BCS.S huntloadfail
LDA #<1831
LDX place
CPX #6
BCC.S huntfontsector
LDA #<1839
huntfontsector:
STA $08F0
LDA #>1831
STA $08F1
LDA #$90
STA $08F3
LDA #8
STA $08F4
JSR $0780
BCS.S huntloadfail
'''
# After 29 sectors dest=$8e80 so explicitly clear its low byte.
new=new.replace('LDA #$90\nSTA $08F3','LDA #0\nSTA $08F2\nLDA #$90\nSTA $08F3')
def size(text):
 build.origin=0x2000;build.lines=text.splitlines();build.labels=orig.copy();return len(build.run(False))
print('old/new loader lengths',size(old),size(new)); assert size(new)<=size(old)
new+='NOP\n'*(size(old)-size(new));s=s.replace(old,new,1)
for lab in ('huntgaitplains','huntgaitmount'):
 pat=r'^'+lab+r':\n(?:\.byte .*\n)+';s=re.sub(pat,re.search(pat,(d/'trail.asm').read_text(),re.M)[0],s,flags=re.M)
s=s.replace('3.   v0.9.9d7','3.  v0.9.9d29');Path('trail.asm').write_text(s)
h=(d/'hunt.asm').read_text(); a=h.index('LDX #0\nLDA place\nCMP #6');b=h.index('LDX #15\nhbearcopy:',a)
h=h[:a]+''' ; Regional font is loaded directly by the resident cartridge loader.
LDA place
CMP #6
BCC.S hfontready
'''.lstrip()+h[b:];h=h.replace('''; Ensure the second encounter includes big game if none seen yet.
CPX #1
BNE.S hspawnrandom
LDA hbigseen
BEQ.S hnewbig
''','',1)
h += '\n'+(d/'small_dead_tables.asm').read_text();Path('hunt.asm').write_text(h)
shutil.copyfile(d/'region_fonts.bin','region_fonts.bin');shutil.copyfile('hunt.bin','legacy_hunt.bin')
# Pack new overlay at contiguous extension sectors; preserve legacy staging sectors byte-for-byte.
p=Path('build_hunt.py');p.write_text(p.read_text().replace('25*128','29*128'))
p=Path('pack_disk.py');p.write_text(p.read_text().replace('(root/"hunt.bin")','(root/"legacy_hunt.bin")'))
p=Path('pack_cart.py');t=p.read_text().replace('v099d7','v099d29');t=t.replace('# Reserved flash journal:', '''# Contiguous hunting module and two 1 KB region fonts; no resident RAM overwritten.
for sector,name,n in [(1802,'hunt.bin',29*128),(1831,'region_fonts.bin',16*128)]:
    blob=(root/name).read_bytes();assert len(blob)==n
    offset=8192+(sector-1)*128
    assert raw[offset:offset+n]==bytes([255])*n
    raw[offset:offset+n]=blob
# Reserved flash journal:''');p.write_text(t)
# Confirm all original labels except labels inside the replaced load code are unchanged.
build.origin=0x0b00;build.lines=s.splitlines();build.labels={};build.run(False);build.run(True)
changes=[(k,v,build.labels.get(k)) for k,v in orig.items() if build.labels.get(k)!=v];assert not changes,changes
print('All original resident labels unchanged')
