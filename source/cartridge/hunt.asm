; On-demand module at $8000, only called with display blanked.
; Scratch: $9400 background, $9000 font, $9800/$9C00 double buffers, $A000 DL.
hstart:
LDA $0230
STA oldlistlo
LDA $0231
STA oldlisthi
LDA $02F4
STA oldfont
LDA $02C4
STA oldpf0
LDA $02C6
STA oldpf2
LDA $02C7
STA oldpf3
LDA $0200
STA olddlilo
LDA $0201
STA olddlihi
; Regional font is loaded directly by the resident cartridge loader.
LDA place
CMP #6
BCC.S hfontready
LDX #15
hbearcopy:
LDA hbearmap,X
STA hspritemap+144,X
LDA hbearmap+16,X
STA hspritemap+208,X
LDA hbearmap+32,X
STA hspritemap+240,X
LDA hbearmap+48,X
STA hspritemap,X
DEX
BPL.S hbearcopy
hfontready:
; Bullet has its own glyph, outside the HUD alphabet.
LDX #7
LDA #0
hbulletfont:
STA $9000+HBULLETCHAR*8,X
STA $9000+127*8,X
DEX
BPL.S hbulletfont
LDA #$28
STA $9000+HBULLETCHAR*8+3
STA $9000+HBULLETCHAR*8+4
LDA #0
LDX #0
hclearbg:
STA $9400,X
STA $9500,X
STA $9600,X
STA $9700,X
STA $9800,X
STA $9900,X
STA $9A00,X
STA $9B00,X
INX
BNE.S hclearbg
; Randomize tree and brush placement each hunt. Background tiles block bullets.
LDX #7
hterrnd:
JSR rng
AND #7
CLC
ADC hterrainbase,X
STA htreex,X
DEX
BPL.S hterrnd
LDA #$94
STA hpage
LDX #0
hterrain:
LDA htreex,X
STA hx
LDA htreey,X
STA hy
LDA htreecode,X
STA hcode
STX hindex
CMP #192
BCS.S hterrainnormal
LDA place
CMP #6
BCS.S hterrainmount
LDA hcode
BEQ.S hterrainpclump
LDA #<hpspecial
LDX #>hpspecial
JMP hterraincustom
hterrainpclump:
LDA #<hpclump
LDX #>hpclump
JMP hterraincustom
hterrainmount:
LDA hcode
BEQ.S hterrainmclump
LDA #<hmspecial
LDX #>hmspecial
JMP hterraincustom
hterrainmclump:
LDA #<hmclump
LDX #>hmclump
hterraincustom:
JSR hdrawcustom
JMP hterrainnext
hterrainnormal:
JSR hdraw
hterrainnext:
LDX hindex
INX
CPX #8
BCC.S hterrain
; Initial actor positions and directions.
LDA #18
STA hpx
LDA #12
STA hpy
LDA #1
STA hdirx
LDA #7
STA hdircode
LDA #0
STA hdiry
STA hbullet
STA hheld
STA hflash
STA hphase
STA hwalking
STA hwalkphase
STA hmeat
STA hmeat+1
STA hkill
STA hdead
STA hbigseen
STA txtmargin
STA txtinverse
LDA #30
STA htime
; OS RTC ticks at the video refresh rate. Independent of render speed.
LDA #8
STA hdelay
LDA #60
STA hhz
LDA $D014
AND #$0E
BNE.S hregionok
DEC hdelay
LDA #50
STA hhz
hregionok:
; Stagger initial encounters. All slots can respawn after leaving or being shot.
LDA #18
STA hspawn
LDA #90
STA hspawn+1
LDA #162
STA hspawn+2
hinitanimals:
LDX #2
hinitanimals_loop:
LDA #255
STA hax,X
LDA #1
STA hadir,X
DEX
BPL.S hinitanimals_loop
LDA #255
STA CH
; Display list: 20 ANTIC 4 rows, four ANTIC 2 rows. DLI switches HUD to OS ROM font.
LDX #0
hdlc:
LDA hdl,X
STA $A000,X
INX
CPX #hdl_end-hdl
BCC.S hdlc
LDA #$9C
STA hpage
JSR hrender
JSR hflip
LDA #$98
STA hpage
LDA #<hhuddli
STA $0200
LDA #>hhuddli
STA $0201
LDA #$C0
STA $D40E
LDA #$90
STA $02F4
LDA #$C8
STA $02C4
LDA #$0E
STA $02C5
LDA #0
STA $02C6
STA $02C8
LDA #$28
STA $02C7
LDA #0
STA $0230
LDA #$A0
STA $0231
LDA #1
STA sceneactive
LDA #$22
STA $022F
LDA RTC
STA htick
STA hsecclock
hloop:
; Elapsed time measured by the OS VBI clock, including render time.
LDA RTC
SEC
SBC hsecclock
CMP hhz
BCC.S hclockwait
LDA hsecclock
CLC
ADC hhz
STA hsecclock
DEC htime
BEQ hfinish
JMP hloop
hclockwait:
LDA RTC
SEC
SBC htick
CMP hdelay
BCC.S hloop
LDA RTC
STA htick
LDA CH
CMP #28
BEQ hfinish
LDA #0
STA hfire
STA hwalking
LDA CH
CMP #33
BNE.S hnotspace
LDA #1
STA hfire
hnotspace:
LDA #255
STA CH
LDA $D010
AND #1
BNE.S hnobutton
LDA #1
STA hfire
hnobutton:
LDA $0278
AND #15
TAX
LDA hdx,X
STA hmx
LDA hdy,X
STA hmy
LDA hmx
ORA hmy
BEQ.S hnoaim
STX hdircode
LDA hmx
STA hdirx
LDA hmy
STA hdiry
LDA hfire
BNE.S hnoaim
JSR hmove
hnoaim:
JSR hanimals
; One shot per press, only one projectile on screen at a time.
LDA hfire
BNE.S htrigger
LDA #0
STA hheld
JMP hbulletmove
htrigger:
LDA hheld
BNE.S hbulletmove
LDA #1
STA hheld
LDA hbullet
BNE.S hbulletmove
LDA ammo
ORA ammo+1
BEQ.S hbulletmove
SEC
LDA ammo
SBC #1
STA ammo
LDA ammo+1
SBC #0
STA ammo+1
LDX hdircode
LDA hpx
ASL A
ASL A
CLC
ADC hshotxoff,X
STA hbx
LDA hpy
ASL A
ASL A
ASL A
CLC
ADC hshotyoff,X
STA hby
LDA hdirx
STA hbdx
LDA hdiry
STA hbdy
hshoot:
LDA #1
STA hbullet
LDA #$44
STA $D200
LDA #$8A
STA $D201
LDA #2
STA hflash
hbulletmove:
LDA hbullet
BEQ.S hafterbullet
JSR hbulletstep
hafterbullet:
LDA hflash
BEQ.S hsounddone
DEC hflash
BNE.S hsounddone
LDA #0
STA $D201
hsounddone:
INC hphase
JSR hrender
; Swap only after clock changes (vertical blank). No visible full-screen erase.
LDA RTC
STA hswapclock
hswapwait:
LDA RTC
CMP hswapclock
BEQ.S hswapwait
JSR hflip
LDA hpage
EOR #4
STA hpage
JMP hloop
hfinish:
LDA #0
STA $D201
STA hbullet
 ; Compute actual free capacity BEFORE adding meat (16-bit subtract).
LDA hmeat+1
BNE.S hcap
LDA hmeat
CMP #101
BCC.S hcarry
hcap:
LDA #100
hcarry:
STA hcarrylb
SEC
LDA #208
SBC food
STA hmx
LDA #7
SBC food+1
BCC.S hfull
BNE.S haddfood
LDA hmx
CMP hcarrylb
BCS.S haddfood
STA hcarrylb
JMP haddfood
hfull:
LDA #0
STA hcarrylb
haddfood:
LDA hcarrylb
CLC
ADC food
STA food
LDA food+1
ADC #0
STA food+1
hfoodok:
; Reuse current picture, replace HUD with results in hidden buffer.
JSR hrender
JSR hhudclear
LDA #<hresult
LDX #>hresult
JSR print
LDA hmeat
LDX hmeat+1
JSR number
LDA #<hresultlb
LDX #>hresultlb
JSR print
LDA hmeat+1
BNE.S hcarrywarn
LDA hmeat
CMP #101
BCC.S hresultadd
hcarrywarn:
LDA #<hlimit1
LDX #>hlimit1
JSR print
hresultadd:
LDA #<hresult2
LDX #>hresult2
JSR print
LDA hcarrylb
LDX #0
JSR number
LDA #<hresult3
LDX #>hresult3
JSR print
hresultdone:
LDA RTC
STA hswapclock
hresultwait:
LDA RTC
CMP hswapclock
BEQ.S hresultwait
JSR hflip
JSR key
LDA #$40
STA $D40E
RTS
; Switch hardware font for HUD only; OS VBI restores shadow CHBASE=$90.
hhuddli:
PHA
LDA #$E0
STA $D40A
STA $D409
PLA
RTI
; hmove checks the enlarged 4x4 footprint against static terrain.
hmove:
CLC
LDA hpx
ADC hmx
CMP #37
BCS hmend
STA hx
CLC
LDA hpy
ADC hmy
CMP #17
BCS hmend
STA hy
JSR hbgptr
LDX hdircode
LDA hdirart,X
SEC
SBC #192
ASL A
ASL A
CLC
ADC #<hspritemap
STA hmovemap+1
LDA #>hspritemap
ADC #0
STA hmovemap+2
LDX #15
hmcheck:
LDY hcell,X
LDA (PTR),Y
BEQ.S hmnext
JSR hglyphptr
hmovemap:
LDA hspritemap,X
BEQ.S hmnext
AND #127
PHA
ASL A
ASL A
ASL A
STA hmoveglyph+1
PLA
LSR A
LSR A
LSR A
LSR A
LSR A
CLC
ADC #$90
STA hmoveglyph+2
LDY #7
hmrow:
; Collapse both colour planes to one occupancy bit per pixel.
LDA hpointread+1
STA hmoveterrain+1
LDA hpointread+2
STA hmoveterrain+2
hmoveterrain:
LDA $9000,Y
STA hmovetmp
LSR A
ORA hmovetmp
AND #$55
STA hmovetmp
hmoveglyph:
LDA $9000,Y
STA hmoveink
LSR A
ORA hmoveink
AND hmovetmp
BNE.S hmend
DEY
BPL.S hmrow
hmnext:
DEX
BPL.S hmcheck
LDA hx
STA hpx
LDA hy
STA hpy
LDA #1
STA hwalking
LDA hwalkphase
EOR #9
STA hwalkphase
hmend:
RTS
hmovetmp:
.byte 0
hmoveink:
.byte 0
hanimals:
; Reuse each actor slot for fresh sightings after a randomized delay.
LDX #2
hanext:
LDA hdead
BEQ.S hcheckspawn
CPX hkill
BNE.S hcheckspawn
DEC hdead
BNE.S haskip
JSR hreschedule
JMP haskip
hcheckspawn:
LDA hax,X
CMP #255
BNE.S hamoving
LDA hspawn,X
BEQ.S haskip
DEC hspawn,X
BNE.S haskip
JSR hspawnanimal
JMP haskip
hamoving:
LDA hphase
AND hamask,X
BNE.S haskip
JSR rng
AND #15
BNE.S hdirkeep
LDA hadir,X
EOR #254
STA hadir,X
hdirkeep:
LDA hadir,X
CMP #255
BEQ.S hmoveleft
LDA hax,X
CMP #36
BCS.S hdespawn
INC hax,X
JMP haskip
hmoveleft:
LDA hax,X
BEQ.S hdespawn
DEC hax,X
JMP haskip
hdespawn:
JSR hreschedule
haskip:
DEX
BPL.S hanext
RTS
hreschedule:
LDA #255
STA hax,X
JSR rng
AND #63
CLC
ADC #112
STA hspawn,X
RTS
hspawnanimal:
hspawnrandom:
; Normal rolls: 62.5% rabbit, 25% deer, 12.5% big game.
JSR rng
AND #7
CMP #5
BCC.S hnewrabbit
CMP #7
BEQ.S hnewbig
LDA #220
STA hacodes,X
LDA #248
STA hleftcodes,X
LDA #60
BNE.S hnewweight
hnewrabbit:
LDA #212
STA hacodes,X
STA hleftcodes,X
LDA #20
BNE.S hnewweight
hnewbig:
INC hbigseen
LDA #228
STA hacodes,X
LDA #252
STA hleftcodes,X
LDA #200
hnewweight:
STA hweights,X
JSR rng
AND #1
BEQ.S hspawnright
LDA #36
STA hax,X
LDA #255
STA hadir,X
RTS
hspawnright:
LDA #0
STA hax,X
LDA #1
STA hadir,X
RTS
hbulletstep:
LDA #8
STA hsteps
hmicro:
; Check every scanline; advance one colour clock on alternate substeps.
LDA hsteps
AND #1
BNE.S hmicrosamex
CLC
LDA hbx
ADC hbdx
CMP #160
BCS hmiss
STA hbx
hmicrosamex:
LDA hbx
AND #3
TAX
LDA hpixelmask,X
STA hmask
LDA hbx
LSR A
LSR A
STA hx
CLC
LDA hby
ADC hbdy
CMP #160
BCS hmiss
STA hby
AND #7
STA hscan
LDA hby
LSR A
LSR A
LSR A
STA hy
JSR hbgptr
LDY #0
LDA (PTR),Y
STA hterraincode
JSR hpoint
BNE hmiss
LDA hterraincode
BNE hnextmicro
LDX #2
hcheck:
LDA hax,X
CMP #255
BEQ hchecknext
LDA hdead
BEQ.S hchecklive
CPX hkill
BEQ hchecknext
hchecklive:
SEC
LDA hy
SBC hay,X
CMP #4
BCS hchecknext
ASL A
ASL A
STA htile
SEC
LDA hx
SBC hax,X
CMP #4
BCS hchecknext
CLC
ADC htile
STA htile
STX htarget
LDA hadir,X
BMI.S hhitfacingleft
LDA hacodes,X
JMP hhitfacing
hhitfacingleft:
LDA hleftcodes,X
hhitfacing:
STA hhitcode
; Use the live animation frame for the collision test.
LDA hax,X
AND #1
BEQ.S hhitbase
LDA htile
CMP #12
BCC.S hhitbase
SEC
SBC #12
CLC
ADC hhitcode
SEC
SBC #192
TAX
LDA place
CMP #6
BCS.S hhitmountgait
LDA huntgaitplains,X
JMP hhitpixel
hhitmountgait:
LDA huntgaitmount,X
JMP hhitpixel
hhitbase:
LDA hhitcode
SEC
SBC #192
ASL A
ASL A
CLC
ADC htile
TAX
LDA hspritemap,X
hhitpixel:
JSR hpoint
LDX htarget
CMP #0
BEQ hchecknext
CLC
LDA hmeat
ADC hweights,X
STA hmeat
LDA hmeat+1
ADC #0
STA hmeat+1
LDA hdead
BEQ.S hmarkkill
TXA
PHA
LDX hkill
JSR hreschedule
PLA
TAX
hmarkkill:
TXA
STA hkill
LDA #8
STA hdead
hhit:
LDA #$25
STA $D200
LDA #$AA
STA $D201
LDA #3
STA hflash
JMP hmiss
hchecknext:
DEX
BPL hcheck
hnextmicro:
DEC hsteps
BNE hmicro
RTS
; A=character, hscan=row, hmask=two-bit pixel mask. Actual glyph occupancy.
hpoint:
AND #127
BEQ.S hpointzero
JSR hglyphptr
LDY hscan
hpointread:
LDA $9000,Y
AND hmask
RTS
hpointzero:
LDA #0
RTS
; Set source glyph address (also used by projectile compositing).
hglyphptr:
AND #127
PHA
ASL A
ASL A
ASL A
STA hpointread+1
STA hbulletread+1
PLA
LSR A
LSR A
LSR A
LSR A
LSR A
CLC
ADC #$90
STA hpointread+2
STA hbulletread+2
RTS
hmiss:
LDA #0
STA hbullet
RTS
; Render into hidden 1KB buffer, preserving background and normal-font HUD.
hrender:
; Self-modifying destination page addresses (RAM module).
LDA hpage
STA hc0+2
CLC
ADC #1
STA hc1+2
ADC #1
STA hc2+2
ADC #1
STA hc3+2
LDX #0
hcopy:
LDA $9400,X
hc0:
STA $9800,X
LDA $9500,X
hc1:
STA $9900,X
LDA $9600,X
hc2:
STA $9A00,X
LDA $9700,X
hc3:
STA $9B00,X
INX
BNE.S hcopy
LDX #0
hranimals:
STX hindex
LDA hax,X
CMP #255
BEQ hnextanimal
STA hx
LDA hay,X
STA hy
LDA hacodes,X
STA hcode
LDA hdead
BEQ.S hnormalanimal
CPX hkill
BNE.S hnormalanimal
LDA hacodes,X
CMP #212
BEQ.S hdeadrabbitdraw
CMP #220
BNE.S hdeadbigdraw
LDA hadir,X
BMI.S hdeerleftdraw
LDA #<hdeerdeadmap
LDX #>hdeerdeadmap
JMP hsmalldraw
hdeerleftdraw:
LDA #<hdeerdeadleftmap
LDX #>hdeerdeadleftmap
JMP hsmalldraw
hdeadrabbitdraw:
LDA #<hdeadrabbitmap
LDX #>hdeadrabbitmap
hsmalldraw:
JSR hdrawcustom
JMP hnextanimal
hdeadbigdraw:
LDA #244
STA hcode
JMP haeven
hnormalanimal:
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
BEQ hnextanimal
hgaitlive:
LDA hax,X
AND #1
BEQ hnextanimal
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
hnextanimal:
LDX hindex
INX
CPX #3
BCC hranimals
JSR hrestoreterrain
LDA hpx
STA hx
LDA hpy
STA hy
LDX hdircode
LDA hdirart,X
STA hcode
JSR hdraw
JSR hwalkdraw
LDA hbullet
BEQ.S hdrawhud
JSR hdrawbullet
hdrawhud:
LDA #1
STA sceneactive
JSR hhudclear
LDA #<hhud1
LDX #>hhud1
JSR print
LDA ammo
LDX ammo+1
JSR number
LDA #<hhud2
LDX #>hhud2
JSR print
LDA hmeat
LDX hmeat+1
JSR number
LDA #<hhud3
LDX #>hhud3
JSR print
LDA htime
LDX #0
JSR number
LDA #<hhud4
LDX #>hhud4
JSR print
RTS
hrestoreterrain:
LDA hpage
STA hrt0+2
CLC
ADC #1
STA hrt1+2
ADC #1
STA hrt2+2
ADC #1
STA hrt3+2
LDX #0
hrtloop:
LDA $9400,X
BEQ.S hrt01
hrt0:
STA $9800,X
hrt01:
LDA $9500,X
BEQ.S hrt12
hrt1:
STA $9900,X
hrt12:
LDA $9600,X
BEQ.S hrt23
hrt2:
STA $9A00,X
hrt23:
LDA $9700,X
BEQ.S hrtnext
hrt3:
STA $9B00,X
hrtnext:
INX
BNE.S hrtloop
RTS
hterraincode:
.byte 0
hhudclear:
LDA #$20
STA @TXT
LDA hpage
CLC
ADC #3
STA @TXT+1
LDY #0
LDA #0
hhudwipe:
STA (TXT),Y
INY
CPY #160
BCC.S hhudwipe
STA txtcol
STA txtmargin
STA txtinverse
RTS
hflip:
LDA hpage
STA $A005
CLC
ADC #3
STA $A01B
RTS
hbgptr:
LDA #$94
JMP hptrbase
hptr:
LDA hpage
hptrbase:
LDX hy
CLC
ADC hrowhi,X
STA @PTR+1
LDA hrowlo,X
CLC
ADC hx
STA @PTR
BCC.S hptrdone
INC @PTR+1
hptrdone:
RTS
hdrawbullet:
LDA hbx
LSR A
LSR A
STA hx
LDA hby
LSR A
LSR A
LSR A
STA hy
JSR hptr
LDY #0
LDA (PTR),Y
STA hbulletscreen
JSR hglyphptr
LDA hpage
CMP #$98
BEQ.S hbulletpage0
LDA #127
BNE.S hbulletpage1
hbulletpage0:
LDA #126
hbulletpage1:
STA hbulletglyph
ASL A
ASL A
ASL A
STA hbulletwrite+1
STA hbulletpaint+1
STA hbulletput+1
LDY #7
hbulletcopy:
hbulletread:
LDA $9000,Y
hbulletwrite:
STA $9300,Y
DEY
BPL.S hbulletcopy
LDA hbx
AND #3
TAX
LDA hby
AND #7
TAY
hbulletpaint:
LDA $9300,Y
AND hclearmask,X
ORA hwhitepixel,X
hbulletput:
STA $9300,Y
LDY #0
LDA hbulletscreen
AND #128
ORA hbulletglyph
STA (PTR),Y
RTS
hpixelmask:
.byte 192,48,12,3
hclearmask:
.byte 63,207,243,252
hwhitepixel:
.byte 128,32,8,2
hsteps:
.byte 0
hmask:
.byte 0
hscan:
.byte 0
htile:
.byte 0
htarget:
.byte 0
hhitcode:
.byte 0
hbulletscreen:
.byte 0
hbulletglyph:
.byte 0
hdrawcustom:
STA hdrawmap+1
STX hdrawmap+2
JSR hptr
LDX #0
JMP hdrawloop
hdraw:
JSR hptr
LDA hcode
SEC
SBC #192
ASL A
ASL A
CLC
ADC #<hspritemap
STA hdrawmap+1
LDA #>hspritemap
ADC #0
STA hdrawmap+2
LDX #0
hdrawloop:
LDY hcell,X
hdrawmap:
LDA hspritemap,X
BEQ.S hdrawskip
STA (PTR),Y
hdrawskip:
INX
CPX #16
BCC.S hdrawloop
RTS
hwalkdraw:
LDA hwalking
BEQ hwalkdone
LDX hdircode
LDA hwalkoffset,X
CLC
ADC hwalkphase
TAX
LDA hwalkdata,X
STA hwalkcell
INX
TXA
PHA
JSR hbgptr
LDY hwalkcell
LDA (PTR),Y
TAY
PLA
TAX
CPY #0
BNE.S hwalkdone
LDA hpage
CMP #$98
BNE.S hwalkpage1
LDA #11
STA hwalkglyph
LDA #$58
STA hwalkput+1
LDA #$90
BNE.S hwalkdest
hwalkpage1:
LDA #125
STA hwalkglyph
LDA #$E8
STA hwalkput+1
LDA #$93
hwalkdest:
STA hwalkput+2
LDY #0
hwalkcopy:
LDA hwalkdata,X
hwalkput:
STA $9058,Y
INX
INY
CPY #8
BCC.S hwalkcopy
JSR hptr
LDY hwalkcell
LDA hwalkglyph
STA (PTR),Y
hwalkdone:
RTS
hwalking:
.byte 0
hwalkphase:
.byte 0
hwalkcell:
.byte 0
hwalkglyph:
.byte 0
hwalkoffset:
.byte 0,0,0,0,0,0,18,36,0,54,72,90,0,108,126,0
hwalkdata:
.byte 121,128,128,160,32,8,8,40,0
.byte 121,128,128,128,160,32,32,160,32
.byte 121,10,10,42,34,34,34,162,2
.byte 121,10,10,10,40,34,34,42,160
.byte 121,160,160,168,136,130,130,130,162
.byte 121,160,160,160,40,136,136,136,160
.byte 122,10,10,168,136,136,136,138,128
.byte 122,10,10,160,40,136,136,168,10
.byte 121,2,2,2,8,8,8,40,0
.byte 122,128,128,128,32,32,32,40,0
.byte 122,10,10,42,34,130,130,130,138
.byte 122,10,10,10,40,34,34,34,10
.byte 122,160,40,136,136,128,128,160,8
.byte 122,160,40,136,136,8,8,138,160
.byte 121,42,42,42,34,34,32,162,2
.byte 121,42,42,42,34,34,2,34,160
hcell:
.byte 0,1,2,3,40,41,42,43,80,81,82,83,120,121,122,123
hdl:
.byte $70,$70,$70,$44,0,$98
; 19 further mode-4 rows
.byte 4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,$84
.byte $42,$20,$9B,2,2,2,$41,0,$A0
hdl_end:
hhud1:
.text 'BULLETS: '
hhud2:
.text '  MEAT: '
hhud3:
.text ' LB  SEC: '
hhud4:
.text '\nMOVE: JOYSTICK   FIRE: AIM + TRIGGER\nSPACE: FIRE      ESC: END HUNT'
hresult:
.text 'HUNT OVER. MEAT SHOT: '
hresultlb:
.text ' LB'
hresult2:
.text '\nFOOD ADDED TO WAGON: '
hresult3:
.text ' LB\nPRESS SPACE OR RETURN TO CONTINUE'
hlimit1:
.text '\nYOU CAN ONLY CARRY 100 LB'
hrowlo:
.byte 0,40,80,120,160,200,240,24,64,104,144,184,224,8,48,88,128,168,208,248
hrowhi:
.byte 0,0,0,0,0,0,0,1,1,1,1,1,1,2,2,2,2,2,2,2
htreex:
.byte 3,15,28,7,30,3,15,30
hterrainbase:
.byte 0,13,26,0,28,0,13,26
htreey:
.byte 0,0,0,8,8,16,16,16
htreecode:
.byte 192,196,192,0,192,1,196,192
hpclump:
.byte 0,0,0,0,0,0,0,0,239,240,241,242,243,244,245,246
hpspecial:
.byte 0,0,0,0,0,0,0,0,247,248,249,122,251,252,0,0
hmclump:
.byte 0,0,0,0,0,0,0,0,226,227,228,229,230,231,232,233
hmspecial:
.byte 0,0,0,0,0,0,0,0,234,235,236,237,238,239,239,246
hay:
.byte 4,12,4
hamask:
.byte 1,1,3
hacodes:
.byte 220,220,228
hleftcodes:
.byte 248,248,252
hdirart:
.byte 200,200,200,200,200,216,204,208,200,232,240,236,200,224,200,200
hweights:
.byte 60,60,200
hshotxoff:
.byte 8,8,8,8,8,10,11,9,8,5,3,6,8,4,9,8
hshotyoff:
.byte 21,21,21,21,21,23,16,21,21,23,16,21,21,21,16,21
; STICK low nibble: 0=invalid, 5/6/9/10 diagonals, 7/11/13/14 cardinal.
hdx:
.byte 0,0,0,0,0,1,1,1,0,255,255,255,0,0,0,0
hdy:
.byte 0,0,0,0,0,1,255,0,0,1,255,0,0,1,255,0
hdircode:
.byte 0
hbigseen:
.byte 0
hdead:
.byte 0
hpage:
.byte 0
hx:
.byte 0
hy:
.byte 0
hcode:
.byte 0
hindex:
.byte 0
hpx:
.byte 0
hpy:
.byte 0
hdirx:
.byte 0
hdiry:
.byte 0
hmx:
.byte 0
hmy:
.byte 0
hbx:
.byte 0
hby:
.byte 0
hbdx:
.byte 0
hbdy:
.byte 0
hbullet:
.byte 0
hheld:
.byte 0
hfire:
.byte 0
hphase:
.byte 0
hflash:
.byte 0
htime:
.byte 0
hdelay:
.byte 0
htick:
.byte 0
hhz:
.byte 60
hsecclock:
.byte 0
hswapclock:
.byte 0
hmeat:
.word 0
hcarrylb:
.byte 0
hkill:
.byte 0
hspawn:
.fill 3
hax:
.fill 3
hadir:
.fill 3


; GENERATED SCALED TILES
hspritemap:
.byte 1,2,3,4,5,134,135,8,81,210,211,84,213,235,236,0
.byte 0,0,0,0,0,0,0,0,137,138,138,140,141,142,143,144
.byte 0,0,0,0,0,0,0,0,0,17,18,0,0,19,0,0
.byte 0,0,0,0,0,0,0,0,20,21,22,0,0,23,0,0
.byte 0,0,0,0,0,0,0,0,0,24,25,0,0,26,0,0
.byte 0,0,0,0,0,0,0,0,0,0,27,0,0,28,29,0
.byte 0,0,0,0,0,0,0,0,31,32,33,0,34,35,0,0
.byte 0,0,0,0,0,0,0,0,0,0,37,0,0,39,29,0
.byte 0,0,0,0,0,0,0,0,0,40,41,0,0,42,43,0
.byte 0,0,0,0,0,0,0,0,38,45,61,27,62,71,86,87
.byte 0,0,0,0,0,0,0,0,0,51,52,0,0,0,53,0
.byte 0,0,0,0,0,0,0,0,0,54,55,0,0,0,56,0
.byte 0,0,0,0,0,0,0,0,57,58,59,0,0,31,60,0
.byte 0,0,0,0,0,0,0,0,88,89,90,0,91,92,93,94
.byte 0,0,0,0,0,0,0,0,0,47,0,0,0,48,49,0
.byte 0,0,0,0,0,0,0,0,95,45,61,96,97,98,99,100
hbearmap:
.byte 0,0,0,0,0,0,0,0,38,45,71,0,81,82,83,84
.byte 0,0,0,0,0,0,0,0,61,62,45,0,63,64,65,66
.byte 0,0,0,0,0,0,0,0,0,71,45,89,90,91,92,93
.byte 1,2,3,0,4,5,6,7,8,112,113,114,117,247,248,121
HBULLETCHAR = 126

hdeadrabbitmap:
.byte 0,0,0,0,0,0,0,0,0,68,69,0,0,70,72,0
hdeerdeadmap:
.byte 0,0,0,0,0,0,0,0,0,73,74,0,0,75,76,0
hdeerdeadleftmap:
.byte 0,0,0,0,0,0,0,0,0,77,78,0,0,79,80,0
