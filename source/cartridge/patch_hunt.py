from pathlib import Path
p=Path('hunt.asm');s=p.read_text();s=s.split('; GENERATED TILES')[0]
s=s.replace('$8C00 background','$9400 background').replace('$8C00','$9400').replace('$8D00','$9500').replace('$8E00','$9600').replace('$8F00','$9700').replace('LDA #$8C','LDA #$94')
start=s.index('LDX #0\nhfontart:');end=s.index('LDA #0\nLDX #0\nhclearbg:',start)
s=s[:start]+'''LDA #<hfontcommon
LDX #>hfontcommon
JSR hloadfont
; Use a separate set of big-game glyphs in the mountains.
LDA place
CMP #6
BCC hplainfont
LDA #<hfontmountain
LDX #>hfontmountain
JSR hloadfont
LDX #15
hbearcopy:
LDA hbearmap,X
STA hspritemap+144,X
LDA hbearmap+16,X
STA hspritemap+208,X
LDA hbearmap+32,X
STA hspritemap+240,X
DEX
BPL.S hbearcopy
JMP hfontready
hplainfont:
LDA #<hfontplains
LDX #>hfontplains
JSR hloadfont
hfontready:
; Bullet has its own glyph, outside the HUD alphabet.
LDX #7
LDA #0
hbulletfont:
STA $9000+HBULLETCHAR*8,X
DEX
BPL.S hbulletfont
LDA #$28
STA $9000+HBULLETCHAR*8+3
STA $9000+HBULLETCHAR*8+4
''' + s[end:]
# eliminate duplicate region branch that did nothing; font selection above handles it.
a=s.index('; Determine regional big game');b=s.index('; slot 0 = deer immediately',a)
s=s[:a]+s[b:]
s=s.replace('LDA RTC\nAND #3\nBEQ hslot1rabbit','JSR rng\nAND #3\nBEQ hslot1rabbit').replace('LDA RTC\nAND #1\nBEQ hnobiggame','JSR rng\nAND #1\nBEQ hnobiggame').replace('hspawnanimal:\nLDA RTC','hspawnanimal:\nJSR rng')
a=s.index('LDA hmountain\nBEQ hslot2bison');b=s.index('hslot2done:',a)
s=s[:a]+'''LDA #228
STA hacodes+2
LDA #252
STA hleftcodes+2
LDA #200
STA hweights+2
'''+s[b:]
# All three slots get a single chance to appear; keep distinct lanes without tree overlap.
s=s.replace('LDA #1\nSTA hspawn','LDA #12\nSTA hspawn',1)
s=s.replace('LDA #85\nSTA hspawn+1','LDA #90\nSTA hspawn+1')
s=s.replace('LDA #150\nSTA hspawn+2','LDA #160\nSTA hspawn+2')
s=s.replace('LDA #14\nSTA hpy','LDA #12\nSTA hpy',1)
s=s.replace('LDA #63\nSTA (PTR),Y','LDA #HBULLETCHAR\nSTA (PTR),Y')
# Full 4x4 terrain collision; hcell offsets reused by hdraw.
a=s.index('JSR hbgptr\nLDY #0',s.index('hmove:'));b=s.index('LDA hx\nSTA hpx',a)
s=s[:a]+'''JSR hbgptr
LDX #15
hmcheck:
LDY hcell,X
LDA (PTR),Y
BNE.S hmend
DEX
BPL.S hmcheck
'''+s[b:]
# 16 unique scaled subtiles per object, same background and collision size.
a=s.index('hdraw:\n');b=s.index('hdl:\n',a)
s=s[:a]+'''hdraw:
JSR hptr
LDA hcode
SEC
SBC #192
ASL A
ASL A
STA hdrawmap+1
LDX #0
hdrawloop:
LDY hcell,X
hdrawmap:
LDA hspritemap,X
STA (PTR),Y
INX
CPX #16
BCC.S hdrawloop
RTS
hcell:
.byte 0,1,2,3,40,41,42,43,80,81,82,83,120,121,122,123
; Read 5-byte glyph records and double each scanline. A=source lo, X=source hi.
hloadfont:
STA @TXT
STX @TXT+1
hloadglyph:
LDY #0
LDA (TXT),Y
BEQ.S hloadend
STA @PTR
LDA #0
STA @PTR+1
ASL @PTR
ROL @PTR+1
ASL @PTR
ROL @PTR+1
ASL @PTR
ROL @PTR+1
LDA @PTR+1
CLC
ADC #$90
STA @PTR+1
LDX #0
hloadrow:
INY
LDA (TXT),Y
STY hfontrow
TXA
TAY
LDA hfontrow
; reload packed byte with source index, then duplicate into destination.
LDY hfontrow
LDA (TXT),Y
PHA
TXA
TAY
PLA
STA (PTR),Y
INY
STA (PTR),Y
INX
INX
LDY hfontrow
CPX #8
BCC.S hloadrow
CLC
LDA @TXT
ADC #5
STA @TXT
BCC.S hloadglyph
INC @TXT+1
JMP hloadglyph
hloadend:
RTS
hfontrow:
.byte 0
'''+s[b:]
# self-modifying base pointer uses both address bytes, not just low byte.
s=s.replace('STA hdrawmap+1\nLDX #0','CLC\nADC #<hspritemap\nSTA hdrawmap+1\nLDA #>hspritemap\nADC #0\nSTA hdrawmap+2\nLDX #0')
# assembler only supports absolute ASL/ROL (no zp); use absolute form.
s=s.replace('ASL @PTR','ASL PTR').replace('ROL @PTR+1','ROL PTR+1')
# eliminate unnecessary instructions from glyph copy.
s=s.replace('LDA (TXT),Y\nSTY hfontrow\nTXA\nTAY\nLDA hfontrow\n; reload packed byte with source index, then duplicate into destination.\nLDY hfontrow\nLDA (TXT),Y','STY hfontrow\nLDA (TXT),Y')
s=s.replace('htreex:\n.byte 3,15,28,7,20,32,10,24,0,0,0,0\nhtreey:\n.byte 1,1,1,7,7,7,13,13,0,0,0,0\nhtreecode:\n.byte 192,196,192,196,192,196,196,192,0,0,0,0\nhastart:\n.byte 0,0,0\nhay:\n.byte 2,8,13\nhamask:\n.byte 1,2,4','htreex:\n.byte 3,15,28,7,30,3,15,30\nhtreey:\n.byte 0,0,0,8,8,16,16,16\nhtreecode:\n.byte 192,196,192,196,192,196,196,192\nhay:\n.byte 4,12,4\nhamask:\n.byte 1,1,3')
s=s.replace('hmountain:\n.byte 0\n','')
# Ensure hdraw writes into hidden buffer and preserves zero background for empty subtile.
s+='\n; GENERATED SCALED TILES\n'+Path('hunt_scaled.inc').read_text();p.write_text(s)
