; Integrated Columbia River diagonal module. RAM overlay $8000-$97FF.
; $9000 font, $9400 immutable river, $9800/$9C00 display buffers, $A000 DL.
rstart:
; $8000 travel font has been overlaid. Use ROM text until resident restores it.
LDA #$E0
STA $02F4
STA $D409
JSR clear
LDA #<rmenu
LDX #>rmenu
JSR print
rchoice:
JSR key
CMP #49
BEQ.S rbegin
CMP #50
BEQ.S rroad
CMP #51
BNE.S rchoice
LDA #0
RTS
rroad:
LDA #1
RTS
rbegin:
JSR clear
LDA #<rinstructions
LDX #>rinstructions
JSR print
rstartkey:
JSR key
CMP #27
BEQ.S rstartcancel
CMP #32
BEQ.S rinit
CMP #13
BNE.S rstartkey
JMP rinit
rstartcancel:
LDA #0
RTS
rinit:
LDA $022F
STA landolddma
LDA #0
STA $022F
STA $D400
LDA #$40
STA $D40E
LDA $0230
STA oldlistlo
LDA $0231
STA oldlisthi
LDA $02F4
STA oldfont
LDA $02C4
STA oldpf0
LDA $02C5
STA landoldpf1
LDA $02C6
STA oldpf2
LDA $02C7
STA oldpf3
LDA $02C8
STA landoldbk
LDA $0200
STA olddlilo
LDA $0201
STA olddlihi
; Reserve unused player memory for the ROM text font plus two border glyphs.
LDX #0
rfontcopy:
LDA $E000,X
STA $1C00,X
LDA $E100,X
STA $1D00,X
LDA $E200,X
STA $1E00,X
LDA $E300,X
STA $1F00,X
INX
BNE.S rfontcopy
LDX #7
rfontborder:
LDA #$C0
STA $1FC0,X
LDA #$03
STA $1FC8,X
DEX
BPL.S rfontborder
LDX #0
rdlcopy:
LDA rdl,X
STA $A000,X
INX
CPX #rdlend-rdl
BCC.S rdlcopy
LDA #0
STA rprogress
STA rhits
STA rcool
STA rloss
STA rloss+1
STA rlanded
STA rsigncount
STA rmodal
STA rspawn
STA rnext
STA rsound
LDX #5
LDA #255
rinitrocks:
STA rrocky,X
DEX
BPL.S rinitrocks
LDA #9
STA ry
LDA #20
STA rlane
LDA #5
STA rdelay
LDA #20
STA rnormal
LDA $D014
AND #14
BNE.S rstandard
LDA #4
STA rdelay
LDA #17
STA rnormal
rstandard:
LDA #255
STA CH
LDA #1
STA sceneactive
LDA #$98
STA rpage
JSR rrender
JSR rflip
LDA #$9C
STA rpage
LDA #$90
STA $02F4
LDA #$86
STA $02C4
LDA #$0E
STA $02C5
LDA #$C8
STA $02C6
LDA #$36
STA $02C7
LDA #0
STA $02C8
STA $0230
LDA #$A0
STA $0231
LDA #<rdli
STA $0200
LDA #>rdli
STA $0201
LDA #$C0
STA $D40E
LDA #$22
STA $022F
JSR rresetclock
rloop:
LDA RTC
SEC
SBC rtick
CMP rdelay
BCC.S rloop
LDA RTC
STA rtick
JSR rcontrols
LDA rcool
BEQ.S rnotcool
DEC rcool
rnotcool:
LDA rsound
BEQ.S rsilent
DEC rsound
BNE.S rsilent
LDA #0
STA $D201
rsilent:
LDA RTC
SEC
SBC rscrolltick
CMP rinterval
BCC.S rnostep
LDA rscrolltick
CLC
ADC rinterval
STA rscrolltick
JSR rscroll
rnostep:
JSR rcollision
LDA rlanded
BNE rfinish
LDA alive
BEQ rfinish
LDA rprogress
CMP #180
BCS rmisslanding
JSR rrender
JSR rsyncflip
JMP rloop
rmisslanding:
LDA #2
STA rlanded
LDA #2
STA rcrashtype
JSR rcrash
JMP rfinish
rresetclock:
LDA RTC
STA rtick
STA rscrolltick
RTS
; Atari arrow codes in CH, masked to ignore SHIFT/CTRL. Joystick accepted too.
rcontrols:
LDA $0278
AND #15
STA rstick
LDA $D20F
AND #4
BNE.S rkeytap
LDA $D209
JMP rkeycode
rkeytap:
LDA CH
rkeycode:
AND #63
CMP #14
BEQ.S rkeyup
CMP #15
BEQ.S rkeydown
CMP #6
BEQ.S rkeyleft
CMP #7
BNE.S rkeydone
LDA rstick
AND #7
JMP rkeystore
rkeyup:
LDA rstick
AND #14
JMP rkeystore
rkeydown:
LDA rstick
AND #13
JMP rkeystore
rkeyleft:
LDA rstick
AND #11
rkeystore:
STA rstick
rkeydone:
LDA #255
STA CH
LDA rstick
AND #4
BNE.S rnoleft
LDA rlane
BEQ.S rnoleft
DEC rlane
rnoleft:
LDA rstick
AND #8
BNE.S rnoright
LDA rlane
CMP #28
BCS.S rnoright
INC rlane
rnoright:
LDA rnormal
STA rinterval
LDA rstick
AND #1
BNE.S rnoup
LDA rnormal
CLC
ADC #10
STA rinterval
LDA ry
CMP #7
BCC.S rnoup
DEC ry
rnoup:
LDA rstick
AND #2
BNE.S rnodown
LDA rnormal
SEC
SBC #8
STA rinterval
LDA ry
CMP #15
BCS.S rnodown
INC ry
rnodown:
; Keep raft entirely within visible screen.
JSR rplayerx
LDA rx
BMI.S rclampleft
CMP #37
BCC.S rcontrolend
DEC rlane
JMP rnodown
rclampleft:
INC rlane
JMP rnodown
rcontrolend:
RTS
rplayerx:
LDA #16
SEC
SBC ry
CLC
ADC rlane
STA rx
RTS
; River scrolls from lower-left towards upper-right. Each rock has lane + row.
rscroll:
INC rprogress
LDX #5
rrockmove:
LDA rrocky,X
CMP #255
BEQ.S rrocknext
DEC rrocky,X
rrocknext:
DEX
BPL.S rrockmove
LDA rprogress
CMP #164
BCS.S rsignupdate
LDA rspawn
BEQ.S rnewrock
DEC rspawn
JMP rsignupdate
rnewrock:
LDX rnext
LDA #21
STA rrocky,X
JSR rng
AND #15
CLC
ADC #7
STA rrocklane,X
JSR rng
AND #1
STA rrocktype,X
INX
CPX #6
BCC.S rslotok
LDX #0
rslotok:
STX rnext
JSR rng
AND #1
CLC
ADC #2
STA rspawn
rsignupdate:
LDA rprogress
CMP #160
BCS.S rthird
CMP #120
BCS.S rsecond
CMP #60
BCC.S rsignend
LDA #1
JMP rstoresign
rsecond:
LDA #2
JMP rstoresign
rthird:
LDA #3
rstoresign:
STA rsigncount
rsignend:
RTS
; Landing path enters near the end of the 180-mile journey.
rpathrow:
LDA #186
SEC
SBC rprogress
RTS
rcollision:
; A deliberate landing is allowed only at the path, after sign 3.
LDA rprogress
CMP #160
BCC.S rcheckbank
LDA rlane
CMP #25
BCC.S rcheckbank
JSR rpathrow
SEC
SBC ry
CLC
ADC #2
CMP #7
BCS.S rcheckbank
LDA #1
STA rlanded
RTS
rcheckbank:
LDA rcool
BNE rcollend
LDA rlane
CMP #1
BCC.S rbankhit
CMP #25
BCS.S rbankhit
LDX #5
rcheckrock:
LDA rrocky,X
CMP #255
BEQ.S rchecknext
SEC
SBC ry
CMP #3
BCS.S rchecknext
; Rock left minus raft left; overlap when -2..3.
LDA #16
SEC
SBC rrocky,X
CLC
ADC rrocklane,X
SEC
SBC rx
CLC
ADC #2
CMP #6
BCS.S rchecknext
LDA #255
STA rrocky,X
LDA #0
STA rcrashtype
JMP rcrash
rchecknext:
DEX
BPL.S rcheckrock
rcollend:
RTS
rbankhit:
LDA rlane
CMP #1
BCS.S rrightbank
LDA #3
JMP rbankset
rrightbank:
LDA #23
rbankset:
STA rlane
JSR rplayerx
LDA #1
STA rcrashtype
; Serious loss, clamped to inventory. One extra random category per accident.
rcrash:
INC rhits
LDA #12
STA rcool
LDA #$18
STA $D200
LDA #$8F
STA $D201
JSR rng
AND #31
CLC
ADC #40
LDX food+1
BNE.S rfoodok
CMP food
BCC.S rfoodok
LDA food
rfoodok:
STA rfoodlost
CLC
ADC rloss
STA rloss
LDA rloss+1
ADC #0
STA rloss+1
SEC
LDA food
SBC rfoodlost
STA food
LDA food+1
SBC #0
STA food+1
LDA #0
STA rextralost
JSR rng
AND #7
STA rextra
CMP #0
BEQ rexammo
CMP #1
BEQ rexox
CMP #2
BEQ rexclothes
CMP #3
BEQ rexwheel
CMP #4
BEQ rexaxle
CMP #5
BEQ rextongue
CMP #6
BNE.S rexnone
LDA alive
BEQ.S rexnone
rpersonroll:
JSR rng
AND #7
CMP #5
BCS.S rpersonroll
TAX
rfindalive:
LDA health,X
BNE.S rpersonhit
INX
CPX #5
BCC.S rfindalive
LDX #0
JMP rfindalive
rpersonhit:
LDA #0
STA health,X
DEC alive
STX rdeadperson
LDA #1
STA rextralost
JMP rreport
rexnone:
JMP rreport
rexammo:
JSR rng
AND #31
CLC
ADC #20
LDX ammo+1
BNE.S rammoenough
CMP ammo
BCC.S rammoenough
LDA ammo
rammoenough:
STA rextralost
SEC
LDA ammo
SBC rextralost
STA ammo
LDA ammo+1
SBC #0
STA ammo+1
JMP rreport
rexox:
LDA oxen
BEQ rexnone
DEC oxen
JMP rexone
rexclothes:
LDA clothes
BEQ rexnone
DEC clothes
JMP rexone
rexwheel:
LDA wheels
BEQ rexnone
DEC wheels
LDA spares
BEQ rexone
DEC spares
JMP rexone
rexaxle:
LDA axles
BEQ rexnone
DEC axles
LDA spares
BEQ rexone
DEC spares
JMP rexone
rextongue:
LDA tongues
BEQ rexnone
DEC tongues
LDA spares
BEQ rexone
DEC spares
JMP rexone
rexone:
LDA #1
STA rextralost
rreport:
JSR rrender
JSR rbox
LDX rcrashtype
LDA rcrashlo,X
PHA
LDA rcrashhi,X
TAX
PLA
JSR print
LDA #<rlosetext
LDX #>rlosetext
JSR print
LDA rfoodlost
LDX #0
JSR number
LDA #<rfoodtext
LDX #>rfoodtext
JSR print
LDA rextralost
BEQ.S rreportdone
LDX rextra
CPX #6
BNE.S rexnumber
LDX rdeadperson
LDA namelo,X
PHA
LDA namehi,X
TAX
PLA
JSR print
LDA #<rdrowned
LDX #>rdrowned
JSR print
JMP rreportdone
rexnumber:
LDA rextralost
LDX #0
JSR number
LDX rextra
LDA rexlo,X
PHA
LDA rexhi,X
TAX
PLA
JSR print
rreportdone:
LDA #<rcontinue
LDX #>rcontinue
JSR print
JSR rsyncflip
JSR rsmash
rreportkey:
JSR key
CMP #32
BEQ.S rreportreturn
CMP #13
BNE.S rreportkey
rreportreturn:
LDA #255
STA CH
JSR rresetclock
RTS
; Build frame in hidden buffer. Static river has smooth diagonal pixel edges.
rrender:
LDA #0
STA rmodal
LDA rpage
STA rcopy0+2
CLC
ADC #1
STA rcopy1+2
ADC #1
STA rcopy2+2
ADC #1
STA rcopy3+2
LDX #0
rcopyloop:
LDA $9400,X
rcopy0:
STA $9800,X
LDA $9500,X
rcopy1:
STA $9900,X
LDA $9600,X
rcopy2:
STA $9A00,X
LDA $9700,X
rcopy3:
STA $9B00,X
INX
BNE.S rcopyloop
; Foam scrolls in the same direction as rocks, but is not a hazard.
LDX #5
rfoamloop:
STX rindex
LDA rfoamy,X
SEC
SBC rprogress
AND #15
CLC
ADC #3
STA rdy
LDA #16
SEC
SBC rdy
CLC
ADC rfoamlane,X
CMP #39
BCS.S rfoamnext
STA rdx
TXA
AND #3
ASL A
CLC
ADC #<rfoamart
PHA
LDA #>rfoamart
ADC #0
TAX
PLA
LDY #2
JSR rsetart
LDA #1
JSR rdraw
rfoamnext:
LDX rindex
DEX
BPL.S rfoamloop
LDX #5
rdrawrocks:
STX rindex
LDA rrocky,X
CMP #255
BEQ.S rdrawnext
STA rdy
LDA #16
SEC
SBC rdy
CLC
ADC rrocklane,X
CMP #38
BCS.S rdrawnext
STA rdx
LDA rrocktype,X
BEQ.S rrounded
LDA #<rrockart+3
LDX #>rrockart+3
JMP rrockdraw
rrounded:
LDA #<rrockart
LDX #>rrockart
rrockdraw:
LDY #3
JSR rsetart
LDA #1
JSR rdraw
rdrawnext:
LDX rindex
DEX
BPL.S rdrawrocks
; Three signs, spaced along the same bank. Only one can be visible at once.
LDA rprogress
CMP #150
BCS.S rsign3
CMP #110
BCS.S rsign2
CMP #50
BCC.S rdrawpath
LDA #50
JMP rdrawsign
rsign2:
LDA #110
JMP rdrawsign
rsign3:
LDA #150
rdrawsign:
CLC
ADC #20
SEC
SBC rprogress
CMP #20
BCS.S rdrawpath
STA rdy
LDA #47
SEC
SBC rdy
CMP #38
BCS.S rdrawpath
STA rdx
LDA #<rsignart
LDX #>rsignart
LDY #3
JSR rsetart
LDA #3
JSR rdraw
rdrawpath:
LDA rprogress
CMP #160
BCC.S rdrawraft
JSR rpathrow
CMP #20
BCS.S rdrawraft
STA rdy
LDA #45
SEC
SBC rdy
CMP #37
BCS.S rdrawraft
STA rdx
LDA #<rpathart
LDX #>rpathart
LDY #4
JSR rsetart
LDA #3
JSR rdraw
rdrawraft:
JSR rplayerx
LDA rx
STA rdx
LDA ry
STA rdy
LDA #<rraftart
LDX #>rraftart
LDY #4
JSR rsetart
LDA #3
JSR rdraw
; HUD uses genuine high-resolution Atari ROM text, switched by DLI.
LDA #112
STA @TXT
LDA rpage
CLC
ADC #3
STA @TXT+1
LDA #0
STA txtmargin
STA txtcol
STA txtinverse
LDA #<rhud1
LDX #>rhud1
JSR print
LDA #180
SEC
SBC rprogress
LDX #0
JSR number
LDA #<rhud2
LDX #>rhud2
JSR print
LDA rsigncount
LDX #0
JSR number
LDA #<rhud3
LDX #>rhud3
JSR print
LDA rprogress
CMP #160
BCC.S rhudnormal
LDA #<rlandhud
LDX #>rlandhud
JMP print
rhudnormal:
LDA #<rcontrolhud
LDX #>rcontrolhud
JMP print
; Generic tile sprite drawing, rdx/rdy origin; all callers clip footprints.
rsetart:
STA rartread+1
STX rartread+2
STY rwidth
RTS
rdraw:
STA rheight
rdrawrow:
JSR rptr
LDY #0
rdrawcol:
rartread:
LDA $FFFF
STA (PTR),Y
INC rartread+1
BNE.S rdrawinc
INC rartread+2
rdrawinc:
INY
CPY rwidth
BCC.S rdrawcol
INC rdy
DEC rheight
BNE.S rdrawrow
RTS
rptr:
LDX rdy
LDA rrowlo,X
CLC
ADC rdx
STA @PTR
LDA rrowhi,X
ADC rpage
STA @PTR+1
RTS
; Modal inset, rows 5..14, columns 3..36. Custom white border tiles.
rbox:
LDA #1
STA rmodal
LDA #5
STA rdy
LDA #3
STA rdx
rboxrow:
LDA rdy
CMP #5
BEQ.S rboxgraphics
CMP #14
BEQ.S rboxgraphics
; Native ANTIC 2 text across this row; black outside the inset, thin white edges.
LDA #0
STA rdx
JSR rptr
LDY #39
LDA #0
rboxclear:
STA (PTR),Y
DEY
BPL.S rboxclear
LDY #3
LDA #120
STA (PTR),Y
LDY #36
LDA #121
STA (PTR),Y
LDA #3
STA rdx
JMP rboxnextrow
rboxgraphics:
JSR rptr
LDY #0
rboxcol:
LDA rdy
CMP #5
BEQ.S rboxtop
CMP #14
BEQ.S rboxbottom
LDA #0
CPY #0
BNE.S rboxright
LDA rborder+2
JMP rboxput
rboxright:
CPY #33
BNE.S rboxput
LDA rborder+3
JMP rboxput
rboxtop:
LDA rborder
CPY #0
BNE.S rtopright
LDA rborder+4
JMP rboxput
rtopright:
CPY #33
BNE.S rboxput
LDA rborder+5
JMP rboxput
rboxbottom:
LDA rborder+1
CPY #0
BNE.S rbottomright
LDA rborder+6
JMP rboxput
rbottomright:
CPY #33
BNE.S rboxput
LDA rborder+7
rboxput:
STA (PTR),Y
INY
CPY #34
BCC.S rboxcol
rboxnextrow:
INC rdy
LDA rdy
CMP #15
BCC rboxrow
LDA #240
STA @TXT
LDA rpage
STA @TXT+1
LDA #5
STA txtmargin
STA txtcol
LDA #0
STA txtinverse
RTS
rsyncflip:
LDA RTC
STA rswap
rswapwait:
LDA RTC
CMP rswap
BEQ.S rswapwait
JSR rflip
LDA rpage
EOR #4
STA rpage
RTS
rflip:
LDA rpage
STA $A005
; Row 5 optionally starts modal native text; row 13 restores graphics.
LDX #8
LDA #4
rresetrows:
STA $A00A,X
DEX
BPL.S rresetrows
LDA rmodal
BEQ.S rflipdone
LDA #$84
STA $A00A
LDX #6
LDA #2
rtextrows:
STA $A00B,X
DEX
BPL.S rtextrows
LDA #$82
STA $A012
rflipdone:
RTS
; DLI at row 5 / 13 (modal only) and row 21 (HUD). VCOUNT is half-lines.
; The OS VBI restores shadow graphics colours and font for the next frame.
rdli:
PHA
LDA $D40B
CMP #55
BCC.S rdlimodal
CMP #90
BCS.S rdlihud
LDA #0
STA $D40A
LDA #$90
STA $D409
LDA $02C6
STA $D018
PLA
RTI
rdlimodal:
LDA #$1C
JMP rdlitext
rdlihud:
LDA #$E0
rdlitext:
STA $D40A
STA $D409
LDA #0
STA $D018
PLA
RTI
; Short three-stage POKEY noise envelope, audible while the crash report is shown.
rsmash:
LDA #$12
STA $D200
LDA #$8F
STA $D201
JSR rnoisehold
LDA #$48
STA $D200
LDA #$87
STA $D201
JSR rnoisehold
LDA #$80
STA $D200
LDA #$83
STA $D201
JSR rnoisehold
LDA #0
STA $D201
RTS
rnoisehold:
LDA RTC
STA rswap
rnoisewait:
LDA RTC
SEC
SBC rswap
CMP #4
BCC.S rnoisewait
RTS
rfinish:
LDA #0
STA $D201
JSR rrender
JSR rbox
LDA rlanded
CMP #1
BEQ.S rsuccess
LDA #<rfailed
LDX #>rfailed
JMP rendtext
rsuccess:
LDA #<rarrive
LDX #>rarrive
rendtext:
JSR print
LDA #<rtotal
LDX #>rtotal
JSR print
LDA rloss
LDX rloss+1
JSR number
LDA #<rfoodtext
LDX #>rfoodtext
JSR print
LDA #<rcontinue
LDX #>rcontinue
JSR print
JSR rsyncflip
rfinishkey:
JSR key
CMP #32
BEQ.S rfinishexit
CMP #13
BNE.S rfinishkey
rfinishexit:
LDA #0
STA $022F
STA $D400
JSR sceneexit
LDA landoldpf1
STA $02C5
LDA landoldbk
STA $02C8
LDA landolddma
STA $022F
 ; Charge two days on a completed attempt, retain the real party and supplies.
LDA alive
BEQ.S rreturn
JSR daily
LDA alive
BEQ.S rreturn
JSR daily
LDA alive
BEQ.S rreturn
; A missed landing leaves the party at The Dalles with losses/time retained.
LDA rlanded
CMP #1
BNE.S rreturn
LDA #16
STA place
LDA #1
STA loc
LDA #0
STA remain
CLC
LDA miles
ADC #180
STA miles
LDA miles+1
ADC #0
STA miles+1
rreturn:
LDA #0
RTS
rmenu:
.text 'THE DALLES - COLUMBIA RIVER\n\nYou may take a raft down the river\nor continue overland to Oregon.\n\n1. Raft down the Columbia River\n2. Take the Barlow Toll Road\n3. Return to the trail menu\n\nWhat is your choice?'
rinstructions:
.text 'RAFTING THE COLUMBIA\n\nUse arrow keys or joystick 1.\nLEFT/RIGHT: steer across river.\nUP: drift back and slow down.\nDOWN: drift ahead and speed up.\nAvoid rocks and the riverbanks.\nAfter the third sign, steer toward\nthe winding path on the right bank.\nCrashes can cost supplies and lives.\n\nPress SPACE to begin or ESC to return.'
rhud1:
.text 'MILES LEFT: '
rhud2:
.text '  SIGNS: '
rhud3:
.text '/3\n'
rcontrolhud:
.text 'ARROWS OR JOYSTICK TO STEER'
rlandhud:
.text 'LAND AT THE PATH ON THE RIGHT BANK!'
rcrashlo:
.byte <rhitrock,<rhitbank,<rhitmiss
rcrashhi:
.byte >rhitrock,>rhitbank,>rhitmiss
rhitrock:
.text 'THE RAFT HAS HIT A ROCK.'
rhitbank:
.text 'THE RAFT HAS HIT THE BANK.'
rhitmiss:
.text 'YOU MISSED THE LANDING.'
rlosetext:
.text '\nYOU HAVE LOST:\n'
rfoodtext:
.text ' LB FOOD\n'
rexlo:
.byte <rammotext,<roxtext,<rclothtext,<rwheeltext,<raxletext,<rtonguetext
rexhi:
.byte >rammotext,>roxtext,>rclothtext,>rwheeltext,>raxletext,>rtonguetext
rammotext:
.text ' BULLETS\n'
roxtext:
.text ' OX\n'
rclothtext:
.text ' SET OF CLOTHING\n'
rwheeltext:
.text ' WAGON WHEEL\n'
raxletext:
.text ' WAGON AXLE\n'
rtonguetext:
.text ' WAGON TONGUE\n'
rdrowned:
.text ' (DROWNED)\n'
rcontinue:
.text '\nPRESS SPACE TO CONTINUE'
rarrive:
.text 'YOU LANDED SAFELY!\n'
rfailed:
.text 'RAFTING ENDED UNSUCCESSFULLY.\nRETURN TO THE DALLES.\n'
rtotal:
.text 'TOTAL FOOD LOST: '
rdl:
.byte $70,$70,$70,$44,0,$98
.byte 4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,$84,2,2
.byte $41,0,$A0
rdlend:
rrowlo:
.byte 0,40,80,120,160,200,240,24,64,104,144,184,224,8,48,88,128,168,208,248,32,72,112,152
rrowhi:
.byte 0,0,0,0,0,0,0,1,1,1,1,1,1,2,2,2,2,2,2,2,3,3,3,3
rx:
.byte 0
ry:
.byte 0
rlane:
.byte 0
rprogress:
.byte 0
rdelay:
.byte 0
rnormal:
.byte 0
rinterval:
.byte 0
rtick:
.byte 0
rscrolltick:
.byte 0
rpage:
.byte 0
rswap:
.byte 0
rhits:
.byte 0
rcool:
.byte 0
rsound:
.byte 0
rlanded:
.byte 0
rsigncount:
.byte 0
rmodal:
.byte 0
rspawn:
.byte 0
rnext:
.byte 0
rstick:
.byte 0
rcrashtype:
.byte 0
rfoodlost:
.byte 0
rextralost:
.byte 0
rextra:
.byte 0
rdeadperson:
.byte 0
rindex:
.byte 0
rdx:
.byte 0
rdy:
.byte 0
rwidth:
.byte 0
rheight:
.byte 0
rloss:
.word 0
rrocky:
.fill 6
rrocklane:
.fill 6
rrocktype:
.fill 6
rraftart:
.byte 199,200,201,202,203,204,205,206,207,208,209,210
rrockart:
.byte 83,84,85,86,87,88
rsignart:
.byte 89,90,91,92,93,94,95,96,64
rpathart:
.byte 69,97,98,99,66,100,101,102,103,104,105,64
rborder:
.byte 114,115,116,117,118,119,120,121
rfoamart:
.byte 106,107,108,109,110,111,112,113
rfoamy:
.byte 0,5,9,13,2,11
rfoamlane:
.byte 6,12,20,26,17,9
