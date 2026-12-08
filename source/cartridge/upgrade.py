from pathlib import Path
import re
p=Path('trail.asm');s=p.read_text()
def sub(a,b):
 global s
 assert a in s,a[:100];s=s.replace(a,b,1)
def block(a,b,new):
 global s
 i=s.index(a+'\n');j=s.index(b+'\n',i);s=s[:i]+new.rstrip()+'\n'+s[j:]
block('enhancedselect:','title:','''enhancedselect:
JSR clear
LDA #<textcoming
LDX #>textcoming
JSR print
JSR key
JMP editionmenu
textcoming:
.text '\\n          TEXT GAME\\n\\nThe text game is planned for a\\nfuture release.\\n\\nPress any key to return.' ''')
sub(".text '\\n          THE OREGON TRAIL\\n\\n          SELECT AN EDITION\\n\\n 1. Classic 1985\\n    Original-style presentation\\n    and automatic daily travel.\\n\\n 2. Atari Enhanced\\n    Atari dashboard and turn-based\\n    travel. More enhancements ahead.\\n\\nChoose 1 or 2.'", ".text '\\n          THE OREGON TRAIL\\n\\n          SELECT GAME MODE\\n\\n 1. Graphical Game\\n    Full illustrated adventure.\\n\\n 2. Text Game\\n    Coming in a future release.\\n\\nChoose 1 or 2.'")
s=s.replace('5. Select edition','5. Select game mode').replace(".text '       CLASSIC 1985\\n'",".text '       GRAPHICAL GAME\\n'")
# Welcome and summary use the same graphic layout, with no merchandise icon.
sub('STA mattguided\nJSR clear\nJSR mattheading','STA mattguided\nJSR clear\nJSR mattsummarydisplay')
sub('mattsummary:\nJSR mattfontoff\nJSR clear\nJSR mattheading','mattsummary:\nJSR mattfontoff\nJSR clear\nJSR mattsummarydisplay')
block('mattedit:','matteditad:','''mattedit:
JSR mattfontoff
JSR clear
LDA #0
STA mattsummarymode
JSR mattvisualstart
JSR mattheading
LDA #5
LDX #8
JSR mattpos''')
sub('LDA #<mstr21\nLDX #>mstr21','LDA #20\nLDX #8\nJSR mattpos\nLDA #<mstr21\nLDX #>mstr21')
sub('mattconfirm:\nLDA #<mstr22','mattconfirm:\nLDA #21\nLDX #8\nJSR mattpos\nLDA #<mstr22')
sub('mattcommit:\nJSR matttotal','mattcommit:\nJSR mattfontoff\nJSR matttotal')
block('mattheading:','mattcash:','''mattsummarydisplay:
LDA #1
STA mattsummarymode
JSR mattvisualstart
JSR mattheading
LDA #4
LDX #8
JMP mattpos
mattheading:
LDA #1
LDX #10
JSR mattpos
LDA place
BNE mattforthead
LDA #<matthead1
LDX #>matthead1
JSR print
LDA #2
LDX #9
JSR mattpos
LDA #<matthead2
LDX #>matthead2
JMP print
mattforthead:
LDA #<mattforttitle
LDX #>mattforttitle
JSR print
LDA #2
LDX #10
JSR mattpos
LDX place
LDA placelo,X
PHA
LDA placehi,X
TAX
PLA
JMP print
mattforttitle:
.text 'TRAIL SUPPLY STORE' ''')
s=s.replace('WE WILL CHOOSE OXEN, FOOD, CLOTHES,\\nAMMUNITION AND WAGON PARTS.','CHOOSE OXEN, FOOD, CLOTHES,\\nBULLETS AND WAGON PARTS.')
for a,b in [('1. OXEN (YOKE)        ','1. OXEN (YOKE)   '),('2. FOOD (LB)          ','2. FOOD (LB)     '),('3. CLOTHES (SETS)     ','3. CLOTHES       '),('4. AMMO (BOXES)       ','4. AMMO (BOXES)  '),('CHANGE AN ITEM (1-5), OR 6: ','CHANGE ITEM (1-5), OR 6: '),('YOU NEED OXEN TO PULL THE WAGON.','YOU NEED OXEN FOR YOUR WAGON.')]:s=s.replace(a,b)
# Store display initialization and state restoration. Header/footer high resolution,
# body is mode 4 with custom compact font and multicolour portrait.
block('mattfontoff:','mattcopyloop:','''mattfontoff:
LDA mattvisual
BEQ mattfontnormal
LDA #0
STA mattvisual
LDA #$40
STA $D40E
LDA olddlilo
STA $0200
LDA olddlihi
STA $0201
LDA oldlistlo
STA $0230
LDA oldlisthi
STA $0231
LDA oldpf0
STA $02C4
LDA mattoldpf1
STA $02C5
LDA oldpf2
STA $02C6
LDA oldpf3
STA $02C7
mattfontnormal:
LDA #$80
STA $02F4
RTS
mattvisualstart:
LDA #$40
STA $D40E
LDA $0230
STA oldlistlo
LDA $0231
STA oldlisthi
LDA $0200
STA olddlilo
LDA $0201
STA olddlihi
LDA $02C4
STA oldpf0
LDA $02C5
STA mattoldpf1
LDA $02C6
STA oldpf2
LDA $02C7
STA oldpf3
LDX #0
mattinitloop:
LDA $E000,X
STA $9800,X
LDA $E100,X
STA $9900,X
LDA $E200,X
STA $9A00,X
LDA $E300,X
STA $9B00,X
LDA mattbodyfont,X
STA $8400,X
STA $9400,X
LDA mattbodyfont+256,X
STA $8500,X
STA $9500,X
LDA #0
STA $8C00,X
STA $8D00,X
STA $8E00,X
STA $8F00,X
STA $8600,X
STA $8700,X
STA $9600,X
STA $9700,X
INX
BNE mattinitloop
LDX #0
mattupcopy1:
LDA mattupper,X
STA $8600,X
LDA mattlower,X
STA $9600,X
INX
BNE mattupcopy1
LDX #0
mattupcopy2:
LDA mattupper+256,X
STA $8700,X
INX
CPX #176
BCC mattupcopy2
LDX #0
mattlowcopy:
LDA mattlower+256,X
STA $9700,X
INX
CPX #80
BCC mattlowcopy
; green rules use glyph 127 in header font, no extra palette bands in art.
LDX #7
LDA #0
mattruleclear:
STA $9BF8,X
DEX
BPL mattruleclear
LDA #$55
STA $9BFA
STA $9BFB
LDX #8
mattrule:
LDA #127
STA $8C00,X
STA $8C78,X
INX
CPX #40
BCC mattrule
; upper portrait: nine rows of six mode-4 cells
LDA #<$8CC8
STA @PTR
LDA #>$8CC8
STA @PTR+1
LDX #0
mattuprow:
LDY #0
mattupcol:
LDA mattuppermap,X
STA (PTR),Y
INX
INY
CPY #6
BCC mattupcol
JSR nextrow
CPX #54
BCC mattuprow
LDA #<$8E30
STA @PTR
LDA #>$8E30
STA @PTR+1
LDX #0
mattlowrow:
LDY #0
mattlowcol:
LDA mattlowmap,X
STA (PTR),Y
INX
INY
CPY #6
BCC mattlowcol
JSR nextrow
CPX #42
BCC mattlowrow
LDA mattsummarymode
BNE mattcopydone
LDX mattidx
LDA mattitemmaplo,X
STA @SRC
LDA mattitemmaphi,X
STA @SRC+1
LDA #<($8C00+621)
STA @PTR
LDA #>($8C00+621)
STA @PTR+1
LDA #0
STA mattmapidx
LDX #5
mattitemrow:
LDY #0
mattitemcol:
TYA
PHA
LDY mattmapidx
LDA (SRC),Y
STA mattmapval
INC mattmapidx
PLA
TAY
LDA mattmapval
STA (PTR),Y
INY
CPY #12
BCC mattitemcol
JSR nextrow
DEX
BNE mattitemrow
LDX mattidx
LDA mattitemdatalo,X
STA @SRC
LDA mattitemdatahi,X
STA @SRC+1
LDA mattitemlenlo,X
STA mattcopylen
LDA mattitemlenhi,X
STA mattcopylen+1
LDA #<$9408
STA @PTR
LDA #>$9408
STA @PTR+1
LDY #0''')
block('mattcopydone:','mattpos:','''mattcopydone:
LDX #0
mattdlcopy:
LDA mattdl,X
STA $8800,X
INX
CPX #32
BCC mattdlcopy
LDA #$CA
STA $02C4
LDA #$0E
STA $02C5
LDA #$9A
STA $02C7
LDA #0
STA $02C6
STA $0230
LDA #$88
STA $0231
LDA #$98
STA $02F4
LDA #<mattdlitop
STA $0200
LDA #>mattdlitop
STA $0201
LDA #1
STA mattvisual
; Wait for OS VBI to apply new display list before enabling its DLIs.
LDA RTC
STA mattvbitick
mattvbiwait:
LDA RTC
CMP mattvbitick
BEQ mattvbiwait
LDA #$C0
STA $D40E
RTS
; All body colors remain constant; only the font bank changes halfway.
; Last scanline interrupt is synchronized before the next row.
mattdlitop:
PHA
STA $D40A
LDA #$84
STA $D409
LDA #$3A
STA $D016
LDA #$36
STA $D018
LDA #<mattdlimiddle
STA $0200
LDA #>mattdlimiddle
STA $0201
PLA
RTI
mattdlimiddle:
PHA
STA $D40A
LDA #$94
STA $D409
LDA #<mattdlibottom
STA $0200
LDA #>mattdlibottom
STA $0201
PLA
RTI
mattdlibottom:
PHA
STA $D40A
LDA #0
STA $D018
LDA #$98
STA $D409
LDA #$CA
STA $D016
LDA #<mattdlitop
STA $0200
LDA #>mattdlitop
STA $0201
PLA
RTI
mattdl:
.byte 0,0,80,68,0,140,2,2,4,130,4,4,4,4,4,4,4,4,132,4,4,4,4,4,4,132,2,2,2,65,0,136
mattsummarymode:
.byte 0
mattoldpf1:
.byte 0
mattvbitick:
.byte 0''')
# upper/body fonts remain low; merchandise data now in expanded high segment.
a=Path('store_art.inc').read_text();i=a.index('mattitemmap0:');block('mattupper:','crossmethod:',a[:i]+'\n; v0.4.4: slower right-to-left crossing with matching diagonal banks.');sub('landend:',a[i:]+'\nlandend:')
# All assets unchanged, shift sectors by 20 to accommodate enlarged high code segment.
sectors=[int(v) for v in Path('sectors.txt').read_text().split(',')];sectors=[v+20 for v in sectors]
Path('sectors.txt').write_text(','.join(map(str,sectors)))
s=re.sub(r'landsectorlo:\n.byte [^\n]+','landsectorlo:\n.byte '+','.join(str(v&255) for v in sectors),s)
s=re.sub(r'landsectorhi:\n.byte [^\n]+','landsectorhi:\n.byte '+','.join(str(v>>8) for v in sectors),s)
s=s.replace('PARTYSECTOR = 911','PARTYSECTOR = 931');p.write_text(s)
for f in ['boot.asm','cart_loader.asm']:
 p=Path(f);p.write_text(p.read_text().replace('LDA #24\nSTA $08F4','LDA #44\nSTA $08F4'))
for f in ['pack_disk.py','pack_cart.py','test.py','cart_test.py','prepare_art.py']:
 p=Path(f);t=p.read_text().replace('v065','v066').replace('24*128','44*128').replace('put(911,','put(931,').replace('sec=224','sec=244');p.write_text(t)
