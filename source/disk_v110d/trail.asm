; v0.7.2 auxiliary resident code ($0B00-$17FF), below PMG RAM.
; New events share the old total event probability; select a variant only after an event triggers.
eventfood:
JSR rng
AND #1
BEQ spoiled
JMP wildfruit
eventfind:
JSR rng
AND #1
BEQ theft
JMP abandoned
eventweather:
JSR rng
AND #1
BEQ stormevent
JMP losttrail
eventox:
JSR rng
AND #1
BEQ oxinjury
JMP badwater
wildfruit:
CLC
LDA food
ADC #30
STA food
LDA food+1
ADC #0
STA food+1
JSR capfood
LDA #<fruitmsg
LDX #>fruitmsg
LDY #5
JMP eventset
abandoned:
LDA wheels
CMP #3
BCS.S foundfood
INC wheels
INC spares
LDA #<findmsg
LDX #>findmsg
LDY #6
JMP eventset
foundfood:
CLC
LDA food
ADC #20
STA food
LDA food+1
ADC #0
STA food+1
JSR capfood
LDA #<findfoodmsg
LDX #>findfoodmsg
LDY #6
JMP eventset
losttrail:
JSR stoppedday
LDA #<lostmsg
LDX #>lostmsg
LDY #7
JMP eventset
badwater:
JSR stoppedday
LDA #<watermsg
LDX #>watermsg
LDY #8
JMP eventset
diseasealiveword:
LDX diseasekind
LDA sicklo,X
PHA
LDA sickhi,X
TAX
PLA
JMP trailmessage
diseasedeadword:
LDX diseasekind
LDA deadlo,X
PHA
LDA deadhi,X
TAX
PLA
JMP trailmessage
diseasekind:
.byte 0
fruitmsg:
.text 'Found wild fruit. Gained 30 lb.'
lostmsg:
.text 'Lost the trail. Lost one day.'
watermsg:
.text 'Bad water. Lost one day.'
sick0:
.text ' has fallen ill.'
dead0:
.text ' has died of illness.'
sick1:
.text ' has dysentery.'
dead1:
.text ' died of dysentery.'
sick2:
.text ' has cholera.'
dead2:
.text ' died of cholera.'
sick3:
.text ' has measles.'
dead3:
.text ' died of measles.'
sick4:
.text ' has typhoid.'
dead4:
.text ' died of typhoid.'
sick5:
.text ' was bitten by a snake.'
dead5:
.text ' died of snakebite.'
sick6:
.text ' has a fever.'
dead6:
.text ' died of fever.'
sick7:
.text ' is exhausted.'
dead7:
.text ' died of exhaustion.'
sicklo:
.byte <sick0,<sick1,<sick2,<sick3,<sick4,<sick5,<sick6,<sick7,<sick8
sickhi:
.byte >sick0,>sick1,>sick2,>sick3,>sick4,>sick5,>sick6,>sick7,>sick8
deadlo:
.byte <dead0,<dead1,<dead2,<dead3,<dead4,<dead5,<dead6,<dead7,<dead8
deadhi:
.byte >dead0,>dead1,>dead2,>dead3,>dead4,>dead5,>dead6,>dead7,>dead8
fruitart:
.byte 0,0,0,0,0,1,1,1,0,0,10,33,85,101,85,86,0,0,160,88,150,85,89,85,0,0,0,0,0,0,64,64,15,15,15,15,15,0,0,0,85,213,245,255,255,240,255,255,85,85,127,255,255,15,255,255,112,240,240,240,240,0,0,0
findart:
.byte 0,0,0,2,2,10,10,10,0,0,170,170,170,170,170,170,0,0,170,170,170,170,170,170,0,0,0,128,128,160,160,160,10,15,255,15,2,2,0,0,170,255,255,175,8,8,160,0,170,255,255,254,8,8,2,0,160,240,240,176,32,32,128,0
lostart:
.byte 0,252,60,63,15,15,15,3,0,2,2,2,194,242,254,254,0,0,0,0,3,15,63,255,12,63,63,255,252,252,240,192,0,0,0,0,0,0,0,0,255,62,15,15,15,15,15,15,252,240,192,192,192,192,192,192,0,0,0,0,0,0,0,0
waterart:
.byte 0,0,0,0,0,0,0,0,0,0,1,1,5,21,85,85,0,64,80,80,84,85,85,85,0,0,0,0,0,0,64,64,1,1,1,1,1,0,255,0,85,101,101,101,101,90,255,5,85,85,85,85,85,85,255,84,80,80,80,80,80,64,255,0
talkpeople:
JSR panelopen
JSR supplyclear
LDA #<talkheading
LDX #>talkheading
JSR print
LDX place
LDA talkseen,X
STA talkchoice
INC talkseen,X
LDA talkseen,X
CMP #3
BCC.S talkload
LDA #0
STA talkseen,X
talkload:
TXA
ASL A
CLC
ADC place
CLC
ADC talkchoice
CLC
ADC #<1680
STA $08F0
LDA #>1680
ADC #0
STA $08F1
LDA #0
STA $08F2
LDA #$90
STA $08F3
LDA #1
STA $08F4
JSR $0780
BCS.S talkdone
LDA #0
LDX #$90
JSR print
talkdone:
JSR panelcontinue
JMP main
talkchoice:
.byte 0
talkseen:
.fill 18
talkheading:
.text '          TALK TO PEOPLE\n\n\n'
; New branch at the Blue Mountains. ID 17 is appended to keep all old IDs stable.
bluefork:
JSR clear
LDA #<bluetext
LDX #>bluetext
JSR print
bluekey:
JSR key
CMP #49
BEQ leave
CMP #50
BEQ.S bluefort
CMP #51
BNE.S bluekey
JMP main
bluefort:
LDA #2
STA routejump
LDA #55
STA remain
LDA #0
STA loc
JMP travelstart
bluetext:
.text 'BLUE MOUNTAINS - THE TRAIL DIVIDES\n\n1. The Dalles (125 miles)\n2. Fort Walla Walla (55 miles)\n   Supplies available.\n3. Return to trail menu\n\nWhat is your choice?'
wallaname:
.text 'Fort Walla Walla'
walladesc:
.text 'A trading post near the Columbia.\nSupplies are available here.'
wallaarrival:
.text 'You are now at Fort Walla Walla.\nWould you like to look around? (Y/N)'
; Barlow toll is $5 plus 50 cents per ox. cashfrac is in nickel units.
barlowpay:
JSR clear
LDA oxen
LSR A
STA tollwhole
LDA #0
BCC.S tollfraction
LDA #10
tollfraction:
STA tollfrac
LDA tollwhole
CLC
ADC #5
STA tollwhole
LDA #<tolltext
LDX #>tolltext
JSR print
LDA tollwhole
LDX #0
JSR number
LDA tollfrac
JSR mattcents
LDA #<tollask
LDX #>tollask
JSR print
JSR key
AND #$DF
CMP #89
BNE tollcancel
LDA money+1
BNE.S tollafford
LDA money
CMP tollwhole
BCC.S tollpoor
BNE.S tollafford
LDA cashfrac
CMP tollfrac
BCC.S tollpoor
tollafford:
SEC
LDA cashfrac
SBC tollfrac
BCS.S tollcash
CLC
ADC #20
INC tollwhole
tollcash:
STA cashfrac
SEC
LDA money
SBC tollwhole
STA money
LDA money+1
SBC #0
STA money+1
JMP leave
tollpoor:
LDA #<tollnotenough
LDX #>tollnotenough
JSR print
JSR key
tollcancel:
JMP main
tollwhole:
.byte 0
tollfrac:
.byte 0
tolltext:
.text 'BARLOW TOLL ROAD\n\nThe road around Mount Hood costs $'
tollask:
.text '.\n\nPay the toll? (Y/N)'
tollnotenough:
.text '\nYou cannot afford the toll.\nPress SPACE to continue.'
; A short POKEY tune on arrival, with a quiet-mode toggle in the pace menu.
; AUDF values are rounded for 64 kHz POKEY clock, pure tone distortion A.
musicflag:
.byte 1
musicidx:
.byte 0
musicclock:
.byte 0
musicduration:
.byte 0
musicplay:
LDA musicflag
BEQ.S musicreturn
LDA #0
STA $D208
LDA place
AND #1
ASL A
ASL A
ASL A
ASL A
STA musicidx
musicnote:
LDX musicidx
LDA musicnotes,X
BEQ.S musicstop
STA $D200
LDA #$A4
STA $D201
LDA RTC
STA musicclock
LDA $D014
AND #14
BNE.S musicpal
LDA #6
BNE.S musicdur
musicpal:
LDA #7
musicdur:
STA musicduration
musicwait:
LDA RTC
SEC
SBC musicclock
CMP musicduration
BCC.S musicwait
INC musicidx
JMP musicnote
musicstop:
LDA #0
STA $D201
musicreturn:
RTS
musicnotes:
; Opening phrase of Oh! Susanna (1848), transposed to C.
.byte 121,107,96,80,80,96,107,121,107,96,96,107,121,107,0,0
; Camptown Races (1850), short melodic phrase; period-style rather than original MECC sequence.
.byte 80,80,96,80,60,80,96,121,107,96,121,107,96,80,0
musictoggle:
LDA musicflag
EOR #1
STA musicflag
JMP settings
; Grave journal wrappers use a dedicated overlay, never the high-score table.
graveinit:
LDA #0
STA graveseen
LDX #17
gravetalkclear:
STA talkseen,X
DEX
BPL.S gravetalkclear
JSR loadgrave
BCS.S graveinitdone
JSR $8E00
graveinitdone:
RTS
gravewrite:
JSR loadgrave
BCS.S gravewritedone
JSR $8E03
gravewritedone:
RTS
loadgrave:
LDA #<1734
STA $08F0
LDA #>1734
STA $08F1
LDA #0
STA $08F2
LDA #$8E
STA $08F3
LDA #8
STA $08F4
JMP $0780
; Record contains leader name, mile, route segment and epitaph index.
gravedata:
.fill 15
graveseen:
.byte 0
gravevalid:
.byte 0
graveepitaph:
.byte 0
gravecheck:
LDA gravevalid
BEQ.S gravecheckdone
LDA graveseen
BNE.S gravecheckdone
LDA place
CMP gravedata+11
BNE.S gravecheckdone
LDA routejump
CMP gravedata+13
BNE.S gravecheckdone
LDA gravedata+14
CMP remain
BCC.S gravecheckdone
gravemet:
LDA #1
STA graveseen
JSR sceneexit
JSR panelopen
JSR supplyclear
LDA #<graveheading
LDX #>graveheading
JSR print
LDA #<gravedata
LDX #>gravedata
JSR print
LDA #<graveat
LDX #>graveat
JSR print
LDA gravedata+9
LDX gravedata+10
JSR number
LDA #<gravemiles
LDX #>gravemiles
JSR print
LDX gravedata+12
LDA epitlo,X
PHA
LDA epithi,X
TAX
PLA
JSR print
JSR panelcontinue
JSR sceneinit
JSR classictravelview
gravecheckdone:
RTS
graveheading:
.text '          A GRAVE ON THE TRAIL\n\nHere lies the party of '
graveat:
.text '\nMile '
gravemiles:
.text ' of the Oregon Trail.\n\n'
epit0:
.text 'Their journey ended here.\n'
epit1:
.text 'Far from home, now at rest.\n'
epit2:
.text 'May those who follow fare better.\n'
epitlo:
.byte <epit0,<epit1,<epit2
epithi:
.byte >epit0,>epit1,>epit2
gravechoose:
JSR clear
LDA #<epitask
LDX #>epitask
JSR print
JSR key
SEC
SBC #49
CMP #3
BCC.S epitselected
LDA #0
epitselected:
STA graveepitaph
JMP gravewrite
epitask:
.text 'CHOOSE AN EPITAPH\n\n1. Their journey ended here.\n2. Far from home, now at rest.\n3. May those who follow fare better.\n\nChoose 1-3 (SPACE for default).'
locationstore:
LDA loc
BEQ.S locationnostore
LDX place
LDA types,X
CMP #1
BEQ.S locationhasstore
locationnostore:
CLC
RTS
locationhasstore:
SEC
RTS
str47:
.text 'SET TRAVEL PACE\n\n1. Steady\n2. Strenuous\n3. Grueling\n4. Keep current pace\n5. Toggle music\n'
supplyscreen:
LDA SAVMSC+1
CMP #$B0
BCC partyplain
CMP #$BD
BCS partyplain
LDA #<1015
STA $08F0
LDA #>1015
STA $08F1
LDA #0
STA $08F2
LDA #$90
STA $08F3
LDA #15
STA $08F4
JSR $0780
BCS partyplain
JSR supplyintro
BEQ partyplain
JSR supplyclear
LDX #0
supplydlcopy:
LDA supplydl,X
STA $A000,X
INX
CPX #supplydlend-supplydl
BCC.S supplydlcopy
LDA SAVMSC
STA $A000+supplyhead-supplydl+1
LDA SAVMSC+1
STA $A000+supplyhead-supplydl+2
CLC
LDA SAVMSC
ADC #40
STA $A000+supplylabels1-supplydl+1
LDA SAVMSC+1
ADC #0
STA $A000+supplylabels1-supplydl+2
CLC
LDA SAVMSC
ADC #120
STA $A000+supplylabels2-supplydl+1
LDA SAVMSC+1
ADC #0
STA $A000+supplylabels2-supplydl+2
LDA #0
STA txtmargin
STA txtcol
LDA #14
STA txtcol
LDA #<supplytitle
LDX #>supplytitle
JSR print
LDA #0
STA supplyidx
supplyitem:
LDX supplyidx
LDA supplyrow,X
JSR supplypos
LDX supplyidx
LDA supplycol,X
STA txtcol
LDA supplylablo,X
PHA
LDA supplylabhi,X
TAX
PLA
JSR print
LDX supplyidx
LDA supplyrow,X
CLC
ADC #1
JSR supplypos
LDX supplyidx
LDA supplycol,X
STA txtcol
LDA supplyvallo,X
STA @SRC
LDA supplyvalhi,X
STA @SRC+1
LDY #0
LDA (SRC),Y
PHA
LDX supplyidx
LDA supplywide,X
BEQ.S supplybyte
INY
LDA (SRC),Y
TAX
JMP supplynum
supplybyte:
LDX #0
supplynum:
PLA
JSR number
LDA supplyidx
CMP #7
BNE.S supplynext
LDA cashfrac
JSR mattcents
supplynext:
INC supplyidx
LDA supplyidx
CMP #8
BCC.S supplyitem
LDA #5
JSR supplypos
LDA #<supplyparty
LDX #>supplyparty
JSR print
LDA #0
STA person
supplyperson:
LDA person
CLC
ADC #6
JSR supplypos
LDA #2
STA txtcol
LDX person
LDA namelo,X
PHA
LDA namehi,X
TAX
PLA
JSR print
LDA #14
STA txtcol
JSR personstatus
INC person
LDA person
CMP #5
BCC.S supplyperson
LDA #12
JSR supplypos
LDA #6
STA txtcol
LDA #<landprompt
LDX #>landprompt
JSR print
LDA #$26
STA $02C4
LDA #$0E
STA $02C5
LDA #0
STA $02C6
STA $02C8
LDA introolddma
STA $022F
supplywait:
JSR key
CMP #32
BEQ.S supplydone
CMP #13
BEQ.S supplydone
CMP #27
BNE.S supplywait
supplydone:
JSR introexit
JMP main
; A = logical text row, reset column to zero.
supplypos:
TAX
LDA SAVMSC
STA @TXT
LDA SAVMSC+1
STA @TXT+1
CPX #0
BEQ.S supplyposdone
supplyposloop:
CLC
LDA @TXT
ADC #40
STA @TXT
BCC.S supplyposnext
INC @TXT+1
supplyposnext:
DEX
BNE.S supplyposloop
supplyposdone:
LDA #0
STA txtcol
RTS
; Clear all 24 rows of editor screen RAM for the custom layout.
supplyclear:
LDA introactive
BEQ.S supplyclearend
LDA SAVMSC
STA @PTR
LDA SAVMSC+1
STA @PTR+1
LDX #24
supplyclearrow:
LDY #0
LDA #0
supplyclearcol:
STA (PTR),Y
INY
CPY #40
BCC.S supplyclearcol
JSR nextrow
DEX
BNE.S supplyclearrow
supplyclearend:
RTS
supplyidx:
.byte 0
supplytitle:
.text 'YOUR SUPPLIES'
supplyparty:
.text '  PARTY MEMBERS  /  HEALTH'
supplyrow:
.byte 1,1,1,1,3,3,3,3
supplycol:
.byte 1,11,21,31,1,11,21,31
supplywide:
.byte 0,1,0,1,0,0,0,1
supplyvallo:
.byte <oxen,<food,<clothes,<ammo,<wheels,<axles,<tongues,<money
supplyvalhi:
.byte >oxen,>food,>clothes,>ammo,>wheels,>axles,>tongues,>money
supplylablo:
.byte <su0,<su1,<su2,<su3,<su4,<su5,<su6,<su7
supplylabhi:
.byte >su0,>su1,>su2,>su3,>su4,>su5,>su6,>su7
su0:
.text 'OXEN'
su1:
.text 'FOOD LB'
su2:
.text 'CLOTHES'
su3:
.text 'BULLETS'
su4:
.text 'WHEELS'
su5:
.text 'AXLES'
su6:
.text 'TONGUES'
su7:
.text 'CASH $'
supplydl:
.byte $70,$70,$70
supplyhead:
.byte $42,0,0
.byte $4E,0,$90
.fill 0
.byte $0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E
supplylabels1:
.byte $42,0,0,2
.byte $4E,$C0,$93
.byte $0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E
supplylabels2:
.byte $42,0,0,2,$70,2,2,2,2,2,2,$70,2,2,$41,0,$A0
supplydlend:
crossreportprep:
; Blank the crossing interior, keeping the existing frame.
CLC
LDA SAVMSC
ADC #<120
STA @PTR
LDA SAVMSC+1
ADC #>120
STA @PTR+1
LDX #12
crossreportwater:
LDY #9
LDA #121
crossreportwatercol:
STA (PTR),Y
INY
CPY #31
BCC.S crossreportwatercol
JSR nextrow
DEX
BNE.S crossreportwater
; Switch seven middle rows to high-resolution text. Font codes 124-126 reserved.
LDX #7
crossreportfont:
LDA #0
STA $8FE0,X
STA $8FF8,X
LDA #128
STA $8FE8,X
LDA #1
STA $8FF0,X
DEX
BPL.S crossreportfont
LDA #255
STA $8FE0
STA $8FE1
STA $8FFE
STA $8FFF
RTS
logodl:
.byte $70,$4F,0,$90
.byte 15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15
.byte $4E,0,$99,14,14,14,14,14,14,14
logotext:
.byte $42,0,0,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
.byte $4E,0,$99,14,14,14,14,14,14,14,$41,0,$A0
logodlend:
rivercurrent:
.byte 0,3,2,0,0,0,0,0,0,5,0,0,7
; The victory image returns with DMA held off until the summary is complete.
victoryblank:
LDA $022F
BEQ.S victoryclear
JMP blanktransition
victoryclear:
JMP clear
summaryshow:
LDA $022F
BNE.S summaryvisible
; Give the OS VBI time to install the restored editor list/font while blank.
LDA RTC
summaryvbi:
CMP RTC
BEQ.S summaryvbi
JMP restoretransition
summaryvisible:
RTS
; Select legacy overlays or cartridge-only valley/Walla records.
pmsector:
LDA pmimage
CMP #19
BCC.S pmlegacy
CLC
ADC #<1781
STA $08F0
LDA #>1781
ADC #0
STA $08F1
RTS
pmlegacy:
CLC
ADC #<949
STA $08F0
LDA #>949
ADC #0
STA $08F1
RTS
auxend:
; v0.9.3 resident extension: $1800-$1AFF are unused by single-line PMG DMA.
.org $1800
southfork:
JSR clear
LDA #<forktext
LDX #>forktext
JSR print
forkkey:
JSR key
CMP #49
BEQ.S forkdirect
CMP #50
BEQ leave
CMP #51
BNE.S forkkey
JMP main
forkdirect:
LDA #1
STA routejump
LDA #57
STA remain
LDA #0
STA loc
JMP travelstart
nextplace:
LDX place
CPX #17
BNE.S nextnormal
LDX #15
RTS
nextnormal:
INX
LDA routejump
BEQ.S nextplacedone
CMP #2
BNE.S nextskip
LDX #17
RTS
nextskip:
INX
nextplacedone:
RTS
reachplace:
JSR nextplace
STX place
LDA #0
STA routejump
RTS
riverconditions:
LDA place
CMP riverplace
BNE.S rivernew
LDA days
CMP riverday
BEQ.S riverunchanged
rivernew:
LDA place
STA riverplace
TAX
LDA days
STA riverday
; Sample a fresh 0-3 foot variation on each new river/day, then add rain.
JSR rng
AND #3
CLC
ADC riverbase,X
STA depth
LDA rainpack
LSR A
CLC
ADC depth
STA depth
riverunchanged:
RTS
; Carry set means safe, clear means failure.
fordrisk:
LDA depth
CMP #3
BCS.S forddeep
LDX place
CPX #1
BEQ.S riversafe
LDA #2
BNE.S riverroll
forddeep:
CMP #8
BCC.S fordscale
LDA #8
fordscale:
ASL A
JMP riverroll
floatrisk:
LDA depth
CMP #3
BCC.S riversafe
LDX place
LDA rivercurrent,X
CLC
ADC rainpack
LSR A
JMP riverroll
riversafe:
SEC
RTS
riverroll:
STA riverrisk
JSR rng
AND #15
CMP riverrisk
RTS

riverlosses:
LDA #0
STA crossoxlost
STA riverextra
STA riveramount
; Random food loss 40-103 pounds, clamped to inventory.
JSR rng
AND #63
CLC
ADC #40
LDX food+1
BNE.S riverfoodok
CMP food
BCC.S riverfoodok
LDA food
riverfoodok:
STA crossfoodlost
SEC
LDA food
SBC crossfoodlost
STA food
LDA food+1
SBC #0
STA food+1
JSR rng
AND #1
BEQ.S riverhurt
LDA oxen
BEQ.S riverhurt
DEC oxen
INC crossoxlost
riverhurt:
LDA alive
BEQ.S riverchoose
JSR hurtone
LDA health,X
BNE.S riverchoose
STX riverdead
LDA #6
STA riverextra
LDA #1
STA riveramount
RTS
riverchoose:
JSR rng
AND #7
STA riverextra
CMP #0
BEQ.S riverammo
CMP #6
BCS.S riverlossdone
TAX
LDA riveritemlo,X
STA @SRC
LDA riveritemhi,X
STA @SRC+1
LDY #0
LDA (SRC),Y
BEQ.S riverlossdone
SEC
SBC #1
STA (SRC),Y
CPX #2
BNE.S riverpartcheck
INC crossoxlost
RTS
riverpartcheck:
CPX #3
BCC.S riverone
LDA spares
BEQ.S riverone
DEC spares
riverone:
LDA #1
STA riveramount
riverlossdone:
RTS
riverammo:
JSR rng
AND #63
CLC
ADC #20
LDX ammo+1
BNE.S riverammook
CMP ammo
BCC.S riverammook
LDA ammo
riverammook:
STA riveramount
SEC
LDA ammo
SBC riveramount
STA ammo
LDA ammo+1
SBC #0
STA ammo+1
RTS
riverextra_report:
LDA riveramount
BNE.S riverextray
LDA #<crossmodalhurt
LDX #>crossmodalhurt
JMP print
riverextray:
LDX riverextra
CPX #6
BEQ.S riverdeathreport
LDA riveramount
LDX #0
JSR number
LDX riverextra
LDA rivertextlo,X
PHA
LDA rivertexthi,X
TAX
PLA
JMP print
riverdeathreport:
LDX riverdead
LDA namelo,X
PHA
LDA namehi,X
TAX
PLA
JSR print
LDA #<riverdrowned
LDX #>riverdrowned
JMP print
routejump:
.byte 0
riverplace:
.byte 255
riverday:
.byte 0
riverrisk:
.byte 0
riverextra:
.byte 0
riveramount:
.byte 0
riverdead:
.byte 0
riverbase:
.byte 0,1,1,0,0,0,0,0,0,20,0,0,6
riveritemlo:
.byte 0,<clothes,<oxen,<wheels,<axles,<tongues
riveritemhi:
.byte 0,>clothes,>oxen,>wheels,>axles,>tongues
rivertextlo:
.byte <riverbullets,<riverclothes,<riveroxen,<riverwheel,<riveraxle,<rivertongue
rivertexthi:
.byte >riverbullets,>riverclothes,>riveroxen,>riverwheel,>riveraxle,>rivertongue
riverbullets:
.text ' BULLETS'
riverclothes:
.text ' SET OF CLOTHING'
riveroxen:
.text ' OX'
riverwheel:
.text ' WAGON WHEEL'
riveraxle:
.text ' WAGON AXLE'
rivertongue:
.text ' WAGON TONGUE'
riverdrowned:
.text ' (DROWNED)'
risktext:
.text '\nFord shallow. Float deep.\n'
forktext:
.text 'SOUTH PASS - THE TRAIL DIVIDES\n\n1. Green River (57 mi)\n2. Fort Bridger (125 mi; supplies)\n3. Return to trail menu\n\nYour choice?'
routecodeend:
.org $1B70
blanktransition:
LDA $022F
STA transitiondma
LDA #0
STA $022F
STA $D400
JMP clear
restoretransition:
LDA transitiondma
STA $022F
RTS
transitiondma:
.byte 0
loadhighscores:
LDA #<1660
STA $08F0
LDA #>1660
STA $08F1
LDA #0
STA $08F2
LDA #$90
STA $08F3
LDA #8
STA $08F4
JMP $0780
; Keep display disabled throughout setup of the mixed-mode supplies page.
supplyintro:
JSR blanktransition
LDA #0
JSR introenter
LDA transitiondma
STA introolddma
LDA introactive
BNE.S supplyintroready
JSR restoretransition
LDA #0
supplyintroready:
RTS
extraend:
CIO = $E456
CH = $02FC
RANDOM = $D20A
RTC = $14
SAVMSC = $58
PTR = $CB
 .org $2000
start:
CLD
LDA #12
STA $03A2
LDX #$60
JSR CIO
LDA #3
STA $03A2
LDA #<keyboard
STA $03A4
LDA #>keyboard
STA $03A5
LDA #4
STA $03AA
LDA #0
STA $03AB
LDX #$60
JSR CIO
LDA #$24
STA $02C6
LDA #$0E
STA $02C5
LDA #0
STA $02C8
LDA #1
STA $02F0
JSR fontinit
JSR scoreinit
JMP editionmenu
keyboard:
.byte 75,58,155
clear:
LDA #125
JMP put
put:
PHA
LDA sceneactive
BEQ.S normalput
PLA
JMP sceneput
normalput:
LDA mattvisual
BEQ.S mattputnormal
PLA
JMP mattput
mattputnormal:
LDA #11
STA $0342
LDA #0
STA $0348
STA $0349
LDX #0
PLA
JSR CIO
RTS
key:
LDA #7
STA $03A2
LDA #0
STA $03A8
STA $03A9
LDX #$60
JSR CIO
CMP #155
BNE.S keyascii
LDA #13
keyascii:
AND #$7F
RTS
print:
STA strptr
STX strptr+1
printloop:
LDA strptr
STA @PTR
LDA strptr+1
STA @PTR+1
LDY #0
LDA (PTR),Y
BEQ.S printdone
CMP #10
BNE.S printchar
LDA #155
printchar:
JSR put
INC strptr
BNE.S printloop
INC strptr+1
JMP printloop
printdone:
RTS
number:
STA nval
STX nval+1
LDA #0
STA digitpos
STA leading
numloop:
LDX digitpos
LDA tenslo,X
STA divisor
LDA tenshi,X
STA divisor+1
LDA #0
STA digit
numsub:
LDA nval+1
CMP divisor+1
BCC.S numout
BNE.S numsubtract
LDA nval
CMP divisor
BCC.S numout
numsubtract:
SEC
LDA nval
SBC divisor
STA nval
LDA nval+1
SBC divisor+1
STA nval+1
INC digit
JMP numsub
numout:
LDA digit
BNE.S numshow
LDA leading
BNE.S numshow
LDA digitpos
CMP #4
BNE.S numnext
numshow:
LDA #1
STA leading
LDA digit
CLC
ADC #48
JSR put
numnext:
INC digitpos
LDA digitpos
CMP #5
BCC.S numloop
RTS
tenslo:
.byte 16,232,100,10,1
tenshi:
.byte 39,3,0,0,0
rng:
LDA RANDOM
RTS
editionmenu:
JSR introexit
LDA #0
STA $02C6
STA $02C8
LDA #$0E
STA $02C5
JSR clear
LDA #<str0
LDX #>str0
JSR print
LDA #0
JSR introenter
LDA #80
JSR titlelogo
JSR key
CMP #49
BEQ.S classicselect
CMP #50
BEQ enhancedselect
CMP #51
BEQ.S historyselect
JMP editionmenu
classicselect:
LDA #0
STA edition
LDA #0
STA $02C6
LDA #14
STA $02C5
JMP title
historyselect:
JSR introexit
LDA #0
STA $022F
STA $D400
LDA #<1430
STA $08F0
LDA #>1430
STA $08F1
LDA #0
STA $08F2
LDA #$90
STA $08F3
LDA #4
STA $08F4
JSR $0780
LDA #$22
STA $022F
JMP $9000
enhancedselect:
JSR introexit
; Preserve current graphical session scores, even without a save disk.
LDX #109
mfbackup:
LDA hsnames,X
STA $0A80,X
DEX
BPL.S mfbackup
LDA hsstatus
STA $0AEE
LDA hsdiskcheck
STA $0AEF
LDA hsdiskxor
STA $0AF0
; Mainframe replaces low game RAM; transfer via resident bank loader.
LDA #<2497
STA $08F0
LDA #>2497
STA $08F1
LDA #0
STA $08F2
LDA #$18
STA $08F3
LDA #208
STA $08F4
JMP $0890
scoreinit:
LDA $08EF
BNE.S mfrestore
JMP hsbootload
mfrestore:
LDA #0
STA $08EF
LDX #109
mfrestoreloop:
LDA $0A80,X
STA hsnames,X
DEX
BPL.S mfrestoreloop
LDA $0AEE
STA hsstatus
LDA $0AEF
STA hsdiskcheck
LDA $0AF0
STA hsdiskxor
RTS
title:
JSR introexit
JSR clear
LDA edition
BNE.S titleold
LDA #0
JSR introenter
LDA introactive
BEQ.S titleold
LDA #0
JSR titlelogo
LDA #<introprof
LDX #>introprof
JSR print
JMP titlechoice
titleold:
LDA #<str1
LDX #>str1
JSR print
LDA edition
BEQ.S titleclassic
LDA #<str2
LDX #>str2
JSR print
JMP titlecommon
titleclassic:
LDA #<str3
LDX #>str3
JSR print
titlecommon:
LDA #<str4
LDX #>str4
JSR print
titlechoice:
LDA #<scorehint
LDX #>scorehint
JSR print
JSR key
CMP #72
BEQ highscores
CMP #104
BEQ highscores
CMP #49
BEQ.S banker
CMP #50
BEQ.S carpenter
CMP #51
BEQ.S farmer
CMP #52
BEQ.S instructions
CMP #53
BEQ editionmenu
JMP title
instructions:
JSR introexit
JSR clear
LDA edition
BNE.S instructionold
LDA #0
JSR introenter
LDA introactive
BEQ.S instructionold
LDA #<introhelp
LDX #>introhelp
JSR print
JSR key
JMP title
instructionold:
LDA #<str5
LDX #>str5
JSR print
LDA edition
BEQ.S classichelp
LDA #<str6
LDX #>str6
JSR print
JMP helpcommon
classichelp:
LDA #<str7
LDX #>str7
JSR print
helpcommon:
LDA #<str8
LDX #>str8
JSR print
JSR key
JMP title
banker:
LDA #64
STA money
LDA #6
STA money+1
LDA #1
STA profession
JMP newgame
carpenter:
LDA #32
STA money
LDA #3
STA money+1
LDA #2
STA profession
JMP newgame
farmer:
LDA #144
STA money
LDA #1
STA money+1
LDA #3
STA profession
JMP newgame
newgame:
LDA #0
STA food
LDA #0
STA food+1
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA days
LDA #0
STA days+1
LDA #0
STA oxen
LDA #0
STA ammo
STA ammo+1
STA cashfrac
STA mattvisited
STA loadedwagon
STA wheels
STA axles
STA tongues
STA routejump
STA hardship
STA exposure
STA snowpack
STA rainpack
STA brokenflag
LDX #4
resetdeaths:
STA illness,X
STA deathpending,X
DEX
BPL.S resetdeaths
LDA #255
STA riverplace
LDA #0
STA clothes
LDA #0
STA spares
LDA #1
STA pace
LDA #3
STA ration
LDA #0
STA place
LDA #0
STA remain
LDA #<1848
STA trailyear
LDA #>1848
STA trailyear+1
LDA #4
STA month
LDA #1
STA day
LDA #0
STA weather
LDA #5
STA alive
LDA #1
STA loc
LDX #4
LDA #100
inithealth:
STA health,X
DEX
BPL.S inithealth
JSR graveinit
LDA #<str9
STA eventptr
LDA #>str9
STA eventptr+1
JMP nameparty
nameparty:
JSR introexit
JSR clear
LDA edition
BNE.S nameplain
LDA #1
JSR introenter
nameplain:
LDA #<str10
LDX #>str10
JSR print
LDA #0
STA person
nameone:
LDX person
LDA namelo,X
PHA
LDA namehi,X
TAX
PLA
JSR print
LDA #<str11
LDX #>str11
JSR print
LDA #0
STA nameidx
namekey:
JSR key
CMP #27
BEQ.S namedone
CMP #$1B
BEQ.S namedone
CMP #$0D
BEQ.S namedone
CMP #$0A
BEQ.S namedone
CMP #$7D
BEQ.S namedone
CMP #32
BCC.S namekey
CMP #127
BCS.S namekey
STA tempchar
LDX person
LDA namelo,X
STA @PTR
LDA namehi,X
STA @PTR+1
LDY nameidx
LDA tempchar
STA (PTR),Y
JSR put
INC nameidx
LDA nameidx
CMP #8
BCC.S namekey
JMP namefull
namefull:
JSR key
CMP #27
BNE.S namefull
JMP namedone
namedone:
LDA nameidx
BEQ.S namenext
namefinish:
LDX person
LDA namelo,X
STA @PTR
LDA namehi,X
STA @PTR+1
LDY nameidx
LDA #0
STA (PTR),Y
namenext:
LDA #<str12
LDX #>str12
JSR print
INC person
LDA person
CMP #5
BCC nameone
JMP departmenu
departmenu:
JSR introexit
JSR clear
LDA edition
BNE.S departplain
LDA #0
JSR introenter
LDA introactive
BEQ.S departplain
LDA #<introdepart
LDX #>introdepart
JSR print
JMP departchoice
departplain:
LDA #<str13
LDX #>str13
JSR print
departchoice:
JSR key
CMP #54
BNE.S departvalid
LDA introactive
BEQ.S departmenu
JSR introexit
JSR clear
LDA #0
JSR introenter
LDA #<introadvice
LDX #>introadvice
JSR print
JSR key
JMP departmenu
departvalid:
CMP #49
BCC.S departmenu
CMP #54
BCS.S departmenu
SEC
SBC #46
STA month
JSR introexit
JMP shop
main:
JSR capfood
JSR deathnotices
JSR sceneexit
LDA alive
BEQ lost
LDA place
CMP #16
BEQ victory
JMP classicmenu
classicmenu:
JSR clear
LDA #<str14
LDX #>str14
JSR print
LDX place
LDA loc
BNE.S classicplace
JSR nextplace
classicplace:
LDA placelo,X
PHA
LDA placehi,X
TAX
PLA
JSR print
LDA #<str12
LDX #>str12
JSR print
LDA #<str29
LDX #>str29
JSR print
LDA miles
LDX miles+1
JSR number
LDA #<str12
LDX #>str12
JSR print
LDA #<str30
LDX #>str30
JSR print
LDA month
LDX #0
JSR number
LDA #<str17
LDX #>str17
JSR print
LDA day
LDX #0
JSR number
LDA #47
JSR put
JSR printyear
LDA loc
BEQ.S classicnostatus
JSR locationstatus
classicnostatus:
LDA eventptr
LDX eventptr+1
JSR print
LDA #<str32
LDX #>str32
JSR print
LDA loc
BEQ.S classicwild
LDA #<str33
LDX #>str33
JSR print
JMP classicmenuend
classicwild:
LDA #<str34
LDX #>str34
JSR print
classicmenuend:
JSR locationstore
BCC.S classicoldoptions
LDA #<locationoptions
LDX #>locationoptions
JMP classicprintoptions
classicoldoptions:
LDA #<str35
LDX #>str35
classicprintoptions:
JSR print
LDA loc
BEQ.S classicreadkey
JSR locationinverse
classicreadkey:
JSR key
CMP #49
BEQ travel
CMP #50
BEQ.S party
CMP #51
BEQ map
CMP #52
BEQ settings
CMP #53
BEQ.S classicration
CMP #54
BEQ rest
CMP #55
BEQ trade
CMP #56
BEQ.S classic8
CMP #57
BEQ.S classicbuy
CMP #81
BEQ.S quit
CMP #113
BEQ.S quit
CMP #48
BEQ talkpeople
JMP main
classicbuy:
JSR locationstore
BCS shop
JMP main
classic8:
LDA loc
BEQ hunt
JMP landmark
classicration:
JSR clear
JMP rationmenu
quit:
JSR clear
LDA #<str36
LDX #>str36
JSR print
JSR key
CMP #89
BEQ title
CMP #121
BEQ title
JMP main
party:
JMP supplyscreen
partyplain:
JSR clear
LDA #<str37
LDX #>str37
JSR print
LDA #0
STA person
partyloop:
LDX person
LDA namelo,X
PHA
LDA namehi,X
TAX
PLA
JSR print
LDA #<str11
LDX #>str11
JSR print
JSR personstatus
partynext:
LDA #<str12
LDX #>str12
JSR print
INC person
LDA person
CMP #5
BCC.S partyloop
LDA #<str12
LDX #>str12
JSR print
LDA #<str40
LDX #>str40
JSR print
LDA food
LDX food+1
JSR number
LDA #<str12
LDX #>str12
JSR print
LDA #<str41
LDX #>str41
JSR print
LDA oxen
LDX #0
JSR number
LDA #<str12
LDX #>str12
JSR print
LDA #<str42
LDX #>str42
JSR print
LDA ammo
LDX ammo+1
JSR number
LDA #<str12
LDX #>str12
JSR print
LDA #<str43
LDX #>str43
JSR print
LDA clothes
LDX #0
JSR number
LDA #<str12
LDX #>str12
JSR print
LDA #<str44
LDX #>str44
JSR print
LDA spares
LDX #0
JSR number
LDA edition
BNE.S partynoparts
JSR mattpartsline
partynoparts:
LDA #<str12
LDX #>str12
JSR print
LDA #<str45
LDX #>str45
JSR print
LDA money
LDX money+1
JSR number
LDA edition
BNE.S partynocents
LDA cashfrac
JSR mattcents
partynocents:
LDA #<str12
LDX #>str12
JSR print
LDA #<str46
LDX #>str46
JSR print
JSR key
JMP main
settings:
JSR clear
LDA #<str47
LDX #>str47
JSR print
JSR key
CMP #53
BEQ musictoggle
CMP #49
BCC.S settings
CMP #53
BCS.S settings
CMP #52
BEQ.S pacedone
SEC
SBC #48
STA pace
pacedone:
LDA edition
BEQ main
rationmenu:
LDA #<str48
LDX #>str48
JSR print
JSR key
CMP #49
BCC.S rationretry
CMP #53
BCS.S rationretry
CMP #52
BEQ main
SEC
SBC #48
STA ration
JMP main
rationretry:
JSR clear
JMP rationmenu
shop:
JMP mattstore
trade:
JSR clear
JSR stoppedday
LDA alive
BEQ main
JSR rng
AND #15
TAX
STX tradechoice
CPX #14
BCS tradeno
LDA tradelo,X
PHA
LDA tradehi,X
TAX
PLA
JSR printtradeoffer
JSR key
CMP #89
BEQ.S tradeaccept
CMP #121
BNE tradeno
tradeaccept:
LDX tradechoice
LDA tradegive,X
STA @SRC
LDA tradegivehi,X
STA @SRC+1
LDA tradetake,X
STA @PTR
LDA tradetakehi,X
STA @PTR+1
LDY #0
; All trade lots fit in one byte; food and ammo inventories are words.
LDA #0
STA tradehigh
LDA tradewidth,X
AND #1
BEQ.S tradecheckgive
INY
LDA (SRC),Y
STA tradehigh
DEY
tradecheckgive:
LDA tradehigh
BNE.S tradechecktake
LDA (SRC),Y
CMP tradecost,X
BCC tradeno
tradechecktake:
LDA (PTR),Y
CLC
ADC tradeyield,X
STA tradenew
LDA #0
ADC #0
STA tradehiword
LDA tradewidth,X
AND #2
BEQ.S tradecapcheck
INY
LDA (PTR),Y
CLC
ADC tradehiword
STA tradehiword
DEY
tradecapcheck:
LDA tradehiword
CMP tradecaphi,X
BCC.S tradecommit
BNE tradeno
LDA tradenew
CMP tradecap,X
BCS tradeno
tradecommit:
LDA tradenew
STA (PTR),Y
LDA tradewidth,X
AND #2
BEQ.S tradepay
INY
LDA tradehiword
STA (PTR),Y
DEY
tradepay:
LDA (SRC),Y
SEC
SBC tradecost,X
STA (SRC),Y
LDA tradehigh
SBC #0
STA tradehigh
LDA tradewidth,X
AND #1
BEQ.S tradedone
INY
LDA tradehigh
STA (SRC),Y
tradedone:
JSR tradespares
LDA #<str57
LDX #>str57
JMP trademsg
tradeno:
LDA #<str58
LDX #>str58
trademsg:
STA eventptr
STX eventptr+1
JMP main
tradespares:
LDA wheels
CLC
ADC axles
ADC tongues
STA spares
RTS
brokenflag:
.byte 0
tradechoice:
.byte 0
tradehigh:
.byte 0
tradenew:
.byte 0
tradehiword:
.byte 0
tradegive:
.byte <clothes,<oxen,<clothes,<clothes,<clothes,<wheels,<axles,<food,<ammo,<food,<ammo,<food,<ammo,<clothes
tradegivehi:
.byte >clothes,>oxen,>clothes,>clothes,>clothes,>wheels,>axles,>food,>ammo,>food,>ammo,>food,>ammo,>clothes
tradetake:
.byte <oxen,<clothes,<wheels,<axles,<tongues,<axles,<tongues,<ammo,<food,<wheels,<axles,<tongues,<oxen,<food
tradetakehi:
.byte >oxen,>clothes,>wheels,>axles,>tongues,>axles,>tongues,>ammo,>food,>wheels,>axles,>tongues,>oxen,>food
tradecost:
.byte 3,1,2,2,2,2,2,50,100,75,150,75,250,1
tradeyield:
.byte 1,1,1,1,1,1,1,50,40,1,1,1,1,30
tradecap:
.byte 21,100,4,4,4,4,4,209,209,4,4,4,21,209
tradecaphi:
.byte 0,0,0,0,0,0,0,7,7,0,0,0,0,7
tradewidth:
.byte 0,0,0,0,0,0,0,3,3,1,1,1,1,2
tradelo:
.byte <str56,<trade1,<trade2,<trade3,<trade4,<trade5,<trade6,<trade7,<trade8,<trade9,<trade10,<trade11,<trade12,<trade13
tradehi:
.byte >str56,>trade1,>trade2,>trade3,>trade4,>trade5,>trade6,>trade7,>trade8,>trade9,>trade10,>trade11,>trade12,>trade13
trade1:
.text '1 outfit for 1 ox...\nY/N'
.fill 3
trade2:
.text '1 wheel for 2 outfits...\nY/N'
.fill 3
trade3:
.text '1 axle for 2 outfits...\nY/N'
.fill 3
trade4:
.text '1 tongue for 2 outfits...\nY/N'
.fill 3
trade5:
.text '1 axle for 2 wheels...\nY/N'
.fill 3
trade6:
.text '1 tongue for 2 axles...\nY/N'
.fill 3
trade7:
.text '50 bullets for 50 lb food...\nY/N'
.fill 3
trade8:
.text '40 lb food for 100 bullets...\nY/N'
.fill 3
trade9:
.text '1 wheel for 75 lb food...\nY/N'
.fill 3
trade10:
.text '1 axle for 150 bullets...\nY/N'
.fill 3
trade11:
.text '1 tongue for 75 lb food...\nY/N'
.fill 3
trade12:
.text '1 ox for 250 bullets...\nY/N'
.fill 3
trade13:
.text '30 lb food for 1 outfit...\nY/N'
.fill 3
landmark:
LDA loc
BEQ.S landmarktrail
LDA edition
BNE.S landmarktext
JSR landshow
BCC.S landmarktext
JMP main
landmarktext:
JSR clear
LDX place
LDA placelo,X
PHA
LDA placehi,X
TAX
PLA
JSR print
LDA #<str59
LDX #>str59
JSR print
LDX place
LDA desclo,X
PHA
LDA deschi,X
TAX
PLA
JSR print
LDA #<str60
LDX #>str60
JSR print
JSR key
JMP main
landmarktrail:
LDA #<str61
STA eventptr
LDA #>str61
STA eventptr+1
JMP main
travel:
LDA brokenflag
BEQ.S travelready
LDX brokenpart
LDA wheels,X
BNE.S travelrepair
LDA #<str89
STA eventptr
LDA #>str89
STA eventptr+1
JMP main
travelrepair:
DEC wheels,X
DEC spares
LDA #0
STA brokenflag
travelready:
LDA oxen
BEQ.S noox
LDA loc
BEQ travelstart
LDX place
CPX #15
BEQ raftload
CPX #7
BEQ southfork
CPX #14
BEQ bluefork
LDA types,X
CMP #2
BEQ.S river
JMP leave
noox:
LDA #<str62
STA eventptr
LDA #>str62
STA eventptr+1
JMP main
leave:
LDX place
CPX #8
BNE.S leaveordinary
; Fort Bridger rejoins the route at Soda Springs, not Green River.
LDA #1
STA routejump
leaveordinary:
LDA distance,X
STA remain
LDA #0
STA loc
JMP travelstart
river:
JSR riverconditions
JSR riverbrief
riveroptions:
JSR clear
LDA #<str63
LDX #>str63
JSR print
LDA #<str64
LDX #>str64
JSR print
LDA depth
LDX #0
JSR number
LDA #<str12
LDX #>str12
JSR print
LDA #<str65
LDX #>str65
JSR print
LDA place
CMP #2
BEQ.S rivermenuend
CMP #12
BEQ.S rivermenuguide
LDA #<ferrytext
LDX #>ferrytext
JMP rivermenuprint
rivermenuguide:
LDA #<guidetext
LDX #>guidetext
rivermenuprint:
JSR print
rivermenuend:
LDA #<riverwaittext
LDX #>riverwaittext
JSR print
JSR riveradvice
JSR key
CMP #49
BEQ.S ford
CMP #50
BEQ.S float
CMP #51
BEQ.S ferry
CMP #52
BEQ riverwait
JMP main
ford:
LDA #0
STA crossmethod
JSR fordrisk
BCC riverfail
JMP riverok
float:
LDA depth
CMP #2
BCC riveroptions
LDA #1
STA crossmethod
JSR floatrisk
BCC riverfail
JMP riverok
ferry:
LDA place
CMP #12
BEQ guide
CMP #2
BEQ riveroptions
LDA depth
CMP #3
BCC riveroptions
LDA money+1
BNE.S ferryok
LDA money
CMP #5
BCC ferryno
ferryok:
ferryroll:
JSR rng
AND #7
CMP #5
BCS.S ferryroll
CLC
ADC #2
STA ferrywaitdays
JSR clear
LDA #<str66a
LDX #>str66a
JSR print
LDA ferrywaitdays
LDX #0
JSR number
LDA #<str66b
LDX #>str66b
JSR print
JSR key
CMP #89
BEQ.S ferrywaityes
CMP #121
BEQ.S ferrywaityes
JMP riveroptions
ferrywaityes:
LDA #2
STA crossmethod
SEC
LDA money
SBC #5
STA money
LDA money+1
SBC #0
STA money+1
ferrywaitloop:
JSR stoppedday
LDA alive
BEQ main
DEC ferrywaitdays
BNE.S ferrywaitloop
LDX place
LDA rivercurrent,X
CLC
ADC rainpack
CMP #6
BCC riverok
CMP #11
BCC.S ferrylowrisk
JSR rng
CMP #38
BCC riverfail
JMP riverok
ferrylowrisk:
JSR rng
CMP #13
BCC riverfail
JMP riverok
guide:
LDA clothes
CMP #2
BCC riveroptions
SEC
SBC #2
STA clothes
LDA depth
CMP #3
BCS.S guidefloat
LDA #0
STA crossmethod
JSR fordrisk
JMP guidecheck
guidefloat:
LDA #1
STA crossmethod
JSR floatrisk
guidecheck:
BCS riverok
JSR rng
CMP #51
BCC riverfail
JMP riverok
ferryno:
LDA #<str66
STA eventptr
LDA #>str66
STA eventptr+1
JMP main
riverwait:
JSR stoppedday
LDA alive
BEQ main
JMP river
riverfail:
LDA #1
STA crossfailed
JSR riverlosses
LDA #<str67
STA eventptr
LDA #>str67
STA eventptr+1
JMP crossdone
riverok:
LDA #0
STA crossfailed
LDA #<str68
STA eventptr
LDA #>str68
STA eventptr+1
crossdone:
LDA edition
BNE.S crossdaily
JSR crossanimate
crossdaily:
JSR stoppedday
LDX place
LDA distance,X
STA remain
LDA #0
STA loc
JMP main
travelstart:
classicstart:
LDA #0
STA eventflag
LDA #<str69
STA eventptr
LDA #>str69
STA eventptr+1
LDA #5
STA turns
LDA #255
STA CH
JSR sceneinit
JSR classictravelview
travelloop:
JSR daily
JSR deathnotices
LDA eventflag
BEQ.S travelafterdeath
LDA edition
BEQ main
travelafterdeath:
LDA alive
BEQ main
LDA oxen
BEQ main
JSR calcstep
travdist:
LDA remain
CMP step
BCS.S travmove
STA step
travmove:
SEC
LDA remain
SBC step
STA remain
CLC
LDA miles
ADC step
STA miles
LDA miles+1
ADC #0
STA miles+1
JSR gravecheck
LDA remain
BEQ.S arrived
JMP classicday
arrived:
JSR nextplace
CPX #16
BEQ.S lastarrived
JSR classicarrival
PHA
JSR sceneexit
PLA
STA tempchar
JSR reachplace
LDA #1
STA loc
LDA #<str70
STA eventptr
LDA #>str70
STA eventptr+1
LDA place
CMP #16
BEQ main
LDA tempchar
CMP #89
BEQ landmark
CMP #121
BEQ landmark
JMP main
lastarrived:
JSR sceneexit
enhancedarrived:
JSR reachplace
LDA #1
STA loc
LDA #<str70
STA eventptr
LDA #>str70
STA eventptr+1
JMP main
classicday:
JSR classictravelview
LDA #0
STA eventflag
JSR randomevent
LDA eventflag
BNE main
classicpausecheck:
LDA RTC
STA tick
STA animtick
classicwait:
LDA CH
CMP #255
BNE.S classicpaused
LDA RTC
SEC
SBC tick
CMP #90
BCS travelloop
LDA RTC
SEC
SBC animtick
CMP #8
BCC.S classicwait
LDA RTC
STA animtick
LDA animphase
EOR #1
STA animphase
JSR scenewagon
JMP classicwait
classicpaused:
LDA CH
PHA
LDA #255
STA CH
PLA
CMP #33
BEQ travelloop
JMP main
TXT = $CD
SRC = $CF
sceneload:
LDA #<1600
STA $08F0
LDA #>1600
STA $08F1
LDA #0
STA $08F2
LDA #$90
STA $08F3
LDA #9
STA $08F4
JMP $0780
sceneinit:
JSR clear
LDA $022F
PHA
LDA #0
STA $022F
STA $D400
JSR sceneload
LDA $0230
STA oldlistlo
LDA $0231
STA oldlisthi
LDA $02F4
STA oldfont
LDA $02C4
STA oldpf0
LDA $02C7
STA oldpf3
LDA $02C6
STA oldpf2
LDA $0200
STA olddlilo
LDA $0201
STA olddlihi
LDX #0
scene_fontcopy:
LDA $E000,X
STA $8400,X
LDA $E100,X
STA $8500,X
LDA $E200,X
STA $8600,X
LDA $E300,X
STA $8700,X
INX
BNE.S scene_fontcopy
LDX #0
scpatch1:
LDA scpatch1data,X
STA $8408,X
INX
CPX #56
BCC.S scpatch1
LDX #0
scpatch10:
LDA scpatch10data,X
STA $8450,X
INX
CPX #16
BCC.S scpatch10
LDX #0
scpatch13:
LDA scpatch13data,X
STA $8468,X
INX
CPX #8
BCC.S scpatch13
LDX #0
scpatch27:
LDA scpatch27data,X
STA $84D8,X
INX
CPX #32
BCC.S scpatch27
LDX #0
scpatch32:
LDA scpatch32data,X
STA $8500,X
INX
CPX #8
BCC.S scpatch32
LDX #0
scpatch59:
LDA scpatch59data,X
STA $85D8,X
INX
CPX #248
BCC.S scpatch59
LDX #0
scpatch90:
LDA scpatch90data,X
STA $86D0,X
INX
CPX #248
BCC.S scpatch90
LDX #0
scpatch121:
LDA scpatch121data,X
STA $87C8,X
INX
CPX #56
BCC.S scpatch121
LDX #0
scdlcopy:
LDA scdltemplate,X
STA $8800,X
INX
CPX #32
BCC.S scdlcopy
LDA SAVMSC
STA $8804
LDA SAVMSC+1
STA $8805
LDA #0
STA animphase
STA @PTR
LDA SAVMSC
STA @PTR
LDA SAVMSC+1
STA @PTR+1
LDX place
CPX #6
BCC.S scprairie
LDA #$64
STA $02C7
LDA #<mountainmap
STA @SRC
LDA #>mountainmap
STA @SRC+1
JMP schorizon
scprairie:
LDA #$CC
STA $02C7
LDA #<prairiemap
STA @SRC
LDA #>prairiemap
STA @SRC+1
schorizon:
LDY #0
schorloop:
LDA (SRC),Y
STA (PTR),Y
INY
CPY #160
BCC.S schorloop
CLC
LDA SAVMSC
ADC #<320
STA @PTR
LDA SAVMSC+1
ADC #>320
STA @PTR+1
LDY #0
scgroundloop:
LDA #187
STA (PTR),Y
INY
CPY #240
BCC.S scgroundloop
JSR nextrow
JSR nextrow
JSR nextrow
JSR nextrow
JSR nextrow
JSR nextrow
LDY #0
scgroundtail:
LDA #187
STA (PTR),Y
INY
CPY #80
BCC.S scgroundtail
JSR scenewagon
JSR scenelandmark
JSR scselectground
LDA #1
STA sceneactive
LDA #$9A
STA $02C4
LDA #$26
STA $02C6
LDA #<scenedli
STA $0200
LDA #>scenedli
STA $0201
LDA #$84
STA $02F4
LDA #$00
STA $0230
LDA #$88
STA $0231
LDA #$C0
STA $D40E
PLA
STA $022F
RTS
; DLI on the last wagon scanline. Brown PF2 is reloaded by OS VBI;
; restore black before any text rows (including modal dialog).
scenedli:
PHA
LDA #0
STA $D40A
STA $D018
LDA scground
STA $D019
PLA
RTI
; Horizon PF3 remains in the shadow register, ground changes only below wagon.
; South Pass is the Continental Divide (place 7); arrival from place 6
; uses remain=0. Preserve the established snow ground override.
scselectground:
LDA weather
CMP #3
BEQ.S scsnow
LDX place
CPX #7
BCS.S scwestground
CPX #6
BNE.S scgrass
LDA remain
BEQ.S scwestground
scgrass:
LDA #$CC
BNE.S scgroundcolor
scwestground:
LDA #$2A
BNE.S scgroundcolor
scsnow:
LDA #$0E
scgroundcolor:
STA scground
RTS
scground:
.byte $CC
sceneexit:
JSR scflagoff
LDA sceneactive
BEQ.S scexitdone
LDA $022F
PHA
LDA #0
STA $022F
STA $D400
STA sceneactive
LDA #$40
STA $D40E
LDA olddlilo
STA $0200
LDA olddlihi
STA $0201
LDA oldpf2
STA $02C6
LDA oldlistlo
STA $0230
LDA oldlisthi
STA $0231
LDA oldfont
STA $02F4
LDA oldpf0
STA $02C4
LDA oldpf3
STA $02C7
JSR clear
PLA
STA $022F
scexitdone:
RTS
sceneput:
CMP #155
BEQ.S scnewline
CMP #97
BCC.S scupper
CMP #123
BCS.S scupper
SEC
SBC #32
scupper:
SEC
SBC #32
ORA txtinverse
LDY txtcol
PHA
LDA txtmargin
CMP #5
BNE.S scputwide
CPY #36
BCC.S scputwide
PLA
RTS
scputwide:
PLA
CPY #40
BCS.S scputdone
STA (TXT),Y
INC txtcol
scputdone:
RTS
scnewline:
LDA txtmargin
STA txtcol
CLC
LDA @TXT
ADC #40
STA @TXT
BCC.S scputdone
INC @TXT+1
RTS
scenewagon:
CLC
LDA SAVMSC
ADC #<200
STA @PTR
LDA SAVMSC+1
ADC #>200
STA @PTR+1
LDA animphase
BEQ.S scwagonzero
LDA #<wagonpose1
STA @SRC
LDA #>wagonpose1
STA @SRC+1
JMP scwagondraw
scwagonzero:
LDA #<wagonpose0
STA @SRC
LDA #>wagonpose0
STA @SRC+1
scwagondraw:
LDA #28
STA iconcol
LDA #3
STA scenerows
LDA #10
STA sceneindex
JMP scsprite
scsprite:
LDY #0
LDA (SRC),Y
LDY iconcol
STA (PTR),Y
INC @SRC
BNE.S scsrcok
INC @SRC+1
scsrcok:
INC iconcol
DEC sceneindex
BNE.S scsprite
DEC scenerows
BEQ.S scspritedone
JSR nextrow
LDA iconcol
CMP #38
BEQ.S scwagonrow
SEC
SBC #4
STA iconcol
LDA #4
STA sceneindex
JMP scsprite
scwagonrow:
LDA #28
STA iconcol
LDA #10
STA sceneindex
JMP scsprite
scspritedone:
RTS
scenelandmark:
JSR scflaghide
CLC
LDA SAVMSC
ADC #<240
STA @PTR
LDA SAVMSC+1
ADC #>240
STA @PTR+1
LDX #2
sciconclearrow:
LDY #0
LDA #0
sciconclear:
STA (PTR),Y
INY
CPY #28
BCC.S sciconclear
JSR nextrow
DEX
BNE.S sciconclearrow
LDA remain
CMP #80
BCS.S scspritedone
LSR A
LSR A
STA iconcol
LDA #23
SEC
SBC iconcol
STA iconcol
CLC
LDA SAVMSC
ADC #<240
STA @PTR
LDA SAVMSC+1
ADC #>240
STA @PTR+1
LDX place
LDA routejump
BEQ.S sciconkind
CMP #2
BNE.S sciconskip
LDX #2
JMP sciconkind
sciconskip:
INX
sciconkind:
LDA iconkind,X
STA sciconwhich
TAX
LDA iconlo,X
STA @SRC
LDA iconhi,X
STA @SRC+1
LDA #2
STA scenerows
LDA #4
STA sceneindex
JSR scsprite
LDA sceneactive
BEQ.S scflagret
LDA sciconwhich
CMP #1
BNE.S scflagret
; iconcol ends four columns after the landmark origin. Pole is at x=48+4*(iconcol-1)+2.
LDA iconcol
ASL A
ASL A
CLC
ADC #47
STA scflagx
LDA scflagactive
BNE.S scflagposition
LDA $022F
STA scflagdma
LDX #127
scflagcopy:
LDA scflagrecords,X
STA $0A00,X
DEX
BPL.S scflagcopy
JSR pmreadok
LDA #1
STA scflagactive
LDA scflagdma
ORA pmflags
STA $022F
scflagposition:
LDA scflagx
STA $D000
STA $D001
STA $D002
scflagret:
RTS
scflaghide:
LDA scflagactive
BEQ.S scflagret
LDA #0
STA $D000
STA $D001
STA $D002
RTS
scflagoff:
LDA scflagactive
BEQ.S scflagret
LDA #0
STA scflagactive
JSR pmoff
LDA scflagdma
STA $022F
RTS
scflagactive:
.byte 0
scflagdma:
.byte 0
scflagx:
.byte 0
sciconwhich:
.byte 0
; P0 red stripes, P1 white stripes, P2 blue canton, single scanline.
; ANTIC starts at scanline 8; 1+1+6 blank lines and six 8-line rows
; put the top of landmark tile 105 at y64. Pole begins two lines later.
scflagrecords:
.byte 0,$44,0,66,7,$1C,0,$1C,0,$FC,0,$FC
.fill 20
.byte 0,$0E,0,66,7,0,$1C,0,$1C,0,$FC,0
.fill 20
.byte 0,$94,0,66,4,$E0,$E0,$E0,$E0
.fill 23
.fill 32
classictravelview:
JSR scenelandmark
JSR scselectground
CLC
LDA SAVMSC
ADC #<640
STA @TXT
LDA SAVMSC+1
ADC #>640
STA @TXT+1
LDY #0
LDA #128
scblankpanel:
STA (TXT),Y
INY
CPY #40
BCC.S scblankpanel
CLC
LDA @TXT
ADC #40
STA @TXT
BCC.S scpanelptr
INC @TXT+1
scpanelptr:
LDY #0
LDA #128
scpanelclear:
STA (TXT),Y
INY
CPY #240
BCC.S scpanelclear
LDA #128
STA txtinverse
LDA #0
STA txtmargin
STA txtcol
LDA #<str71
LDX #>str71
JSR print
LDX month
LDA monthlo,X
PHA
LDA monthhi,X
TAX
PLA
JSR print
LDA #<str72
LDX #>str72
JSR print
LDA day
LDX #0
JSR number
JSR dateyear
LDA #<str74
LDX #>str74
JSR print
LDX weather
LDA weatherlo,X
PHA
LDA weatherhi,X
TAX
PLA
JSR print
LDA #<str12
LDX #>str12
JSR print
LDA #<str75
LDX #>str75
JSR print
JSR partyhealth
CMP #75
BCS.S scgood
CMP #50
BCS.S scfair
CMP #25
BCS.S scpoor
LDA #<str76
LDX #>str76
JSR print
JMP schealthdone
scgood:
LDA #<str77
LDX #>str77
JSR print
JMP schealthdone
scfair:
LDA #<str78
LDX #>str78
JSR print
JMP schealthdone
scpoor:
LDA #<str79
LDX #>str79
JSR print
schealthdone:
LDA #<str80
LDX #>str80
JSR print
LDA food
LDX food+1
JSR number
LDA #<str81
LDX #>str81
JSR print
LDA #<str82
LDX #>str82
JSR print
LDA remain
LDX #0
JSR number
LDA #<str83
LDX #>str83
JSR print
LDA #<str84
LDX #>str84
JSR print
LDA miles
LDX miles+1
JSR number
LDA #<str85
LDX #>str85
JSR print
JMP trailfooter
trailfooter:
CLC
LDA SAVMSC
ADC #<920
STA @TXT
LDA SAVMSC+1
ADC #>920
STA @TXT+1
LDA #0
STA txtinverse
STA txtmargin
STA txtcol
LDY #39
trailfootclear:
STA (TXT),Y
DEY
BPL.S trailfootclear
LDA #<trailspace
LDX #>trailspace
JMP print
trailspace:
.text '      Press SPACE BAR to continue'
eventcontrols:
; The prompt is outside the message border, above the status panel.
LDA #2
STA $8814
CLC
LDA SAVMSC
ADC #<600
STA @TXT
LDA SAVMSC+1
ADC #>600
STA @TXT+1
LDA #0
STA txtinverse
STA txtmargin
STA txtcol
LDY #39
eventcontrolclear:
STA (TXT),Y
DEY
BPL.S eventcontrolclear
LDA #<eventreturntext
LDX #>eventreturntext
JMP print
eventreturntext:
.text ' Press RETURN to size up the situation'
eventack:
JSR eventcontrols
eventackkey:
JSR key
CMP #13
BEQ.S eventackreturn
CMP #32
BNE.S eventackkey
LDA #0
STA eventflag
; Restore the full trail scene (including glyphs changed by the event).
JSR sceneexit
JSR sceneinit
JMP classictravelview
eventackreturn:
LDA #1
STA eventflag
RTS
classicarrival:
JSR classictravelview
JSR sceneframe
JSR nextplace
LDA arrivallo,X
PHA
LDA arrivalhi,X
TAX
PLA
JSR print
JSR musicplay
JSR key
RTS
sceneframe:
LDX #0
scarrivalmode:
LDA #2
STA $880D,X
INX
CPX #5
BCC.S scarrivalmode
CLC
LDA SAVMSC
ADC #<320
STA @TXT
LDA SAVMSC+1
ADC #>320
STA @TXT+1
LDY #0
scarrivalclear:
LDA #0
STA (TXT),Y
INY
CPY #200
BCC.S scarrivalclear
LDY #4
scarrivalborder:
LDA #122
STA (TXT),Y
TYA
CLC
ADC #160
TAY
LDA #122
STA (TXT),Y
TYA
SEC
SBC #159
TAY
CPY #36
BCC.S scarrivalborder
LDY #3
LDA #124
STA (TXT),Y
LDY #36
LDA #125
STA (TXT),Y
LDY #163
LDA #126
STA (TXT),Y
LDY #196
LDA #127
STA (TXT),Y
LDY #43
scarrivalsides:
LDA #123
STA (TXT),Y
TYA
CLC
ADC #33
TAY
LDA #123
STA (TXT),Y
TYA
CLC
ADC #7
TAY
CPY #163
BCC.S scarrivalsides
CLC
LDA @TXT
ADC #40
STA @TXT
BCC.S scarrivalptr
INC @TXT+1
scarrivalptr:
LDA #0
STA txtinverse
LDA #5
STA txtmargin
STA txtcol
RTS
arrivalmsg0:
.text 'You are now at the\nIndependence. Would you like to\nlook around? (Y/N)'
arrivalmsg1:
.text 'You are now at the Kansas River\ncrossing. Would you like to\nlook around? (Y/N)'
arrivalmsg2:
.text 'You are now at the Big Blue\nRiver crossing. Would you like\nto look around? (Y/N)'
arrivalmsg3:
.text 'You are now at the Fort Kearny.\nWould you like to look around?\n(Y/N)'
arrivalmsg4:
.text 'You are now at the Chimney\nRock. Would you like to look\naround? (Y/N)'
arrivalmsg5:
.text 'You are now at the Fort\nLaramie. Would you like to look\naround? (Y/N)'
arrivalmsg6:
.text 'You are now at the Independence\nRock. Would you like to look\naround? (Y/N)'
arrivalmsg7:
.text 'You are now at the South Pass.\nWould you like to look around?\n(Y/N)'
arrivalmsg8:
.text 'You are now at the Fort\nBridger. Would you like to look\naround? (Y/N)'
arrivalmsg9:
.text 'You are now at the Green River\ncrossing. Would you like to\nlook around? (Y/N)'
arrivalmsg10:
.text 'You are now at the Soda\nSprings. Would you like to look\naround? (Y/N)'
arrivalmsg11:
.text 'You are now at the Fort Hall.\nWould you like to look around?\n(Y/N)'
arrivalmsg12:
.text 'You are now at the Snake River\ncrossing. Would you like to\nlook around? (Y/N)'
arrivalmsg13:
.text 'You are now at the Fort Boise.\nWould you like to look around?\n(Y/N)'
arrivalmsg14:
.text 'You are now at the Blue\nMountains. Would you like to\nlook around? (Y/N)'
arrivalmsg15:
.text 'You are now at the The Dalles.\nWould you like to look around?\n(Y/N)'
arrivalmsg16:
.text 'You are now at the Willamette\nValley. Would you like to look\naround? (Y/N)'
arrivallo:
.byte <arrivalmsg0,<arrivalmsg1,<arrivalmsg2,<arrivalmsg3,<arrivalmsg4,<arrivalmsg5,<arrivalmsg6,<arrivalmsg7,<arrivalmsg8,<arrivalmsg9,<arrivalmsg10,<arrivalmsg11,<arrivalmsg12,<arrivalmsg13,<arrivalmsg14,<arrivalmsg15,<arrivalmsg16,<wallaarrival
arrivalhi:
.byte >arrivalmsg0,>arrivalmsg1,>arrivalmsg2,>arrivalmsg3,>arrivalmsg4,>arrivalmsg5,>arrivalmsg6,>arrivalmsg7,>arrivalmsg8,>arrivalmsg9,>arrivalmsg10,>arrivalmsg11,>arrivalmsg12,>arrivalmsg13,>arrivalmsg14,>arrivalmsg15,>arrivalmsg16,>wallaarrival
scdltemplate:
.byte 0,0,80,68,0,0,4,4,4,4,4,4,132,4,4,4,4,4,4,4,4,2,2,2,2,2,2,2,2,65,0,136
wagonpose0:
.byte 0,0,0,0,65,66,67,66,68,69,70,71,66,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88
wagonpose1:
.byte 0,0,0,0,65,66,67,66,68,69,70,71,66,72,73,74,75,76,77,78,79,89,90,91,83,92,93,86,94,95
icon0:
.byte 0,96,97,0,98,99,100,101
icon1:
.byte 102,103,104,105,106,107,108,109
icon2:
.byte 0,110,111,0,112,113,114,115
icon3:
.byte 0,116,117,118,119,120,120,121
iconkind:
.byte 0,0,1,2,1,2,3,1,0,2,1,0,1,3,2,1,1,2
iconlo:
.byte <icon0,<icon1,<icon2,<icon3
iconhi:
.byte >icon0,>icon1,>icon2,>icon3
scmonth0:
.text ''
scmonth1:
.text 'JANUARY'
scmonth2:
.text 'FEBRUARY'
scmonth3:
.text 'MARCH'
scmonth4:
.text 'APRIL'
scmonth5:
.text 'MAY'
scmonth6:
.text 'JUNE'
scmonth7:
.text 'JULY'
scmonth8:
.text 'AUGUST'
scmonth9:
.text 'SEPTEMBER'
scmonth10:
.text 'OCTOBER'
scmonth11:
.text 'NOVEMBER'
scmonth12:
.text 'DECEMBER'
monthlo:
.byte <scmonth0,<scmonth1,<scmonth2,<scmonth3,<scmonth4,<scmonth5,<scmonth6,<scmonth7,<scmonth8,<scmonth9,<scmonth10,<scmonth11,<scmonth12
monthhi:
.byte >scmonth0,>scmonth1,>scmonth2,>scmonth3,>scmonth4,>scmonth5,>scmonth6,>scmonth7,>scmonth8,>scmonth9,>scmonth10,>scmonth11,>scmonth12
rest:
JSR clear
LDA #<restask
LDX #>restask
JSR print
JSR key
CMP #49
BCC main
CMP #58
BCS main
SEC
SBC #48
STA turns
restloop:
JSR stoppedday
LDA alive
BEQ main
DEC turns
BNE.S restloop
LDA #<str86
STA eventptr
LDA #>str86
STA eventptr+1
JMP main
capfood:
LDA food+1
CMP #7
BCC.S foodcapdone
BNE.S foodcapset
LDA food
CMP #209
BCC.S foodcapdone
foodcapset:
LDA #208
STA food
LDA #7
STA food+1
foodcapdone:
RTS
restask:
.text 'Rest how many days (1-9)? '
stoppedday:
LDA pace
PHA
LDA #0
STA pace
JSR daily
PLA
STA pace
RTS
daily:
CLC
LDA days
ADC #1
STA days
LDA days+1
ADC #0
STA days+1
INC day
LDX month
LDA day
CMP monthdays,X
BCC.S dateok
BEQ.S dateok
LDA #1
STA day
INC month
LDA month
CMP #13
BCC.S dateok
LDA #1
STA month
INC trailyear
BNE.S dateok
INC trailyear+1
dateok:
JSR climate
normalweather:
LDA #0
STA need
STA starving
LDX alive
BEQ dailyend
needloop:
CLC
LDA need
ADC ration
STA need
DEX
BNE.S needloop
LDA food+1
BNE.S eat
LDA food
CMP need
BCS.S eat
LDA #1
STA starving
LDA #0
STA food
STA food+1
JMP damage
eat:
SEC
LDA food
SBC need
STA food
LDA food+1
SBC #0
STA food+1
damage:
LDA hardship
LDX #0
healthdecay:
CMP #10
BCC.S healthdecayed
SEC
SBC #10
INX
BNE.S healthdecay
healthdecayed:
CMP #0
BEQ.S healthdecayexact
INX
healthdecayexact:
STX harm
LDA hardship
SEC
SBC harm
STA harm
LDA pace
ASL A
CLC
ADC harm
STA harm
LDA #3
SEC
SBC ration
ASL A
LDX starving
BEQ.S rationok
LDA #8
rationok:
CLC
ADC harm
STA harm
LDX tempclass
LDA tempcost,X
CLC
ADC harm
STA harm
LDA clothneed,X
STA need
LDY alive
LDA #0
clothcalc:
CLC
ADC need
DEY
BNE.S clothcalc
CMP clothes
BCC.S clothed
BEQ.S clothed
LDA need
CLC
ADC harm
STA harm
LDA #1
STA starvingcold
JMP exposurecalc
clothed:
LDA starving
STA starvingcold
exposurecalc:
LDA starvingcold
BEQ.S exposureheal
LDA exposure
CMP #30
BCS.S exposureadd
INC exposure
JMP exposureadd
exposureheal:
LSR exposure
exposureadd:
LDA exposure
CLC
ADC harm
STA harm
LDA weather
CMP #2
BCC.S tickillness
INC harm
tickillness:
LDX #4
healthloop:
LDA health,X
BEQ.S healthnext
LDA illness,X
BEQ.S healthnext
DEC illness,X
INC harm
healthnext:
DEX
BPL.S healthloop
LDA harm
CMP #140
BCC.S healthsave
LDA #139
healthsave:
STA hardship
; Forced illness in extreme conditions even while resting or waiting.
LDA hardship
CMP #135
BCC.S dailyend
JSR rng
CMP #64
BCS.S dailyend
JSR infect
; No scene interrupt during a stopped day; deaths are reported by main.
dailyend:
RTS
partyhealth:
LDA hardship
CMP #35
BCC.S phgood
CMP #70
BCC.S phfair
CMP #105
BCC.S phpoor
LDA #20
RTS
phpoor:
LDA #25
RTS
phfair:
LDA #50
RTS
phgood:
LDA #100
RTS
sick8:
.text ' has broken a leg.'
dead8:
.text ' has died.'
trailyear:
.word 1848
dateyear:
LDA #<str73
LDX #>str73
JSR print
printyear:
LDA trailyear
LDX trailyear+1
JSR number
LDA #155
JMP put
hardship:
.byte 0
exposure:
.byte 0
starvingcold:
.byte 0
illness:
.fill 5
riveradvice:
LDA #<risktext
LDX #>risktext
JMP print
tempclass:
.byte 2
rainpack:
.byte 0
snowpack:
.byte 0
tempcost:
.byte 2,1,0,0,1,2
clothneed:
.byte 5,3,1,0,0,0
; Climate zone boundaries follow the 1985 game's segment structure.
climate:
LDX month
DEX
LDA place
CMP #3
BCC.S climateindex
TXA
CLC
ADC #12
TAX
LDA place
CMP #6
BCC.S climateindex
TXA
CLC
ADC #12
TAX
LDA place
CMP #11
BCC.S climateindex
TXA
CLC
ADC #12
TAX
LDA place
CMP #14
BCC.S climateindex
TXA
CLC
ADC #12
TAX
climateindex:
LDA climatemin,X
STA tempclass
JSR rng
AND #1
CLC
ADC tempclass
STA tempclass
LDA #0
LDY tempclass
CPY #4
BCC.S climatefair
LDA #1
climatefair:
STA weather
JSR rng
CMP climatewet,X
BCS.S climatedry
LDA #2
CPY #2
BCS.S climateprecip
LDA #3
climateprecip:
STA weather
CMP #3
BEQ.S climatesnow
LDA rainpack
CMP #12
BCS.S climatedone
INC rainpack
JMP climatedone
climatesnow:
LDA snowpack
CMP #36
BCS.S climatedone
INC snowpack
INC snowpack
JMP climatedone
climatedry:
LDA rainpack
BEQ.S climatedone
DEC rainpack
climatedone:
LDA tempclass
CMP #3
BCC.S climateend
LDA snowpack
BEQ.S climateend
DEC snowpack
climateend:
RTS
climatemin:
.byte 0,1,1,2,2,3,3,3,3,2,1,1
.byte 0,0,1,1,2,2,3,3,2,2,1,0
.byte 0,0,0,1,2,2,3,2,2,1,1,0
.byte 0,0,0,1,2,2,2,2,2,1,1,0
.byte 1,1,1,1,2,2,3,3,2,2,1,1
climatewet:
.byte 10,11,20,25,37,37,30,31,32,23,15,12
.byte 4,4,8,16,23,25,21,17,12,8,4,4
.byte 4,4,7,12,16,10,8,5,7,7,5,4
.byte 4,5,9,18,19,10,6,4,8,11,6,5
.byte 12,10,10,9,9,7,2,2,5,8,10,11
randomevent:
; health-driven chance 1-10%; 8-bit approximation of 1+H/15 percent.
LDA hardship
LSR A
LSR A
LSR A
LSR A
STA harm
ASL A
CLC
ADC harm
CLC
ADC #3
STA harm
JSR rng
CMP harm
BCC disease
JSR rng
CMP #6
BCC losttrail
CMP #12
BCC eventfind
CMP #22
BCS.S eventnotfood
LDA month
CMP #5
BCC spoiled
CMP #10
BCC eventfood
JMP spoiled
eventnotfood:
CMP #27
BCC eventox
CMP #29
BCC injury
LDX place
CPX #6
BCC.S eventeast
CMP #45
BCC breakpart
RTS
eventeast:
CMP #37
BCC breakpart
RTS
injury:
LDA #8
STA diseasekind
JSR infect
LDA health,X
BEQ.S injurynotice
LDA #30
STA illness,X
injurynotice:
JMP diseasepost
disease:
JSR rng
AND #7
STA diseasekind
JSR infect
diseasepost:
STX sickperson
LDA health,X
BNE.S diseasealive
LDA #<illdeathmsg
LDX #>illdeathmsg
JMP diseaseevent
diseasealive:
LDA #<str87
LDX #>str87
diseaseevent:
STA eventptr
STX eventptr+1
LDA #1
STA eventflag
LDA #0
JMP trailnotice
infect:
LDA alive
BEQ infectdone
JSR rng
AND #3
TAX
INX
LDA alive
CMP #1
BNE.S infectfind
LDX #0
infectfind:
LDA health,X
BNE.S infectapply
INX
CPX #5
BCC.S infectfind
LDX #0
LDA alive
CMP #1
BEQ.S infectfind
INX
JMP infectfind
infectapply:
LDA illness,X
BEQ.S infectnew
LDA #0
STA health,X
STA illness,X
DEC alive
LDA #3
STA deathpending,X
LDA hardship
CMP #105
BCC.S infectdone
LDA #105
STA hardship
infectdone:
RTS
infectnew:
LDA #10
STA illness,X
RTS
breakpart:
LDA #1
STA eventflag
mattbreak:
JSR rng
AND #3
CMP #3
BNE.S mattbreakpick
LDA #0
mattbreakpick:
STA brokenpart
JSR breakdialog
CMP #89
BNE.S breakreplace
JSR rng
AND #1
BEQ breakrepaired
breakreplace:
LDX brokenpart
LDA wheels,X
BEQ.S breakdelay
DEC wheels,X
DEC spares
breakfixed:
LDA #<str88
STA eventptr
LDA #>str88
STA eventptr+1
JMP breaknotice
breakdelay:
LDA #1
STA brokenflag
LDA #<str89
STA eventptr
LDA #>str89
STA eventptr+1
JMP breaknotice
spoiled:
LDA #1
STA eventflag
JSR losefood
LDA #<str90
STA eventptr
LDA #>str90
STA eventptr+1
LDA #1
JMP trailnotice
losefood:
LDA food+1
BNE.S enoughfood
LDA food
CMP #40
BCS.S enoughfood
LDA #0
STA food
RTS
enoughfood:
SEC
LDA food
SBC #40
STA food
LDA food+1
SBC #0
STA food+1
RTS
hurtone:
LDA #30
hurtcustom:
STA hurtdamage
hurtpick:
JSR rng
AND #7
CMP #5
BCS.S hurtpick
TAX
LDA alive
BEQ.S hurtend
hurtfind:
LDA health,X
BNE.S hurtapply
INX
CPX #5
BCC.S hurtfind
LDX #0
JMP hurtfind
hurtapply:
SEC
SBC hurtdamage
BCC.S hurtkill
BEQ.S hurtkill
STA health,X
RTS
hurtkill:
LDA #0
STA health,X
DEC alive
hurtend:
RTS
hurtdamage:
.byte 30
hunt:
LDA loc
BNE huntwhere
LDA ammo
ORA ammo+1
BEQ huntammo
JSR clear
LDA #<str91
LDX #>str91
JSR print
huntintrokey:
JSR key
CMP #13
BEQ huntcancel
CMP #27
BEQ huntcancel
CMP #32
BNE.S huntintrokey
; The hunting module temporarily occupies the landmark bitmap workspace.
LDA $022F
STA landolddma
LDA $02C5
STA landoldpf1
LDA $02C8
STA landoldbk
LDA #$40
STA $D40E
LDA #0
STA $022F
STA $D400
LDA #<1802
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
LDA #0
STA $08F2
LDA #$90
STA $08F3
LDA #8
STA $08F4
JSR $0780
BCS.S huntloadfail
NOP
JSR $8000
; Never restore the font until execution has returned to resident RAM.
LDA #0
STA $022F
STA $D400
JSR sceneexit
JSR fontinit
LDA landoldpf1
STA $02C5
LDA landoldbk
STA $02C8
LDA landolddma
STA $022F
JSR stoppedday
LDA #<str95
STA eventptr
LDA #>str95
STA eventptr+1
huntcancel:
JMP main
huntloadfail:
JSR fontinit
LDA landolddma
STA $022F
LDA #<str96
STA eventptr
LDA #>str96
STA eventptr+1
JMP main
huntwhere:
LDA #<str97
STA eventptr
LDA #>str97
STA eventptr+1
JMP main
huntammo:
LDA #<str98
STA eventptr
LDA #>str98
STA eventptr+1
JMP main

map:
LDA edition
BNE.S maptext
LDA SAVMSC+1
CMP #$B0
BCC.S maptext
CMP #$BD
BCS.S maptext
JSR landmap
JMP main
maptext:
JSR clear
LDA #<str99
LDX #>str99
JSR print
LDA #0
STA person
maploop:
LDA person
CMP place
BNE.S mapblank
LDA #<str100
LDX #>str100
JSR print
JMP mapname
mapblank:
LDA #<str101
LDX #>str101
JSR print
mapname:
LDX person
LDA placelo,X
PHA
LDA placehi,X
TAX
PLA
JSR print
LDA #<str12
LDX #>str12
JSR print
INC person
LDA person
CMP #18
BCC.S maploop
LDA #<str46
LDX #>str46
JSR print
JSR key
JMP main
lost:
JSR gravechoose
JSR tombshow
JSR clear
LDA #<str102
LDX #>str102
JMP endsummary
winter:
JSR clear
LDA #<str108
LDX #>str108
JMP endsummary
victory:
JSR victoryview
JSR victoryblank
LDA #<str109
LDX #>str109
endsummary:
JSR print
LDA #<str29
LDX #>str29
JSR print
LDA miles
LDX miles+1
JSR number
LDA #<str12
LDX #>str12
JSR print
LDA #<str103
LDX #>str103
JSR print
LDA days
LDX days+1
JSR number
LDA #<str12
LDX #>str12
JSR print
LDA #<str104
LDX #>str104
JSR print
LDA alive
LDX #0
JSR number
LDA #<str12
LDX #>str12
JSR print
LDA #<str105
LDX #>str105
JSR print
LDA money
LDX money+1
JSR number
LDA #<str12
LDX #>str12
JSR print
JSR scorecalc
LDA #<str106
LDX #>str106
JSR print
LDA score
LDX score+1
JSR number
LDA #<str12
LDX #>str12
JSR print
JSR enddetails
LDA #<str107
LDX #>str107
JSR print
JSR summaryshow
JSR key
JMP highscores
fontinit:
LDX #0
fontcopy:
LDA $E000,X
STA $8000,X
LDA $E100,X
STA $8100,X
LDA $E200,X
STA $8200,X
LDA $E300,X
STA $8300,X
INX
BNE.S fontcopy
LDX #0
fontpatch:
LDA wagonfont,X
STA $8200,X
INX
CPX #240
BCC.S fontpatch
LDA #$80
STA $02F4
RTS
wagonptr:
CLC
LDA SAVMSC
ADC #120
STA @PTR
LDA SAVMSC+1
ADC #0
STA @PTR+1
RTS
nextrow:
CLC
LDA @PTR
ADC #40
STA @PTR
BCC.S rowdone
INC @PTR+1
rowdone:
RTS
drawwagon:
JSR wagonptr
LDA #64
STA glyph
LDX #3
wagonrow:
LDY wagoncol
LDA #10
STA glyphleft
wagonglyph:
LDA glyph
STA (PTR),Y
INC glyph
INY
DEC glyphleft
BNE.S wagonglyph
JSR nextrow
DEX
BNE.S wagonrow
RTS
clearwagon:
JSR wagonptr
LDX #3
clearwagonrow:
LDY #2
clearwagoncol:
LDA #0
STA (PTR),Y
INY
CPY #38
BCC.S clearwagoncol
JSR nextrow
DEX
BNE.S clearwagonrow
RTS
wagonmove:
LDA #9
STA wagoncol
wagonframe:
JSR clearwagon
JSR drawwagon
LDA RTC
STA tick
wagonwait:
LDA RTC
SEC
SBC tick
CMP #5
BCC.S wagonwait
INC wagoncol
INC wagoncol
LDA wagoncol
CMP #21
BCC.S wagonframe
RTS
wagonfont:
.byte 0,1,3,15,8,24,56,56
.byte 0,255,255,255,64,64,64,64
.byte 0,255,255,255,4,4,4,4
.byte 0,128,192,240,16,24,28,28
.byte 0,0,0,0,0,0,4,2
.byte 0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,3
.byte 0,128,64,32,48,121,252,254
.byte 0,8,16,96,128,0,0,0
.byte 56,56,56,56,24,127,127,127
.byte 64,64,64,64,64,255,255,255
.byte 4,4,4,4,4,255,255,255
.byte 28,28,28,28,24,255,255,255
.byte 1,0,0,0,0,0,0,0
.byte 1,143,127,127,255,255,127,63
.byte 255,255,255,255,255,255,255,255
.byte 199,255,255,255,255,255,255,255
.byte 250,255,255,255,255,254,248,192
.byte 0,240,240,240,240,0,0,0
.byte 127,127,25,31,25,13,15,3
.byte 255,255,48,240,48,96,224,128
.byte 255,255,6,7,6,3,3,0
.byte 255,255,76,252,76,88,248,224
.byte 255,0,0,0,0,0,0,0
.byte 255,25,24,16,48,48,48,0
.byte 255,255,48,48,48,24,24,0
.byte 249,217,24,16,48,48,48,0
.byte 128,128,192,192,192,96,96,0
.byte 0,0,0,0,0,0,0,0
scorecalc:
JSR loadending
JMP scorecalcimpl
pointshealth:
.word 0
pointssupply:
.word 0
pointscash:
.word 0
placelo:
.byte <str110,<str111,<str112,<str113,<str114,<str115,<str116,<str117,<str118,<str119,<str120,<str121,<str122,<str123,<str124,<str125,<str126,<wallaname
placehi:
.byte >str110,>str111,>str112,>str113,>str114,>str115,>str116,>str117,>str118,>str119,>str120,>str121,>str122,>str123,>str124,>str125,>str126,>wallaname
desclo:
.byte <str127,<str128,<str129,<str130,<str131,<str132,<str133,<str134,<str135,<str136,<str137,<str138,<str139,<str140,<str141,<str142,<str143,<walladesc
deschi:
.byte >str127,>str128,>str129,>str130,>str131,>str132,>str133,>str134,>str135,>str136,>str137,>str138,>str139,>str140,>str141,>str142,>str143,>walladesc
pacelo:
.byte <str144,<str145,<str146,<str147
pacehi:
.byte >str144,>str145,>str146,>str147
ratlo:
.byte <str144,<str148,<str149,<str150
rathi:
.byte >str144,>str148,>str149,>str150
weatherlo:
.byte <str151,<str152,<str153,<str154
weatherhi:
.byte >str151,>str152,>str153,>str154
distance:
.byte 102,83,119,250,86,190,102,125,162,144,57,182,114,160,125,100,0,120
types:
.byte 1,2,2,1,0,1,0,0,1,2,0,1,2,1,0,0,0,1
; Integer mileage approximation to the Apple II pace/oxen model.
; The existing snow/health model remains unchanged until the next pass.
calcstep:
LDX pace
LDA place
CMP #5
BCS.S stepwest
LDA speeds,X
JMP stepset
stepwest:
LDA westspeeds,X
stepset:
STA step
LDA oxen
CMP #4
BCS.S travweather
TAX
LDA #0
CPX #0
BEQ.S stepproduct
stepmul:
CLC
ADC step
DEX
BNE.S stepmul
stepproduct:
LSR A
LSR A
STA step
travweather:
; Each ill survivor costs approximately 10 percent of the base speed.
LDA step
LDX #0
stepdiv:
CMP #10
BCC.S stepdivdone
SEC
SBC #10
INX
BNE.S stepdiv
stepdivdone:
STX harm
LDX #4
stepsick:
LDA health,X
BEQ.S stepsicknext
LDA illness,X
BEQ.S stepsicknext
LDA step
SEC
SBC harm
STA step
stepsicknext:
DEX
BPL.S stepsick
LDA snowpack
CMP #20
BCS.S stepsnowhalf
CMP #10
BCC.S stepdone
LDA step
LSR A
LSR A
STA harm
LDA step
SEC
SBC harm
STA step
JMP stepdone
stepsnowhalf:
LSR step
stepdone:
; Permit progress with a single ox, despite integer truncation in snow.
LDA oxen
BEQ.S stepreturn
LDA pace
BEQ.S stepreturn
LDA step
BNE.S stepreturn
INC step
stepreturn:
RTS
speeds:
.byte 0,20,30,40
westspeeds:
.byte 0,12,18,24
monthdays:
.byte 31,31,28,31,30,31,30,31,31,30,31,30,31,31,31,31
namelo:
.byte <name0,<name1,<name2,<name3,<name4
namehi:
.byte >name0,>name1,>name2,>name3,>name4
name0:
.byte 76,101,97,100,101,114,0,0,0
name1:
.byte 65,110,110,97,0,0,0,0,0
name2:
.byte 74,97,109,101,115,0,0,0,0
name3:
.byte 77,97,114,121,0,0,0,0,0
name4:
.byte 84,104,111,109,97,115,0,0,0
money:
.word 0
food:
.word 0
miles:
.word 0
days:
.word 0
eventptr:
.word 0
strptr:
.word 0
nval:
.word 0
divisor:
.word 0
score:
.word 0
scoretemp:
.word 0
profession:
.byte 0
oxen:
.byte 0
ammo:
.word 0
clothes:
.byte 0
spares:
.byte 0
pace:
.byte 0
ration:
.byte 0
place:
.byte 0
remain:
.byte 0
month:
.byte 0
day:
.byte 0
weather:
.byte 0
alive:
.byte 0
loc:
.byte 0
person:
.byte 0
nameidx:
.byte 0
tempchar:
.byte 0
idx:
.byte 0
digitpos:
.byte 0
leading:
.byte 0
digit:
.byte 0
depth:
.byte 0
turns:
.byte 0
step:
.byte 0
need:
.byte 0
starving:
.byte 0
harm:
.byte 0
target:
.byte 0
direction:
.byte 0
frames:
.byte 0
tick:
.byte 0
wagoncol:
.byte 0
glyph:
.byte 0
glyphleft:
.byte 0
edition:
.byte 0
eventflag:
.byte 0
sceneactive:
.byte 0
animtick:
.byte 0
animphase:
.byte 0
txtcol:
.byte 0
txtmargin:
.byte 0
txtinverse:
.byte 0
oldlistlo:
.byte 0
oldlisthi:
.byte 0
oldfont:
.byte 0
oldpf0:
.byte 0
oldpf3:
.byte 0
oldpf2:
.byte 0
olddlilo:
.byte 0
olddlihi:
.byte 0
iconcol:
.byte 0
scenehealth:
.byte 0
sceneindex:
.byte 0
scenerows:
.byte 0
health:
.fill 5
str0:
.text '\n\n\n          SELECT GAME MODE\n\n 1. The Oregon Trail:\n    1985 Graphical Edition\n\n 2. The Oregon Trail:\n    1978 Mainframe Edition\n\n 3. The Oregon Trail:\n    A History of the Video Game\n\nChoose 1, 2 or 3.  v1.0     '
str1:
.text '\n       THE OREGON TRAIL\n'
str2:
.text ''
str3:
.text '       GRAPHICAL GAME\n'
str4:
.text '\n          INDEPENDENCE, 1848\n\nA journey of roughly 2,000 miles.\nLead five pioneers across the plains,\nmountains and rivers to Oregon.\n\nChoose your occupation:\n\n 1. Banker       $1600\n 2. Carpenter    $800\n 3. Farmer       $400\n\n 4. Instructions\n 5. Select game mode\n'

str6:
.text ''
str7:
.text 'Automatic travel. RETURN pauses.\n'
str8:
.text 'Buy food, oxen, clothes, ammunition\nand spare parts at stores.\nHunt when between landmarks.\nUse rest to recover party health.\nFaster pace increases risk; poorer\nrations weaken the party.\nCross rivers carefully. Try to reach\nOregon before winter.\n\nPress a key.'
str9:
.text 'Prepare your wagon for the journey.'
str10:
.text 'NAME YOUR PARTY\n\nEnter up to 8 letters per person.\nRETURN keeps a default name.\n\n'
str11:
.text ': '
str12:
.text '\n'
str13:
.text 'WHEN WILL YOU DEPART?\n\n1. March\n2. April\n3. May\n4. June\n5. July\n'
str14:
.text '          THE OREGON TRAIL\n'
str15:
.text ''
str16:
.text ''
str17:
.text '/'
str18:
.text ''
str19:
.text ''
str20:
.text ''
str21:
.text ''
str22:
.text ''
str23:
.text ''
str24:
.text ''
str25:
.text ''
str26:
.text ''
str27:
.text ''
str28:
.text ''
str29:
.text 'Miles travelled: '
str30:
.text 'Date: '
str31:
.text ''
str32:
.text '\n\n1. Continue on trail\n2. Check supplies\n3. Look at map\n4. Change pace\n5. Change food rations\n6. Stop to rest\n7. Attempt to trade\n'
str33:
.text '8. Look around\n'
str34:
.text '8. Hunt for food\n'
str35:
.text '0. Talk to people\nQ. Abandon journey\nWhat is your choice? '
str36:
.text 'Abandon this journey? Y/N\n'
str37:
.text 'PARTY AND SUPPLIES\n\n'
str38:
.text '/100'
str39:
.text 'DECEASED'
str40:
.text 'Food (lb): '
str41:
.text 'Oxen: '
str42:
.text 'Ammunition: '
str43:
.text 'Clothing sets: '
str44:
.text 'Spare parts: '
str45:
.text 'Cash: $'
str46:
.text '\nPress a key.'
str48:
.text '\nSET DAILY RATIONS (PER PERSON)\n1. Bare bones  1 lb\n2. Meager      2 lb\n3. Filling     3 lb\n4. Keep current rations\n'
str49:
.text ''
str50:
.text ''
str51:
.text ''
str52:
.text ''
str53:
.text ''
str54:
.text ''
str55:
.text ''
str56:
.text '1 ox for 3 outfits...\nY/N'
.fill 3
str57:
.text 'You accepted the offer.'
.fill 9
str58:
.text 'No suitable trade was made.'
str59:
.text '\n\n'
str60:
.text '\n\nPress a key.'
str61:
.text 'You are between landmarks.'
str62:
.text 'You need an ox before travelling.'
str63:
.text 'RIVER CROSSING\n\n'
str64:
.text 'Depth (feet): '
str65:
.text '\n1. Ford the river\n2. Caulk wagon and float\n'
str66:
.text 'You cannot afford the ferry.'
ferrytext:
.text '3. Ferry ($5)\n'
guidetext:
.text '3. Guide (2 sets of clothes)\n'
riverwaittext:
.text '4. Wait one day\n5. Return\n'
ferrywaitdays:
.byte 0
str66a:
.text 'The ferry operator says:\n\n"It is going to be '
str66b:
.text ' days. Do you want to wait?"\n\nY/N'
str67:
.text 'Wagon swamped! Supplies were lost.'
str68:
.text 'You crossed the river safely.'
str69:
.text 'Your wagon continues west.'
str70:
.text 'You reached the next landmark.'
str71:
.text '             DATE: '
str72:
.text ' '
str73:
.text ', '
str74:
.text '          WEATHER: '
str75:
.text '           HEALTH: '
str76:
.text 'VERY POOR\n'
str77:
.text 'GOOD\n'
str78:
.text 'FAIR\n'
str79:
.text 'POOR\n'
str80:
.text '             FOOD: '
str81:
.text ' POUNDS\n'
str82:
.text '    NEXT LANDMARK: '
str83:
.text ' MILES\n'
str84:
.text '   MILES TRAVELED: '
str85:
.text ' MILES'
str86:
.text 'Your party rested.'
str87:
.text 'A party member has fallen ill.'
str88:
.text 'A spare part was used.'
str89:
.text 'Wagon broken. Trade for a spare.'
str90:
.text 'Some of your food spoiled.'
str91:
.text 'HUNTING ON THE TRAIL\n\nMove with joystick 1.\nHold FIRE to aim; release to move.\nSPACE also fires. ESC ends the hunt.\n\nRabbit: 20 lb   Deer: 60 lb\nBison/Bear: 200 lb   Limit: 100 lb\nEach shot costs one bullet.\nHunting costs one day.\n\nPress SPACE to hunt.\nPress RETURN to go back.'
str92:
.text ''
str93:
.text ''
str94:
.text ''
str95:
.text 'Your party returned from hunting.'
str96:
.text 'Hunting module could not load.'
str97:
.text 'Hunt between landmarks, not in town.'
str98:
.text 'You need ammunition to hunt.'

str99:
.text 'THE ROUTE WEST\n\n'
str100:
.text '> '
str101:
.text '  '
str102:
.text 'JOURNEY COMPLETE\n\nYour entire party has perished.\n\n'
str103:
.text 'Days on trail: '
str104:
.text 'Survivors: '
str105:
.text 'Cash remaining: $'
str106:
.text 'Journey score: '
str107:
.text '\nPress a key to play again.'
str108:
.text 'JOURNEY COMPLETE\n\nWinter has closed the mountain trail.\n\n'
str109:
.text 'JOURNEY COMPLETE\n\nYou reached the Willamette Valley!\n\n'
str110:
.text 'Independence'
str111:
.text 'Kansas River'
str112:
.text 'Big Blue River'
str113:
.text 'Fort Kearny'
str114:
.text 'Chimney Rock'
str115:
.text 'Fort Laramie'
str116:
.text 'Independence Rock'
str117:
.text 'South Pass'
str118:
.text 'Fort Bridger'
str119:
.text 'Green River'
str120:
.text 'Soda Springs'
str121:
.text 'Fort Hall'
str122:
.text 'Snake River'
str123:
.text 'Fort Boise'
str124:
.text 'Blue Mountains'
str125:
.text 'The Dalles'
str126:
.text 'Willamette Valley'
str127:
.text 'Stock your wagon here before\ndeparture.'
str128:
.text 'A broad river crossing on the plains.'
str129:
.text 'Check the depth before crossing.'
str130:
.text 'A military post and supply stop.'
str131:
.text 'A prominent stone spire marks the\nroute.'
str132:
.text 'A major trading and supply post.'
str133:
.text 'Travellers carved names into this\nrock.'
str134:
.text 'A broad pass through the Rockies.'
str135:
.text 'A trading post in the high country.'
str136:
.text 'A crossing with strong currents.'
str137:
.text 'Mineral springs mark this resting\npoint.'
str138:
.text 'A trading post along the Snake River.'
str139:
.text 'A difficult river to cross safely.'
str140:
.text 'A trading post near the Snake River.'
str141:
.text 'Steep grades challenge exhausted oxen.'
str142:
.text 'The Columbia River lies to the west.'
str143:
.text 'Fertile valley at the end of the\ntrail.'
str144:
.text ''
str145:
.text 'Steady'
str146:
.text 'Hard'
str147:
.text 'Grueling'
str148:
.text 'Bare'
str149:
.text 'Meager'
str150:
.text 'Filling'
str151:
.text 'Fair'
str152:
.text 'Warm'
str153:
.text 'Rain'
str154:
.text 'Snowy'

mattstore:
JSR sceneexit
LDX #13
LDA #0
mattzero:
STA cart,X
DEX
BPL.S mattzero
STA mattidx
STA mattguided
; cash budget in nickel units, up to 32000
STA mattbudget
STA mattbudget+1
LDX #20
mattbudgetloop:
CLC
LDA mattbudget
ADC money
STA mattbudget
LDA mattbudget+1
ADC money+1
STA mattbudget+1
DEX
BNE.S mattbudgetloop
CLC
LDA mattbudget
ADC cashfrac
STA mattbudget
LDA mattbudget+1
ADC #0
STA mattbudget+1
LDX place
LDA mattmarkup,X
STA mattfactor
LDA place
BNE.S mattsummary
LDA mattvisited
BNE.S mattsummary
LDA #1
STA mattvisited
STA mattguided
JSR clear
JSR mattsummarydisplay
LDA #<mstr0
LDX #>mstr0
JSR print
JSR mattcash
LDA #<mstr1
LDX #>mstr1
JSR print
JSR key
JMP mattedit
mattsummary:
JSR mattfontoff
JSR clear
JSR mattsummarydisplay
JSR matttotal
LDA #<mstr2
LDX #>mstr2
JSR print
LDA matttotalval
LDX matttotalval+1
JSR mattdollars
LDA #<mstr3
LDX #>mstr3
JSR print
JSR mattcash
LDA #<mstr4
LDX #>mstr4
JSR print
LDA #<mstr5
LDX #>mstr5
JSR print
LDA cart+0
LDX cart+1
JSR number
LDA #0
JSR mattlineprice
LDA #<mstr6
LDX #>mstr6
JSR print
LDA #<mstr7
LDX #>mstr7
JSR print
LDA cart+2
LDX cart+3
JSR number
LDA #1
JSR mattlineprice
LDA #<mstr6
LDX #>mstr6
JSR print
LDA #<mstr8
LDX #>mstr8
JSR print
LDA cart+4
LDX cart+5
JSR number
LDA #2
JSR mattlineprice
LDA #<mstr6
LDX #>mstr6
JSR print
LDA #<mstr9
LDX #>mstr9
JSR print
LDA cart+6
LDX cart+7
JSR number
LDA #3
JSR mattlineprice
LDA #<mstr6
LDX #>mstr6
JSR print
LDA #<mstr10
LDX #>mstr10
JSR print
LDA #4
STA mattidx
JSR mattprice
LDA mattunit
LDX mattunit+1
JSR mattdollars
LDA #<mstr11
LDX #>mstr11
JSR print
LDA cart+8
LDX #0
JSR number
LDA #<mstr12
LDX #>mstr12
JSR print
LDA cart+10
LDX #0
JSR number
LDA #<mstr13
LDX #>mstr13
JSR print
LDA cart+12
LDX #0
JSR number
LDA #<mstr6
LDX #>mstr6
JSR print
LDA #<mstr14
LDX #>mstr14
JSR print
JSR key
CMP #54
BEQ mattpay
CMP #49
BCC mattsummary
CMP #54
BCS mattsummary
SEC
SBC #49
STA mattidx
JMP mattedit
mattedit:
JSR mattfontoff
JSR clear
LDA #0
STA mattsummarymode
JSR mattvisualstart
JSR mattheading
LDA #5
LDX #8
JSR mattpos
matteditad:
LDX mattidx
LDA mattadlo,X
PHA
LDA mattadhi,X
TAX
PLA
JSR print
JSR mattprice
LDA mattunit
LDX mattunit+1
JSR mattdollars
LDA mattvisual
BEQ.S matteditplain
JSR mattprompt
JMP matteditread
matteditplain:
LDA #<mstr15
LDX #>mstr15
JSR print
JSR matttotal
LDA matttotalval
LDX matttotalval+1
JSR mattdollars
LDA #<mstr16
LDX #>mstr16
JSR print
LDA mattidx
ASL A
TAY
LDA cart+1,Y
TAX
LDA cart,Y
JSR number
LDA #<mstr17
LDX #>mstr17
JSR print
matteditread:
JSR mattread
LDA mattcancel
BNE mattnext
; save current order, check qty cap including existing inventory
LDX mattidx
LDA mattlimitlo,X
STA mattlimit
LDA mattlimithi,X
STA mattlimit+1
LDA mattidx
BEQ.S mattcapox
CMP #1
BEQ.S mattcapfood
CMP #2
BEQ.S mattcapclothes
CMP #3
BEQ.S mattcapammo
SEC
SBC #4
TAX
LDA wheels,X
JMP mattcapbyte
mattcapox:
LDA place
BEQ.S mattcapoxstart
LDA #10
STA mattlimit
mattcapoxstart:
LDA oxen
CLC
ADC #1
LSR A
JMP mattcapbyte
mattcapfood:
LDA food
LDX food+1
JMP mattcapsub
mattcapclothes:
LDA clothes
JMP mattcapbyte
mattcapammo:
; 2000 bullets / 20, ceiling to avoid exceeding cap
LDA ammo
STA matttmp
LDA ammo+1
STA matttmp+1
LDX #0
mattboxdiv:
LDA matttmp+1
BNE.S mattboxsub
LDA matttmp
CMP #20
BCC.S mattboxend
mattboxsub:
SEC
LDA matttmp
SBC #20
STA matttmp
LDA matttmp+1
SBC #0
STA matttmp+1
INX
JMP mattboxdiv
mattboxend:
LDA matttmp
BEQ.S mattboxround
INX
mattboxround:
TXA
mattcapbyte:
LDX #0
mattcapsub:
STA matttmp
STX matttmp+1
SEC
LDA mattlimit
SBC matttmp
STA mattlimit
LDA mattlimit+1
SBC matttmp+1
STA mattlimit+1
BCC.S mattinvalid
LDA mattinput+1
CMP mattlimit+1
BCC.S mattvalid
BNE.S mattinvalid
LDA mattlimit
CMP mattinput
BCC.S mattinvalid
mattvalid:
LDA mattidx
ASL A
TAX
LDA cart,X
STA mattold
LDA cart+1,X
STA mattold+1
LDA mattinput
STA cart,X
LDA mattinput+1
STA cart+1,X
JSR matttotal
LDA matttotalval+1
CMP mattbudget+1
BCC mattnext
BNE.S matttooexpensive
LDA mattbudget
CMP matttotalval
BCS mattnext
matttooexpensive:
LDA mattidx
ASL A
TAX
LDA mattold
STA cart,X
LDA mattold+1
STA cart+1,X
LDA #<mstr18
LDX #>mstr18
JMP mattwarning
mattinvalid:
LDA #<mstr19
LDX #>mstr19
mattwarning:
LDY mattvisual
BEQ.S mattwarningplain
PHA
TXA
PHA
LDA #21
LDX #8
JSR mattpos
PLA
TAX
PLA
CLC
ADC #1
BCC.S mattwarningtext
INX
mattwarningtext:
JSR print
LDA #23
LDX #8
JSR mattpos
LDA #<mattwarnkey
LDX #>mattwarnkey
JSR print
JSR key
; erase just the warning lines and the rejected input, preserving artwork.
LDA #21
JSR mattwarnclear
LDA #23
JSR mattwarnclear
LDA #13
LDX #10
JSR mattpos
LDY #10
LDA #0
mattclearentry:
STA (TXT),Y
INY
CPY #14
BCC.S mattclearentry
JMP matteditread
mattwarnclear:
LDX #8
JSR mattpos
LDY #8
LDA #0
mattwarnloop:
STA (TXT),Y
INY
CPY #40
BCC.S mattwarnloop
RTS
mattwarnkey:
.text 'PRESS A KEY TO TRY AGAIN.'
mattwarningplain:
JSR print
mattretry:
LDA #<mstr20
LDX #>mstr20
JSR print
JSR key
JMP mattedit
mattnext:
LDA mattguided
BNE.S mattadvance
LDA mattidx
CMP #4
BCC mattsummary
mattadvance:
INC mattidx
LDA mattidx
CMP #7
BCC mattedit
LDA #0
STA mattguided
JMP mattsummary
mattpay:
; No charges until confirmed. Keep existing oxen if already owned.
LDA place
BNE.S mattconfirm
LDA cart
ORA oxen
BNE.S mattconfirm
LDA #20
LDX #8
JSR mattpos
LDA #<mstr21
LDX #>mstr21
JSR print
JSR key
JMP mattsummary
mattconfirm:
LDA #21
LDX #8
JSR mattpos
LDA #<mstr22
LDX #>mstr22
JSR print
JSR key
CMP #89
BEQ.S mattcommit
CMP #121
BNE mattsummary
mattcommit:
JSR mattfontoff
JSR matttotal
SEC
LDA mattbudget
SBC matttotalval
STA mattvalue
LDA mattbudget+1
SBC matttotalval+1
STA mattvalue+1
JSR mattdivide
LDA mattquot
STA money
LDA mattquot+1
STA money+1
LDA mattvalue
STA cashfrac
LDA cart
ASL A
CLC
ADC oxen
STA oxen
CLC
LDA food
ADC cart+2
STA food
LDA food+1
ADC cart+3
STA food+1
CLC
LDA clothes
ADC cart+4
STA clothes
LDX cart+6
BEQ.S mattammoend
mattammoloop:
CLC
LDA ammo
ADC #20
STA ammo
LDA ammo+1
ADC #0
STA ammo+1
DEX
BNE.S mattammoloop
mattammoend:
CLC
LDA wheels
ADC cart+8
STA wheels
CLC
LDA spares
ADC cart+8
STA spares
CLC
LDA axles
ADC cart+10
STA axles
CLC
LDA spares
ADC cart+10
STA spares
CLC
LDA tongues
ADC cart+12
STA tongues
CLC
LDA spares
ADC cart+12
STA spares
JSR wagonloading
JMP main
mattsummarydisplay:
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
BNE.S mattforthead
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
.text 'TRAIL SUPPLY STORE'
mattcash:
LDA money
LDX money+1
JSR number
LDA cashfrac
JMP mattcents
mattprice:
; base unit values at 25% of Matt price, multiplied by fort factor (4..9)
LDX mattidx
LDA mattbaselo,X
STA matttmp
LDA mattbasehi,X
STA matttmp+1
LDA #0
STA mattunit
STA mattunit+1
LDX mattfactor
mattpriceloop:
CLC
LDA mattunit
ADC matttmp
STA mattunit
LDA mattunit+1
ADC matttmp+1
STA mattunit+1
DEX
BNE.S mattpriceloop
RTS
matttotal:
LDA mattidx
PHA
LDA #0
STA mattidx
STA matttotalval
STA matttotalval+1
matttotitem:
JSR mattprice
LDA mattidx
ASL A
TAX
LDA cart,X
STA mattqty
LDA cart+1,X
STA mattqty+1
matttotloop:
LDA mattqty
ORA mattqty+1
BEQ.S matttotnext
CLC
LDA matttotalval
ADC mattunit
STA matttotalval
LDA matttotalval+1
ADC mattunit+1
STA matttotalval+1
BCS.S mattbilloverflow
SEC
LDA mattqty
SBC #1
STA mattqty
LDA mattqty+1
SBC #0
STA mattqty+1
JMP matttotloop
matttotnext:
INC mattidx
LDA mattidx
CMP #7
BCC.S matttotitem
PLA
STA mattidx
RTS
mattbilloverflow:
; Saturate the bill on 16-bit nickel overflow so it cannot wrap below budget.
LDA #255
STA matttotalval
STA matttotalval+1
PLA
STA mattidx
RTS
mattdollars:
STA mattvalue
STX mattvalue+1
JSR mattdivide
LDA mattquot
LDX mattquot+1
JSR number
LDA mattvalue
JMP mattcents
mattdivide:
LDA #0
STA mattquot
STA mattquot+1
mattdivloop:
LDA mattvalue+1
BNE.S mattdivsub
LDA mattvalue
CMP #20
BCC.S mattdivend
mattdivsub:
SEC
LDA mattvalue
SBC #20
STA mattvalue
LDA mattvalue+1
SBC #0
STA mattvalue+1
INC mattquot
BNE.S mattdivloop
INC mattquot+1
JMP mattdivloop
mattdivend:
RTS
mattcents:
STA mattcenttmp
LDA #46
JSR put
LDA mattcenttmp
LSR A
CLC
ADC #48
JSR put
LDA mattcenttmp
AND #1
BEQ.S mattcentzero
LDA #53
JMP put
mattcentzero:
LDA #48
JMP put
mattread:
LDA #0
STA mattinput
STA mattinput+1
STA mattdigits
STA mattcancel
mattreadloop:
JSR key
CMP #27
BEQ.S mattreadend
CMP #13
BEQ.S mattreadend
CMP #10
BEQ.S mattreadend
CMP #125
BEQ.S mattreadend
CMP #126
BEQ.S mattbackspace
CMP #8
BEQ.S mattbackspace
CMP #48
BCC.S mattreadloop
CMP #58
BCS.S mattreadloop
LDX mattdigits
CPX #4
BCS.S mattreadloop
STA mattkeys,X
INC mattdigits
JSR put
JMP mattreadloop
mattbackspace:
LDA mattdigits
BEQ.S mattreadloop
DEC mattdigits
LDA #126
JSR put
JMP mattreadloop
mattreadend:
LDA mattdigits
BNE.S mattparse
INC mattcancel
RTS
mattparse:
LDA #0
STA mattparseidx
mattparseloop:
LDA mattinput
STA matttmp
LDA mattinput+1
STA matttmp+1
LDA #0
STA mattinput
STA mattinput+1
LDX #10
mattmul10:
CLC
LDA mattinput
ADC matttmp
STA mattinput
LDA mattinput+1
ADC matttmp+1
STA mattinput+1
DEX
BNE.S mattmul10
LDX mattparseidx
LDA mattkeys,X
SEC
SBC #48
CLC
ADC mattinput
STA mattinput
LDA mattinput+1
ADC #0
STA mattinput+1
INC mattparseidx
LDA mattparseidx
CMP mattdigits
BCC.S mattparseloop
RTS
mattpartsline:
LDA #<mstr25
LDX #>mstr25
JSR print
LDA wheels
LDX #0
JSR number
LDA #<mstr26
LDX #>mstr26
JSR print
LDA axles
LDX #0
JSR number
LDA #<mstr27
LDX #>mstr27
JSR print
LDA tongues
LDX #0
JSR number
RTS
mattad0:
.text 'A TEAM OF OXEN PULLS YOUR\nWAGON. I RECOMMEND 3 YOKE\n(6 OXEN). EACH YOKE IS $'
mattad1:
.text 'YOU WILL NEED FOOD FOR FIVE\nPEOPLE. I RECOMMEND AT LEAST\n200 POUNDS PER PERSON.\nEACH POUND IS $'
mattad2:
.text "YOU'LL NEED WARM CLOTHING IN\nTHE MOUNTAINS. I RECOMMEND\nAT LEAST 2 SETS OF CLOTHES\nPER PERSON. EACH SET IS $"
mattad3:
.text 'YOU CAN HUNT ALONG THE TRAIL.\nA BOX CONTAINS 20 BULLETS.\nEACH BOX IS $'
mattad4:
.text 'WAGON WHEELS CAN BREAK.\nKEEP A SPARE OR TWO.\nEACH WHEEL IS $'
mattad5:
.text 'A BROKEN AXLE CAN STOP YOUR\nWAGON. KEEP A SPARE OR TWO.\nEACH AXLE IS $'
mattad6:
.text 'THE TONGUE LINKS THE WAGON\nTO THE TEAM. TAKE A SPARE.\nEACH TONGUE IS $'
mattadlo:
.byte <mattad0,<mattad1,<mattad2,<mattad3,<mattad4,<mattad5,<mattad6
mattadhi:
.byte >mattad0,>mattad1,>mattad2,>mattad3,>mattad4,>mattad5,>mattad6
mattmarkup:
.byte 4,4,4,5,4,6,4,4,7,4,4,8,4,9,4,4,4,10
mattbaselo:
.byte 200,1,50,10,50,50,50
mattbasehi:
.byte 0,0,0,0,0,0,0
mattlimitlo:
.byte 9,208,99,99,3,3,3
mattlimithi:
.byte 0,7,0,0,0,0,0
cashfrac:
.byte 0
wheels:
.byte 0
axles:
.byte 0
tongues:
.byte 0
mattvisited:
.byte 0
mattidx:
.byte 0
mattguided:
.byte 0
mattfactor:
.byte 0
mattcancel:
.byte 0
mattdigits:
.byte 0
mattparseidx:
.byte 0
mattcenttmp:
.byte 0
mattbudget:
.word 0
mattunit:
.word 0
matttmp:
.word 0
matttotalval:
.word 0
mattqty:
.word 0
mattinput:
.word 0
mattlimit:
.word 0
mattold:
.word 0
mattvalue:
.word 0
mattquot:
.word 0
mattkeys:
.fill 4
cart:
.fill 14
mstr0:
.text '\nMATT: I CAN HELP YOU OUTFIT\nYOUR WAGON FOR THE JOURNEY.\n\nCHOOSE OXEN, FOOD, CLOTHES,\nBULLETS AND WAGON PARTS.\n\nYOUR CASH: $'
mstr1:
.text '\n\nPRESS RETURN TO BEGIN.'
mstr2:
.text '\nYOUR BILL SO FAR: $'
mstr3:
.text '\nCASH AVAILABLE:  $'
mstr4:
.text '\nQTY @ UNIT / LINE TOTAL ($)\n'
mstr5:
.text '1. OX YOKE '
mstr6:
.text '\n'
mstr7:
.text '2. FOOD LB '
mstr8:
.text '3. CLOTHES '
mstr9:
.text '4. AMMO BOX '
mstr10:
.text '5. PARTS EACH $'
mstr11:
.text '\n   WHEELS '
mstr12:
.text '  AXLES '
mstr13:
.text '\n   TONGUES '
mstr14:
.text '\n6. PAY BILL AND LEAVE\n\nCHANGE ITEM (1-5), OR 6: '
mstr15:
.text '\n\n\n\n\n\n\n\nBILL SO FAR: $'
mstr16:
.text '\nCURRENT ORDER: '
mstr17:
.text '\n\nENTER QUANTITY (RETURN TO KEEP):\n> '
mstr18:
.text '\nTHAT IS MORE THAN YOU CAN AFFORD.'
mstr19:
.text '\nTHAT QUANTITY WILL NOT FIT.'
mstr20:
.text '\nPRESS A KEY.'
mstr21:
.text '\nYOU NEED OXEN FOR YOUR WAGON.\nPRESS A KEY.'
mstr22:
.text '\nPAY THIS BILL? (Y/N) '
mstr23:
.text "        MATT'S GENERAL STORE\n       INDEPENDENCE, MISSOURI\n"
mstr24:
.text '           SUPPLY STORE\n'
mstr25:
.text '\n  WHEELS '
mstr26:
.text ' AXLES '
mstr27:
.text ' TONGUES '


mattfontoff:
LDA mattvisual
BEQ.S mattfontnormal
LDA #$40
STA $D40E
JSR pmoff
LDA mattolddma
STA $022F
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
LDA $022F
STA mattolddma
LDA #0
STA $022F
STA $D400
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
LDA $E000,X
STA $8400,X
STA $9400,X
LDA $E100,X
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
BNE.S mattinitloop
LDX #0
mattupcopy1:
LDA mattupper,X
STA $8600,X
LDA mattsummarymode
BEQ.S mattlowernative1
LDA mattlowhires,X
JMP mattlowerwrite1
mattlowernative1:
LDA mattlower,X
mattlowerwrite1:
STA $9600,X
INX
BNE.S mattupcopy1
LDX #0
mattupcopy2:
LDA mattupper+256,X
STA $8700,X
INX
CPX #176
BCC.S mattupcopy2
LDX #0
mattlowcopy:
LDA mattsummarymode
BEQ.S mattlowernative2
LDA mattlowhires+256,X
JMP mattlowerwrite2
mattlowernative2:
LDA mattlower+256,X
mattlowerwrite2:
STA $9700,X
INX
CPX #80
BCC.S mattlowcopy
; green rules use glyph 127 in header font, no extra palette bands in art.
LDX #7
LDA #0
mattruleclear:
STA $9BF8,X
DEX
BPL.S mattruleclear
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
BCC.S mattrule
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
AND #127
STA (PTR),Y
INX
INY
CPY #6
BCC.S mattupcol
JSR nextrow
CPX #54
BCC.S mattuprow
LDA #<$8E30
STA @PTR
LDA #>$8E30
STA @PTR+1
LDX #0
mattlowrow:
LDY #0
mattlowcol:
LDA mattlowmap,X
PHA
LDA mattsummarymode
BEQ.S mattlowcolor
PLA
AND #127
JMP mattlowwrite
mattlowcolor:
PLA
mattlowwrite:
STA (PTR),Y
INX
INY
CPY #6
BCC.S mattlowcol
JSR nextrow
CPX #42
BCC.S mattlowrow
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
BCC.S mattitemcol
JSR nextrow
DEX
BNE.S mattitemrow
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
LDY #0
mattcopyloop:
LDA mattcopylen
ORA mattcopylen+1
BEQ.S mattcopydone
LDA (SRC),Y
STA (PTR),Y
INC @SRC
BNE.S mattcopyinc
INC @SRC+1
mattcopyinc:
INC @PTR
BNE.S mattcopydec
INC @PTR+1
mattcopydec:
LDA mattcopylen
BNE.S mattcopydeclo
DEC mattcopylen+1
mattcopydeclo:
DEC mattcopylen
JMP mattcopyloop
mattcopydone:
LDX #0
mattdlcopy:
LDA mattdl,X
STA $8800,X
INX
CPX #32
BCC.S mattdlcopy
LDA mattsummarymode
BEQ.S mattdlready
LDX #19
mattdlsummary:
LDA #2
STA $8800,X
INX
CPX #25
BCC.S mattdlsummary
LDA #$82
STA $8818
STA $8819
mattdlready:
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
JSR mattportraitpm
LDA #1
STA mattvisual
LDA mattolddma
ORA #$18
STA $022F
; Wait for OS VBI to apply new display list before enabling its DLIs.
LDA RTC
STA mattvbitick
mattvbiwait:
LDA RTC
CMP mattvbitick
BEQ.S mattvbiwait
LDA #$C0
STA $D40E
RTS
; All body colors remain constant; only the font bank changes halfway.
; Last scanline interrupt is synchronized before the next row.
mattdlitop:
PHA
STA $D40A
LDA #$3A
STA $D012
STA $D013
STA $D014
LDA #$84
STA $D409
LDA #0
STA $D018
LDA #<mattwaistdli
STA $0200
LDA #>mattwaistdli
STA $0201
PLA
RTI
mattwaistdli:
PHA
STA $D40A
LDA #$36
STA $D012
STA $D013
LDA #<mattrestoreface
STA $0200
LDA #>mattrestoreface
STA $0201
PLA
RTI
mattrestoreface:
PHA
STA $D40A
LDA #$3A
STA $D012
STA $D013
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
LDA mattsummarymode
BNE.S mattmiddletext
LDA #$3A
STA $D016
LDA #$36
STA $D018
LDA #<mattdlibottom
STA $0200
LDA #>mattdlibottom
STA $0201
PLA
RTI
mattmiddletext:
LDA #$9A
STA $D012
STA $D013
STA $D014
LDA #<mattshoesdli
STA $0200
LDA #>mattshoesdli
STA $0201
PLA
RTI
mattshoesdli:
PHA
STA $D40A
LDA #$36
STA $D012
STA $D013
STA $D014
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
; PMG tint masks over the high-resolution portrait only; item graphics unchanged.
mattportraitpm:
LDA $026F
STA pmoldprior
LDX #3
mattsavepm:
LDA $02C0,X
STA pmoldcolors,X
DEX
BPL.S mattsavepm
LDA #0
TAX
mattclearpm:
STA $1C00,X
STA $1D00,X
STA $1E00,X
STA $1F00,X
INX
BNE.S mattclearpm
LDX #0
mattpmmasks:
LDA mattmask,X
STA $1C38,X
LDA mattmask+72,X
STA $1D38,X
LDA mattmask+144,X
STA $1E38,X
LDA mattbluepm,X
STA $1F38,X
INX
CPX #72
BCC.S mattpmmasks
LDA mattsummarymode
BEQ.S mattpmready
LDX #0
mattpmlower:
LDA mattlowerpm,X
STA $1C80,X
LDA mattlowerpm+56,X
STA $1D80,X
LDA mattlowerpm+112,X
STA $1E80,X
INX
CPX #56
BCC.S mattpmlower
mattpmready:
LDX #3
mattpmcolors:
LDA #$3A
STA $02C0,X
STA $D012,X
LDA #0
STA $D008,X
DEX
BPL.S mattpmcolors
LDA #48
STA $D000
LDA #56
STA $D001
LDA #64
STA $D002
LDA #48
STA $D003
LDA #$9A
STA $02C3
STA $D015
LDA #$18
STA $D407
STA pmflags
LDA #1
STA $026F
STA $D01B
LDA #0
STA $D01C
LDA #2
STA $D01D
RTS
mattolddma:
.byte 0
mattmask:
.byte 0,0,0,0,0,0,0,0,7,4,3,7,4,133,133,15,47,14,36,4,5,3,13,12
.byte 4,0,0,1,1,0,2,2,2,2,2,3,3,3,3,3,3,3,1,0,0,3,3,3
.byte 0,0,0,0,0,0,0,0,1,0,4,4,2,2,4,0,4,0,4,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,192,224,224,240,192,0,128,224,96,192,0,0,196,194,193,0
.byte 0,0,0,0,0,0,0,0,0,0,64,0,0,0,0,0,248,248,248,56,24,143,131,176
.byte 0,7,7,7,7,3,3,1,0,0,0,4,0,0,0,8,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,14,6,35,19,47,17,161
.byte 35,51,62,14,12,12,0,60,0,0,64,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 224,192,128,192,252,248,240,192,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
mattbluepm:
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,32,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,32,0
.byte 0,0,0,0,0,0,0,0,0,0,0,16,16,16,16,16,16,16,16,16,16,16,16,16
mattlowerpm:
.byte 16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,16,0,0,0,0,0,0,0,0
.byte 1,0,15,9,3,3,3,7,31,63,63,63,63,63,63,63,63,63,63,63,63,0,0,0
.byte 42,53,42,0,0,20,0,0,4,0,0,0,24,8,8,0,0,0,0,0,128,128,0,128
.byte 0,0,0,0,0,0,15,12,132,136,137,129,131,131,131,131,15,15,15,15,31,31,31,31
.byte 31,31,31,0,0,0,0,0,168,80,162,68,8,80,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,160,68,8,16,160,0,0,0
mattlowhires:
.byte 0,0,0,0,0,0,0,0,63,63,63,60,48,48,0,0,15,15,15,63,60,252,255,255
.byte 207,255,255,63,63,63,63,255,252,252,252,255,255,255,255,255,0,0,0,0,0,0,0,0
.byte 3,3,3,3,15,15,15,15,255,207,15,15,63,63,255,63,255,255,255,255,255,255,255,255
.byte 255,255,255,255,255,255,255,255,0,0,0,0,192,192,0,0,15,15,15,12,0,0,0,0
.byte 255,255,192,0,0,0,0,0,255,255,0,0,0,0,0,0,240,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,204
.byte 0,0,0,0,0,0,3,0,0,0,0,0,0,0,51,12,0,0,0,0,0,0,0,192
.byte 0,0,0,0,0,0,0,192,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
mattdl:
.byte 0,0,80,68,0,140,2,2,4,130,2,2,2,130,2,130,2,2,130,4,4,4,4,4,4,132,2,2,2,65,0,136
mattsummarymode:
.byte 0
mattoldpf1:
.byte 0
mattvbitick:
.byte 0
mattpos:
STX mattcol
STA mattrow
TAX
LDA #0
STA @TXT
LDA #$8C
STA @TXT+1
mattposloop:
CPX #0
BEQ.S mattposdone
CLC
LDA @TXT
ADC #40
STA @TXT
BCC.S mattposnext
INC @TXT+1
mattposnext:
DEX
JMP mattposloop
mattposdone:
RTS
mattput:
CMP #155
BEQ.S mattputnl
CMP #126
BEQ.S mattputback
CMP #32
BCC.S mattputend
CMP #96
BCC.S mattputupper
CMP #123
BCS.S mattputend
SEC
SBC #32
mattputupper:
SEC
SBC #32
LDY mattcol
CPY #40
BCS.S mattputend
STA (TXT),Y
INC mattcol
mattputend:
RTS
mattputback:
LDA mattcol
CMP #8
BCC.S mattputend
BEQ.S mattputend
DEC mattcol
LDY mattcol
LDA #0
STA (TXT),Y
RTS
mattputnl:
LDA mattrow
CMP #23
BCS.S mattputend
CLC
ADC #1
LDX #8
JMP mattpos
mattprompt:
LDA #22
LDX #8
JSR mattpos
LDA #<mattbill
LDX #>mattbill
JSR print
JSR matttotal
LDA matttotalval
LDX matttotalval+1
JSR mattdollars
LDA #11
LDX #8
JSR mattpos
LDX mattidx
LDA mattquestionlo,X
PHA
LDA mattquestionhi,X
TAX
PLA
JSR print
LDA #13
LDX #21
JSR mattpos
LDA #<mattcurrent
LDX #>mattcurrent
JSR print
LDA mattidx
ASL A
TAY
LDA cart+1,Y
TAX
LDA cart,Y
JSR number
LDA #13
LDX #8
JSR mattpos
LDA #<mattentry
LDX #>mattentry
JSR print
RTS
matthead1:
.text "MATT'S GENERAL STORE"
matthead2:
.text 'INDEPENDENCE, MISSOURI'
mattbill:
.text 'BILL SO FAR: $'
mattcurrent:
.text 'CURRENT: '
mattentry:
.text '> '
mattq0:
.text 'HOW MANY YOKE OF OXEN DO\nYOU WANT?'
mattq1:
.text 'HOW MANY POUNDS OF FOOD DO\nYOU WANT?'
mattq2:
.text 'HOW MANY SETS OF CLOTHES DO\nYOU WANT?'
mattq3:
.text 'HOW MANY BOXES OF BULLETS DO\nYOU WANT?'
mattq4:
.text 'HOW MANY WAGON WHEELS DO\nYOU WANT?'
mattq5:
.text 'HOW MANY WAGON AXLES DO\nYOU WANT?'
mattq6:
.text 'HOW MANY WAGON TONGUES DO\nYOU WANT?'
mattquestionlo:
.byte <mattq0,<mattq1,<mattq2,<mattq3,<mattq4,<mattq5,<mattq6
mattquestionhi:
.byte >mattq0,>mattq1,>mattq2,>mattq3,>mattq4,>mattq5,>mattq6
mattvisual:
.byte 0
mattrow:
.byte 0
mattcol:
.byte 0
mattmapidx:
.byte 0
mattmapval:
.byte 0
mattcopylen:
.word 0
mattlineprice:
STA mattidx
LDA #32
JSR put
LDA #64
JSR put
JSR mattprice
LDA mattunit
LDX mattunit+1
JSR mattdollars
LDA #32
JSR put
LDA #47
JSR put
LDA #32
JSR put
LDA mattidx
ASL A
TAX
LDA cart,X
STA mattqty
LDA cart+1,X
STA mattqty+1
LDA #0
STA mattlinecost
STA mattlinecost+1
mattlinecostloop:
LDA mattqty
ORA mattqty+1
BEQ.S mattlinecostdone
CLC
LDA mattlinecost
ADC mattunit
STA mattlinecost
LDA mattlinecost+1
ADC mattunit+1
STA mattlinecost+1
SEC
LDA mattqty
SBC #1
STA mattqty
LDA mattqty+1
SBC #0
STA mattqty+1
JMP mattlinecostloop
mattlinecostdone:
LDA mattlinecost
LDX mattlinecost+1
JMP mattdollars
mattlinecost:
.word 0
mattglyph:
.byte 0
mattuppermap:
.byte 64,65,66,0,0,0,67,68,69,0,70,0,71,72,201,74,75,76,205,78,207,80,81,210
.byte 83,84,85,86,87,88,217,90,91,92,93,0,94,95,96,97,98,99,228,101,102,103,104,0
.byte 233,106,107,236,109,0
mattupper:
.byte 0,0,0,3,15,63,3,192,0,0,255,255,255,255,255,255,0,0,0,192,240,240,252,252
.byte 192,192,192,192,192,15,15,15,0,0,0,0,0,0,0,0,0,3,3,0,0,0,0,0
.byte 0,0,0,0,0,0,0,3,51,15,0,0,0,3,3,3,0,0,0,0,0,0,0,0
.byte 0,12,0,0,0,0,0,3,0,0,0,0,0,0,0,192,15,0,0,0,0,0,0,0
.byte 240,0,0,0,0,0,0,0,12,15,3,60,252,255,255,255,0,0,192,192,240,48,48,0
.byte 3,240,240,240,240,240,240,240,60,252,204,204,207,207,243,243,240,48,0,0,0,0,0,0
.byte 0,48,0,0,0,0,0,0,255,255,255,255,255,255,255,0,0,0,0,0,0,0,0,0
.byte 240,48,0,0,0,0,255,255,243,243,243,243,243,243,252,252,15,15,195,243,252,255,255,255
.byte 240,240,192,192,0,192,192,192,255,255,255,252,252,243,243,255,0,0,0,240,240,240,240,240
.byte 0,0,0,0,0,0,0,0,60,60,63,63,63,0,0,0,255,60,60,48,0,0,0,0
.byte 255,255,63,15,0,0,3,3,255,255,255,255,0,0,0,15,15,15,60,60,0,0,192,240
.byte 192,0,0,192,192,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,60,51,3,3,51,51,3,63,255,255,255,255,255,255,255,255
.byte 192,240,252,207,207,15,15,63,0,0,0,192,240,240,240,240,0,0,0,0,0,0,0,0
.byte 15,15,15,15,63,63,63,63,252,252,240,240,240,195,195,195,63,63,255,255,255,255,255,255
.byte 240,240,240,240,240,252,252,252,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
mattlowmap:
.byte 192,65,194,195,68,0,197,70,199,72,73,74,0,75,76,205,78,0,0,207,208,209,0,0
.byte 210,211,212,213,0,0,214,215,216,217,90,91,92,93,94,95,96,97
mattlower:
.byte 3,3,3,3,3,3,3,3,42,42,42,40,32,48,0,0,10,10,10,42,43,168,170,170
.byte 186,170,170,42,234,234,234,170,168,168,168,170,170,170,170,170,3,3,3,3,3,3,3,3
.byte 2,2,2,2,10,10,10,10,170,138,10,10,234,234,170,234,170,170,170,170,170,170,170,170
.byte 170,170,170,170,170,170,170,170,0,0,0,0,128,128,0,0,10,10,10,8,0,0,0,0
.byte 170,170,128,0,0,0,0,0,170,170,0,0,0,0,255,240,160,0,0,0,0,0,0,0
.byte 3,0,255,195,15,15,15,63,192,192,192,192,192,192,192,192,48,192,195,3,15,15,15,15
.byte 3,15,15,15,15,15,15,15,255,255,255,255,255,255,255,255,0,0,0,0,3,3,3,3
.byte 255,255,255,255,255,255,255,255,15,15,15,15,15,0,0,0,255,255,255,255,255,0,0,68
.byte 3,3,3,0,0,0,1,0,255,255,255,0,0,0,17,4,0,0,0,0,0,0,0,192
.byte 0,0,0,0,0,0,0,192,12,15,12,0,0,3,0,0,204,51,204,0,0,48,0,0
.byte 204,51,204,48,0,51,0,0,192,0,12,48,192,0,0,0,204,48,0,3,204,0,0,0
.byte 0,48,192,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; v0.4.4: slower right-to-left crossing with matching diagonal banks.
crossmethod:
.byte 0
crossfailed:
.byte 0
crossframe:
.byte 0
crossrow:
.byte 0
crosscol:
.byte 0
crosssum:
.byte 0
crossnear:
.byte 0
crossfar:
.byte 0
crossolddma:
.byte 0
crossanimate:
JSR sceneinit
LDA #$40
STA $D40E
LDA $022F
STA crossolddma
LDA #0
STA $022F
STA $D400
; One shared character set for all rows, no alternating DLI or font phase.
; PF2 stays black for mode 2; high-bit mode 4 sprites use PF3 for brown.
LDX #0
crossfont:
LDA $E000,X
STA $8C00,X
LDA $E100,X
STA $8D00,X
INX
BNE.S crossfont
LDX #0
crossbasecopy:
LDA crossbaseart,X
STA $8C08,X
INX
CPX #112
BCC.S crossbasecopy
; Reserve ordinary punctuation for date and outcome: ! , .
; Relocate conflicting graphics tiles 1,12,14 to glyphs 121..123.
LDX #0
crosspunct:
LDA crossbaseart,X
STA $8FC8,X
LDA crossbaseart+88,X
STA $8FD0,X
LDA crossbaseart+104,X
STA $8FD8,X
LDA $E008,X
STA $8C08,X
LDA $E060,X
STA $8C60,X
LDA $E070,X
STA $8C70,X
INX
CPX #8
BCC.S crosspunct
LDX #0
crossartcopy:
LDA crossspriteart,X
STA $8400,X
INX
BNE.S crossartcopy
LDX #0
crossarttail:
LDA crossspriteart+256,X
STA $8500,X
INX
CPX #200
BCC.S crossarttail
; Clear text and frame memory before showing custom display list.
LDA SAVMSC
STA @PTR
LDA SAVMSC+1
STA @PTR+1
LDX #23
crossclearrow:
LDY #0
LDA #0
crossclearcol:
STA (PTR),Y
INY
CPY #40
BCC.S crossclearcol
JSR nextrow
DEX
BNE.S crossclearrow
LDA SAVMSC
STA @TXT
LDA SAVMSC+1
STA @TXT+1
LDA #0
STA txtinverse
STA txtmargin
LDX place
LDA #10
CPX #2
BNE.S crossheadpos
LDA #8
crossheadpos:
STA txtcol
LDA placelo,X
PHA
LDA placehi,X
TAX
PLA
JSR print
LDA #<crossheading
LDX #>crossheading
JSR print
; Date centered approximately, month and day use actual simulation state.
LDA #12
STA txtcol
LDX month
LDA monthlo,X
PHA
LDA monthhi,X
TAX
PLA
JSR print
LDA #<str72
LDX #>str72
JSR print
LDA day
LDX #0
JSR number
JSR dateyear
LDX #0
crossdlcopy:
LDA crossdl,X
STA $8800,X
INX
CPX #31
BCC.S crossdlcopy
LDA SAVMSC
STA $8802
LDA SAVMSC+1
STA $8803
LDA #$9A
STA $02C4
LDA #0
STA $02C6
LDA #$36
STA $02C7
LDA #$8C
STA $02F4
LDA #0
STA crossframe
JSR crossdraw
; Wait for an OS VBI to install the new list, font and colors while blank.
LDA #1
JSR crosswait
LDA crossolddma
STA $022F
crossloop:
LDA crossfailed
BEQ.S crosssafeend
LDA crossframe
CMP #9
BCS.S crossresult
JMP crossdelay
crosssafeend:
LDA crossframe
CMP #15
BCS.S crossresult
crossdelay:
LDA #12
JSR crosswait
INC crossframe
JSR crossdraw
JMP crossloop
crossresult:
LDA crossfailed
BEQ.S crosssafeout
JMP crossreport
crosssafeout:
CLC
LDA SAVMSC
ADC #<720
STA @TXT
LDA SAVMSC+1
ADC #>720
STA @TXT+1
LDA #2
STA txtcol
STA txtmargin
LDA eventptr
LDX eventptr+1
JSR print
LDA #90
JSR crosswait
JMP sceneexit
crosswait:
STA animtick
LDA RTC
STA tick
crosswaitloop:
LDA RTC
SEC
SBC tick
CMP animtick
BCC.S crosswaitloop
RTS
; Text rows 0,1; mode 4 rows 2..15; text rows 16..22.
; All rows share CHBASE $8C. No DLIs needed.
crossdl:
.byte $70,$42,0,0,2
.byte 4,4,4,4,4,4,4,4,4,4,4,4,4,4
.byte 2,2,2,2,2,2,2,$41,0,$88
.byte 0,0
crossdraw:
; Reverse the bank progression: near bank retreats lower-right,
; destination bank approaches from upper-left.
LDA #15
SEC
SBC crossframe
ASL A
STA crosssum
LDA #16
SEC
SBC crosssum
BCS.S crossnearok
LDA #0
crossnearok:
STA crossnear
LDA #66
SEC
SBC crosssum
STA crossfar
CLC
LDA SAVMSC
ADC #80
STA @PTR
LDA SAVMSC+1
ADC #0
STA @PTR+1
LDA #0
STA crossrow
crossfillrow:
LDY #8
LDA #0
STA crosscol
crossfillcol:
; border tiles 3,4 sides; 5,6 horizontal; 11..14 corners
LDA crossrow
BEQ.S crosstop
CMP #13
BEQ.S crossbottom
LDA crosscol
BEQ.S crossleft
CMP #23
BEQ.S crossright
; Diagonal threshold varies by both row and column.
LDA crossrow
ASL A
CLC
ADC crosscol
STA crosssum
LDA crossnear
SEC
SBC crosssum
BCC.S crossfarcheck
BEQ.S crossfarcheck
CMP #1
BEQ.S crossnearone
CMP #2
BEQ.S crossneartwo
LDA #2
JMP crosscell
crossnearone:
LDA #7
JMP crosscell
crossneartwo:
LDA #8
JMP crosscell
crossfarcheck:
LDA crossfar
SEC
SBC crosssum
BCC.S crossblack
BEQ.S crossblack
CMP #1
BEQ.S crossfarone
CMP #2
BEQ.S crossfartwo
LDA #1
JMP crosscell
crossfarone:
LDA #9
JMP crosscell
crossfartwo:
LDA #10
JMP crosscell
crossblack:
LDA #2
JMP crosscell
crossleft:
LDA #3
JMP crosscell
crossright:
LDA #4
JMP crosscell
crosstop:
LDA crosscol
BEQ.S crosstopleft
CMP #23
BEQ.S crosstopright
LDA #5
JMP crosscell
crosstopleft:
LDA #11
JMP crosscell
crosstopright:
LDA #12
JMP crosscell
crossbottom:
LDA crosscol
BEQ.S crossbottomleft
CMP #23
BEQ.S crossbottomright
LDA #6
JMP crosscell
crossbottomleft:
LDA #13
JMP crosscell
crossbottomright:
LDA #14
crosscell:
TAX
LDA crossbasecodes,X
STA (PTR),Y
INY
INC crosscol
CPY #32
BCC crossfillcol
JSR nextrow
INC crossrow
LDA crossrow
CMP #14
BCC crossfillrow
; Move the 36x24 color-pixel artwork right to left inside the frame.
; 0 in the map is transparent.
LDA crossfailed
BEQ.S crossnormal
LDA crossframe
CMP #8
BCC.S crossnormal
LDX #4
JMP crosspose
crossnormal:
LDX crossmethod
BEQ.S crossford
INX
JMP crosspose
crossford:
LDA crossframe
AND #1
TAX
crosspose:
LDA crossartlo,X
STA @SRC
LDA crossarthi,X
STA @SRC+1
CLC
LDA SAVMSC
ADC #<280
STA @PTR
LDA SAVMSC+1
ADC #>280
STA @PTR+1
LDX crossframe
LDA crosspositions,X
STA crosscol
CLC
ADC #9
STA crosssum
LDA #64
STA crossrow
LDX #3
crosssprrow:
LDY crosscol
crosssprcol:
TYA
PHA
LDY #0
LDA (SRC),Y
STA sceneindex
PLA
TAY
LDA sceneindex
BEQ.S crosssprskip
JSR crossblend
LDA crossrow
ORA #128
STA (PTR),Y
INC crossrow
crosssprskip:
INC @SRC
BNE.S crosssprinc
INC @SRC+1
crosssprinc:
INY
CPY crosssum
BCC.S crosssprcol
JSR nextrow
DEX
BNE.S crosssprrow
RTS
crossblend:
; 01 (water) in the original sprite is transparent; 00/10/11 remain opaque.
; Background bank tiles use 11 (PF3 brown), 01 remains water.
TXA
PHA
TYA
PHA
LDA (PTR),Y
AND #127
JSR crossaddr
STA crossbg+1
STX crossbg+2
LDA sceneindex
JSR crossaddr
STA crossfg+1
TXA
EOR #$0A
STA crossfg+2
LDA crossrow
JSR crossaddr
STA crossdst+1
STX crossdst+2
LDX #7
crossblendline:
crossfg:
LDA $8400,X
STA crossblendpixel
LSR A
EOR #$FF
AND crossblendpixel
AND #$55
STA crossblendmask
ASL A
ORA crossblendmask
STA crossblendmask
crossbg:
LDA $8C00,X
EOR crossblendpixel
AND crossblendmask
EOR crossblendpixel
crossdst:
STA $8E00,X
DEX
BPL.S crossblendline
PLA
TAY
PLA
TAX
RTS
crossaddr:
PHA
LSR A
LSR A
LSR A
LSR A
LSR A
ORA #$8C
TAX
PLA
ASL A
ASL A
ASL A
RTS
crossblendpixel:
.byte 0
crossblendmask:
.byte 0
crossbasecodes:
.byte 0,121,130,3,4,5,6,135,136,137,138,11,122,13,123
crosspositions:
.byte 21,20,20,19,18,17,17,16,15,14,14,13,12,11,11,10
crossheading:
.text ' crossing\n'
crossfoodlost:
.byte 0
crossoxlost:
.byte 0
crossloss:
.text 'Wagon overturned! Supplies were lost.'
crossmodalfloat:
.text 'WAGON TIPPED OVER WHILE AFLOAT.'
crossmodalford:
.text 'WAGON TIPPED OVER WHILE FORDING.'
crossmodallost:
.text '\nYOU LOSE:\n'
crossmodalfood:
.text ' POUNDS OF FOOD\n'
crossmodalox:
.text ' OXEN\n'
crossmodalhurt:
.text 'PARTY HEALTH SUFFERED.'
crossmodalkey:
.text 'PRESS SPACE BAR TO CONTINUE'
crossbaseart:
.byte 85,85,85,85,85,85,85,85,255,255,255,255,255,255,255,255
.byte 165,165,165,165,165,165,165,165,90,90,90,90,90,90,90,90
.byte 170,170,170,85,85,85,85,85,85,85,85,85,85,170,170,170
.byte 255,253,245,213,85,85,85,85,255,255,255,255,255,253,245,213
.byte 85,87,95,127,255,255,255,255,85,85,85,85,85,87,95,127
.byte 170,170,170,165,165,165,165,165,170,170,170,90,90,90,90,90
.byte 165,165,165,165,165,170,170,170,90,90,90,90,90,170,170,170
crossspriteart:
.byte 85,85,85,85,85,85,85,105,85,85,85,85,85,85,85,0,85,85,85,85,85,85,85,5
.byte 85,85,85,86,90,106,169,169,85,85,85,170,106,106,170,171,85,85,85,85,165,234,234,170
.byte 85,85,85,85,85,149,169,170,85,85,85,85,85,85,85,165,86,90,86,84,85,85,85,85
.byte 42,170,168,8,106,90,80,85,161,160,0,170,170,170,8,101,169,169,169,169,249,252,240,2
.byte 171,171,171,171,171,171,130,35,169,169,169,166,166,166,170,234,162,160,128,128,0,130,138,170
.byte 165,9,9,41,37,165,133,133,101,85,85,85,85,85,85,85,80,84,85,85,85,85,85,85
.byte 131,0,85,85,85,85,85,85,242,242,0,84,85,85,85,85,131,32,129,5,80,106,85,85
.byte 5,64,169,65,20,80,85,86,85,85,85,85,5,149,1,165,161,160,0,170,170,170,8,86
.byte 86,85,85,85,85,85,85,85,16,84,85,85,85,85,85,85,95,85,85,85,85,85,85,85
.byte 195,127,85,85,85,85,85,85,242,213,127,85,85,85,85,85,131,125,213,85,80,106,85,85
.byte 197,64,169,65,20,80,85,86,85,85,85,85,84,84,85,85,85,85,85,67,255,240,207,3
.byte 85,81,12,255,63,255,252,243,84,85,85,85,85,85,85,85,3,80,85,85,85,85,85,85
.byte 240,12,64,84,85,85,85,85,131,0,63,0,80,85,85,85,242,242,0,60,0,64,85,85
.byte 131,32,131,12,192,0,21,85,5,252,192,0,0,16,85,86,85,21,21,21,5,149,1,165
.byte 85,85,85,85,85,85,85,86,85,85,85,85,85,85,90,170,85,85,85,85,85,149,170,170
.byte 85,85,85,85,85,85,85,170,122,126,115,124,87,85,149,165,170,170,234,58,195,124,87,85
.byte 170,170,170,170,170,58,192,127,170,170,170,170,170,170,9,249,165,169,170,169,149,85,90,85
.byte 85,85,149,85,85,85,85,85,106,90,86,85,87,85,85,85,169,149,85,93,255,127,93,85
.byte 85,85,86,85,85,245,85,85,91,106,170,169,101,85,85,85,245,117,149,85,85,85,85,85
crossart0:
.byte 64,65,66,67,68,69,70,71,0,72,73,74,75,76,77,78,79,0,0,0,80,81,82,83
.byte 84,85,86
crossart1:
.byte 64,65,66,67,68,69,70,71,0,72,73,87,75,76,77,78,79,0,0,0,88,89,82,83
.byte 84,85,86
crossart2:
.byte 0,0,0,67,68,69,70,71,0,0,0,0,75,76,77,78,79,0,0,0,0,90,91,92
.byte 93,94,86
crossart3:
.byte 0,0,0,67,68,69,70,71,0,95,96,97,75,76,77,78,79,0,0,98,99,100,101,102
.byte 103,104,105
crossart4:
.byte 0,0,106,107,108,109,0,0,0,0,106,110,111,112,113,114,115,0,0,116,117,118,119,120
.byte 0,0,0
crossartlo:
.byte <crossart0,<crossart1,<crossart2,<crossart3,<crossart4
crossarthi:
.byte >crossart0,>crossart1,>crossart2,>crossart3,>crossart4
; Landmark/party color overlays. One raw sector per image, 4 fixed records.
; PMBASE=$1800, single scanline players at $1C00-$1FFF.
; DMA is off on entry. Only scenes with overlays perform an extra sector read.
pmload:
STA pmimage
LDA #0
STA pmflags
LDX pmimage
LDA pmhas,X
BNE.S pmread
RTS
pmread:
JSR pmsector
LDA #0
STA $08F2
LDA #$0A
STA $08F3
LDA #1
STA $08F4
JSR $0780
BCC.S pmreadok
RTS
pmreadok:
LDA $026F
STA pmoldprior
LDX #3
pmsave:
LDA $02C0,X
STA pmoldcolors,X
DEX
BPL.S pmsave
LDA #0
TAX
pmclear:
STA $1C00,X
STA $1D00,X
STA $1E00,X
STA $1F00,X
INX
BNE.S pmclear
STA pmplayer
STA pmrecord
pmnext:
LDX pmplayer
LDY pmrecord
LDA $0A00,Y
STA $D000,X
INY
LDA $0A00,Y
STA $02C0,X
STA $D012,X
INY
LDA $0A00,Y
STA $D008,X
INY
LDA $0A00,Y
STA @SRC
LDA #$1C
CLC
ADC pmplayer
STA @SRC+1
INY
LDA $0A00,Y
STA pmcount
BEQ.S pmdoneplayer
INY
pmcopy:
LDA $0A00,Y
STY pmoffset
LDY #0
STA (SRC),Y
INC @SRC
LDY pmoffset
INY
DEC pmcount
BNE.S pmcopy
pmdoneplayer:
LDA pmrecord
CLC
ADC #32
STA pmrecord
INC pmplayer
LDA pmplayer
CMP #4
BCC.S pmnext
LDA #$18
STA $D407
STA pmflags
LDA #1
STA $026F
STA $D01B
LDA #0
STA $D01C
LDA #2
STA $D01D
RTS
partydli:
PHA
LDA #0
STA $D018
PLA
RTI
pmoff:
LDA pmflags
BEQ.S pmoffret
LDA #0
STA $D01D
STA pmflags
LDX #3
pmoffloop:
STA $D000,X
STA $D008,X
STA $D00D,X
LDA pmoldcolors,X
STA $02C0,X
STA $D012,X
LDA #0
DEX
BPL.S pmoffloop
LDA pmoldprior
STA $026F
STA $D01B
pmoffret:
RTS
pmimage:
.byte 0
pmflags:
.byte 0
pmplayer:
.byte 0
pmrecord:
.byte 0
pmcount:
.byte 0
pmoffset:
.byte 0
pmoldprior:
.byte 0
pmoldcolors:
.fill 4
pmhas:
.byte 1,1,0,1,0,1,0,0,0,1,0,0,0,1,0,0,1,0,1,1,1
; Broken wagon graphic: sheared rear canvas/body, existing ox tiles unchanged.
brokenpart:
.byte 0
brokenpose:
.byte 0,0,0,0,73,74,75,76,77,78,70,71,66,72,83,84,85,86,87,88,79,80,81,82,89,90,91,92,93,94
brokenart:
.byte 0,0,0,2,2,10,10,2,0,0,0,160,170,170,170,170,0,0,0,0,170,154,154,154,0,0,0,0,0,170,170,170,0,0,0,0,0,160,106,106,0,0,0,0,0,0,160,168,2,2,32,128,0,0,0,240,170,170,170,170,170,170,42,58,154,154,106,106,106,106,106,106,170,170,170,170,170,170,170,170,106,106,106,106,106,106,106,106,170,170,168,168,168,160,160,160,15,0,0,0,0,0,0,0,255,63,14,40,32,42,0,8,255,255,175,136,130,170,130,136,170,255,255,255,0,2,2,2,106,250,255,239,138,8,168,10,160,128,192,192,192,128,32,160
breaklo:
.byte <breakwheel,<breakaxle,<breaktongue
breakhi:
.byte >breakwheel,>breakaxle,>breaktongue
breakwheel:
.text 'Broken wagon wheel.\n'
breakaxle:
.text 'Broken wagon axle.\n'
breaktongue:
.text 'Broken wagon tongue.\n'
breakask:
.text 'Would you like to try to\nrepair it? (Y/N)'
; Trail misfortunes share the active travel display and status panel.
theft:
LDA food
ORA food+1
BEQ trailnotdone
JSR losefood
LDA #<theftmsg
LDX #>theftmsg
LDY #2
JMP eventset
stormevent:
JSR stoppedday
LDA #3
STA weather
LDA #<stormmsg
LDX #>stormmsg
LDY #3
JMP eventset
oxinjury:
LDA oxen
BEQ.S trailnotdone
JSR stoppedday
LDA #<oxinjurymsg
LDX #>oxinjurymsg
LDY #4
eventset:
STA eventptr
STX eventptr+1
LDA #1
STA eventflag
TYA
trailnotice:
STA trailkind
LDA sceneactive
BEQ.S trailnotdone
JSR classictravelview
JSR trailicon
JSR sceneframe
LDA trailkind
BNE.S trailgeneric
LDX sickperson
LDA namelo,X
PHA
LDA namehi,X
TAX
PLA
JSR print
LDX sickperson
LDA health,X
BEQ.S traildead
JMP diseasealiveword
traildead:
LDA #0
STA deathpending,X
JMP diseasedeadword
trailgeneric:
LDA eventptr
LDX eventptr+1
trailmessage:
JSR print
JMP eventack
trailnotdone:
RTS
; Patch eight temporarily unused landmark glyphs for a 4x2 tile event icon.
; Scene is rebuilt on the next departure, restoring the original glyphs.
trailicon:
JSR scflaghide
LDX trailkind
LDA trailartlo,X
STA @SRC
LDA trailarthi,X
STA @SRC+1
LDY #0
trailpatch:
LDA (SRC),Y
STA $8700,Y
INY
CPY #64
BCC.S trailpatch
CLC
LDA SAVMSC
ADC #<240
STA @PTR
LDA SAVMSC+1
ADC #>240
STA @PTR+1
LDX #2
trailclearrow:
LDY #0
LDA #0
trailclear:
STA (PTR),Y
INY
CPY #28
BCC.S trailclear
JSR nextrow
DEX
BNE.S trailclearrow
CLC
LDA SAVMSC
ADC #<240
STA @PTR
LDA SAVMSC+1
ADC #>240
STA @PTR+1
LDY #10
LDA #96
trailtop:
STA (PTR),Y
CLC
ADC #1
INY
CPY #14
BCC.S trailtop
PHA
JSR nextrow
PLA
LDY #10
trailbottom:
STA (PTR),Y
CLC
ADC #1
INY
CPY #14
BCC.S trailbottom
RTS
trailkind:
.byte 0
sickperson:
.byte 0
theftmsg:
.text 'A thief stole some food.'
stormmsg:
.text 'Severe weather. Lost one day.'
oxinjurymsg:
.text 'An ox was injured.\nLost one day.'
sicksuffix:
.text ' has fallen ill.'
deadsuffix:
.text ' has died of illness.'
illdeathmsg:
.text 'A party member died of illness.'
trailartlo:
.byte <trailart0,<trailart1,<trailart2,<trailart3,<trailart4,<fruitart,<findart,<lostart,<waterart
trailarthi:
.byte >trailart0,>trailart1,>trailart2,>trailart3,>trailart4,>fruitart,>findart,>lostart,>waterart
trailart0:
.byte 0,0,0,2,10,10,10,10,0,0,0,128,160,165,165,165,0,0,0,0,0,84,85,85,0,0,0,0,0,0,160,96,58,58,63,63,47,32,32,0,165,170,255,255,255,0,0,0,85,170,255,255,255,0,0,0,92,172,252,252,248,8,8,0
trailart1:
.byte 0,0,0,0,0,0,0,0,0,0,63,63,15,42,63,255,0,0,252,252,240,168,252,207,0,0,0,0,0,0,0,0,0,3,15,15,3,3,3,32,255,252,252,240,255,255,255,0,63,255,255,255,15,255,255,0,0,192,240,240,192,200,192,2
trailart2:
.byte 0,0,0,0,0,0,0,0,0,10,42,42,10,85,85,85,0,0,128,128,0,80,144,104,0,0,0,0,0,0,0,252,0,0,0,0,0,0,2,2,85,85,105,104,160,160,128,128,87,87,103,171,40,42,10,10,255,255,255,255,252,0,0,128
trailart3:
.byte 0,0,0,0,2,10,42,42,0,2,10,10,170,170,170,170,0,168,170,170,170,170,170,170,0,0,0,0,160,168,170,170,10,2,0,1,4,4,0,0,170,170,0,0,0,1,1,128,170,170,0,64,64,0,0,8,168,160,0,16,64,64,0,2
trailart4:
.byte 0,0,0,128,32,32,10,8,0,0,0,32,32,130,170,170,0,0,0,0,0,170,170,170,0,0,0,0,3,12,140,176,10,10,0,0,0,0,0,0,170,170,14,12,12,12,12,0,170,170,171,0,5,0,0,0,160,128,0,192,80,48,0,0
 ; Carry set only at a landmark that offers purchases.
locationstatus:
LDA #<locationweather
LDX #>locationweather
JSR print
LDX weather
LDA weatherlo,X
PHA
LDA weatherhi,X
TAX
PLA
JSR print
LDA #<locationhealth
LDX #>locationhealth
JSR print
JSR partyhealth
CMP #75
BCS.S locationgood
CMP #50
BCS.S locationfair
CMP #25
BCS.S locationpoor
LDA #<str76
LDX #>str76
JMP locationhealthprint
locationgood:
LDA #<str77
LDX #>str77
JMP locationhealthprint
locationfair:
LDA #<str78
LDX #>str78
JMP locationhealthprint
locationpoor:
LDA #<str79
LDX #>str79
locationhealthprint:
JSR print
LDA #<locationpace
LDX #>locationpace
JSR print
LDX pace
LDA pacelo,X
PHA
LDA pacehi,X
TAX
PLA
JSR print
LDA #<locationration
LDX #>locationration
JSR print
LDX ration
LDA ratlo,X
PHA
LDA rathi,X
TAX
PLA
JSR print
LDA #<str12
LDX #>str12
JMP print
; Title, location, miles, date occupy rows 0-3. Invert all four status
; rows, including blank cells, using standard ANTIC 2 screen codes.
locationinverse:
CLC
LDA SAVMSC
ADC #160
STA @PTR
LDA SAVMSC+1
ADC #0
STA @PTR+1
LDY #0
locationinverseloop:
LDA (PTR),Y
ORA #128
STA (PTR),Y
INY
CPY #160
BCC.S locationinverseloop
RTS
locationweather:
.text 'Weather: '
locationhealth:
.text '\nHealth: '
locationpace:
.text 'Pace: '
locationration:
.text '\nRations: '
locationoptions:
.text '9. Buy supplies\n0. Talk to people\nQ. Abandon journey\nWhat is your choice? '
huntgaitplains:
.byte 213,235,236,0
.byte 141,142,143,144
.byte 0,19,0,0
.byte 0,23,0,0
.byte 0,26,0,0
.byte 0,30,36,0
.byte 34,35,0,0
.byte 0,44,46,0
.byte 0,42,43,0
.byte 101,102,103,104
.byte 0,0,53,0
.byte 0,0,56,0
.byte 0,31,60,0
.byte 63,64,65,66
.byte 0,50,67,0
.byte 105,106,109,110
huntgaitmount:
.byte 0,243,244,0,141,142,143,144,0,19,0,0,0,23,0,0
.byte 0,26,0,0,0,30,36,0,34,35,0,0,0,44,46,0
.byte 0,42,43,0,85,86,87,88,0,0,53,0,0,0,56,0
.byte 0,31,60,0,63,64,65,66,0,50,67,0,94,95,96,97
; Load compressed native title into unused scene workspace. A = text display offset.
titlelogo:
LDX introactive
BNE.S logostart
RTS
logostart:
PHA
LDA #0
STA $022F
STA $D400
LDA #<968
STA $08F0
LDA #>968
STA $08F1
LDA #0
STA $08F2
LDA #$94
STA $08F3
LDA #2
STA $08F4
JSR $0780
BCS.S logofail
LDA #41
STA $08F0
LDA #4
STA $08F1
LDA #1
STA $08F4
JSR $0780
BCS.S logofail
LDA #0
STA @SRC
STA @TXT
LDA #$94
STA @SRC+1
LDA #$90
STA @TXT+1
LDY #0
logotoken:
JSR logoget
BEQ.S logodone
BMI.S logomatch
TAX
logoliteral:
JSR logoget
JSR logowrite
DEX
BNE.S logoliteral
JMP logotoken
logomatch:
AND #127
CLC
ADC #3
TAX
JSR logoget
STA @PTR
SEC
LDA @TXT
SBC @PTR
STA @PTR
LDA @TXT+1
SBC #0
STA @PTR+1
logocopy:
LDA (PTR),Y
JSR logowrite
INC @PTR
BNE.S logocopyok
INC @PTR+1
logocopyok:
DEX
BNE.S logocopy
JMP logotoken
logodone:
LDX #logodlend-logodl-1
logodlcopy:
LDA logodl,X
STA $A000,X
DEX
BPL.S logodlcopy
PLA
CLC
ADC SAVMSC
STA $A001+logotext-logodl
LDA SAVMSC+1
ADC #0
STA $A002+logotext-logodl
JMP logorestore
logofail:
PLA
logorestore:
LDA SAVMSC
STA @TXT
LDA SAVMSC+1
STA @TXT+1
LDA introolddma
STA $022F
logoret:
RTS
logoget:
LDA (SRC),Y
INC @SRC
BNE.S logogetdone
INC @SRC+1
logogetdone:
CMP #0
RTS
logowrite:
STA (TXT),Y
INC @TXT
BNE.S logowritedone
INC @TXT+1
logowritedone:
RTS
raftload:
JSR blanktransition
; Use ROM font before loading over the travel charset.
LDA #$E0
STA $02F4
STA $D409
LDA #42
STA $08F0
LDA #4
STA $08F1
LDA #0
STA $08F2
LDA #$80
STA $08F3
LDA #48
STA $08F4
JSR $0780
BCS.S raftunavailable
JSR restoretransition
JSR $8000
PHA
JSR blanktransition
JSR fontinit
JSR restoretransition
PLA
CMP #1
BEQ barlowpay
JMP main
raftunavailable:
JSR fontinit
JSR restoretransition
JSR clear
LDA #<raftmissing
LDX #>raftmissing
JSR print
JSR key
JMP main
raftmissing:
.text 'Rafting module could not load.'
scorehint:
.text 'H. High scores\n\nWhat is your choice?'
hsnames = $1B00
hslo = $1B5A
hshi = $1B64
hsoff:
.byte 0,9,18,27,36,45,54,63,72,81
hsidx:
.byte 0
hsslot:
.byte 0
dailycause:
.byte 0
deathpending:
.fill 5
enddetails:
JSR loadending
JMP enddetailsimpl
highscores:
JSR introexit
JSR sceneexit
JSR blanktransition
JSR loadhighscores
JMP $9000
tombshow:
JSR loadending
JMP tombshowimpl
tombload:
JMP tombloadimpl
deathnotices:
LDX #4
dncheck:
LDA deathpending,X
BNE.S dnload
DEX
BPL.S dncheck
RTS
dnload:
JSR loadending
JMP deathnoticesimpl
engraverock:
LDA hslo
ORA hshi
BEQ.S erunchanged
JSR loadengrave
JMP engraverockimpl
erunchanged:
RTS
loadending:
LDA #<1138
STA $08F0
LDA #>1138
STA $08F1
LDA #$89
STA $08F3
LDA #10
BNE.S loadendcommon
loadengrave:
LDA #<1148
STA $08F0
LDA #>1148
STA $08F1
LDA #$8E
STA $08F3
LDA #4
loadendcommon:
STA $08F4
LDA #0
STA $08F2
JMP $0780
; Score storage module shares the inactive engraving overlay area.
hsstatus:
.byte 0
hsdiskcheck:
.byte 0
hsdiskxor:
.byte 0
hsbootload:
JSR hsioload
JMP $8E00
hspersist:
LDA hsstatus
BEQ.S hspersistdone
JSR hsioload
JMP $8E03
hspersistdone:
RTS
hsioload:
LDA #<1152
STA $08F0
LDA #>1152
STA $08F1
LDA #$8E
STA $08F3
LDA #6
STA $08F4
LDA #0
STA $08F2
JMP $0780
; Shared barter introduction. Preserve A/X offer pointer on the stack.
; Appended in unused resident RAM so existing code/data addresses do not move.
printtradeoffer:
PHA
TXA
PHA
LDA #<tradeintro
LDX #>tradeintro
JSR print
PLA
TAX
PLA
JMP print
tradeintro:
.text 'A fellow traveller offers\n'
.fill 4
mainend:
.org $8900
arrivaltext:
.text 'Arrived: '
endfactor:
.text 'Occupation multiplier: '
enddetailsimpl:
; Repeat the arrival date on the summary, not only the victory illustration.
LDA place
CMP #16
BNE.S endnodate
LDA alive
BEQ.S endnodate
LDA #<arrivaltext
LDX #>arrivaltext
JSR print
LDX month
LDA monthlo,X
PHA
LDA monthhi,X
TAX
PLA
JSR print
LDA #<str72
LDX #>str72
JSR print
LDA day
LDX #0
JSR number
JSR dateyear
endnodate:
LDA #<healthpointtext
LDX #>healthpointtext
JSR print
LDA pointshealth
LDX pointshealth+1
JSR number
LDA #<supplypointtext
LDX #>supplypointtext
JSR print
LDA pointssupply
LDX pointssupply+1
JSR number
LDA #<cashpointtext
LDX #>cashpointtext
JSR print
LDA pointscash
LDX pointscash+1
JSR number
LDA #155
JSR put
LDA #<endfactor
LDX #>endfactor
JSR print
LDA profession
LDX #0
JSR number
LDA #155
JSR put
; Only successful journeys qualify for the high-score table.
LDA place
CMP #16
BNE.S enddetaildone
LDA alive
BEQ.S enddetaildone
JSR hsinsert
enddetaildone:
RTS
; Ten ranked entries, eight characters plus zero, 16-bit score.
hsinsert:
LDX #0
hsfind:
LDA score+1
CMP hshi,X
BCC.S hsnext
BNE.S hsfound
LDA score
CMP hslo,X
BCC.S hsnext
BEQ.S hsnext
hsfound:
STX hsslot
LDX #9
hsshift:
CPX hsslot
BEQ.S hswrite
LDA hslo-1,X
STA hslo,X
LDA hshi-1,X
STA hshi,X
STX hsidx
LDY hsoff,X
TYA
CLC
ADC #8
TAX
LDY #9
hscopydown:
LDA hsnames-9,X
STA hsnames,X
DEX
DEY
BNE.S hscopydown
LDX hsidx
DEX
JMP hsshift
hswrite:
LDA score
STA hslo,X
LDA score+1
STA hshi,X
LDY hsoff,X
LDX #0
hscopyname:
LDA name0,X
STA hsnames,Y
INY
INX
CPX #9
BCC.S hscopyname
JMP hspersist
hsnext:
INX
CPX #10
BCC.S hsfind
RTS
; Daily deaths are queued and shown at the next safe travel/menu boundary.
dnidx:
.byte 0
dnopened:
.byte 0
dnstarve:
.text ' died of starvation.'
dncold:
.text ' died from cold.'
dntired:
.text ' died of illness.'
dnlo:
.byte <dnstarve,<dncold,<dntired
dnhi:
.byte >dnstarve,>dncold,>dntired
deathnoticesimpl:
LDA #0
STA dnidx
STA dnopened
dnloop:
LDX dnidx
LDA deathpending,X
BEQ.S dnnext
LDA sceneactive
BNE.S dnscene
JSR sceneinit
LDA #1
STA dnopened
dnscene:
JSR classictravelview
LDA #0
STA trailkind
JSR trailicon
JSR sceneframe
LDX dnidx
LDA namelo,X
PHA
LDA namehi,X
TAX
PLA
JSR print
LDX dnidx
LDA deathpending,X
TAX
DEX
LDA dnlo,X
PHA
LDA dnhi,X
TAX
PLA
JSR print
JSR eventcontrols
dnwait:
JSR key
CMP #32
BEQ.S dnack
CMP #13
BNE.S dnwait
LDA dnopened
BNE.S dnack
LDA #1
STA eventflag
dnack:
LDX dnidx
LDA #0
STA deathpending,X
dnnext:
INC dnidx
LDA dnidx
CMP #5
BCC.S dnloop
LDA dnopened
BNE.S dnclose
; If travel was active, restore the normal scene after the modal.
JSR sceneexit
JSR sceneinit
JMP classictravelview
dnclose:
JMP sceneexit
; The tombstone uses the established native intro bitmap display list.
tombtext:
.text 'All of your party has perished.\n\nPress SPACE BAR to continue.'
tombshowimpl:
JSR sceneexit
JSR clear
LDA #3
JSR introenter
LDA introactive
BEQ.S tombreturn
LDA #<tombtext
LDX #>tombtext
JSR print
JSR key
JSR introexit
tombreturn:
RTS
tombloadimpl:
LDA #<1120
STA $08F0
LDA #>1120
STA $08F1
LDA #0
STA $08F2
LDA #$90
STA $08F3
LDA #18
STA $08F4
JSR $0780
BCS intromenuDL
JSR loadengrave
; Draw leader's name onto the stone. $9000 + 25*40 + 16.
LDA #<($9000+25*40+16)
STA engrbase
LDA #>($9000+25*40+16)
STA engrbase+1
LDA #<name0
STA @SRC
LDA #>name0
STA @SRC+1
JSR engraveline
JMP intropartysetup
; 3x5 black-on-white engraved glyphs, one packed byte per character.
healthpointtext:
.text 'Survivor points: '
supplypointtext:
.text '\nSupply points: '
cashpointtext:
.text '\nCash points: '
scorecalcimpl:
LDA #0
STA score
STA score+1
LDX #4
scoreperson:
LDA health,X
BEQ.S scorepersonnext
JSR partyhealth
CMP #75
BCS.S scoregood
CMP #50
BCS.S scorefair
CMP #25
BCS.S scorepoor
LDA #200
LDY #0
BEQ.S scorehealthadd
scorepoor:
LDA #44
LDY #1
BNE.S scorehealthadd
scorefair:
LDA #144
LDY #1
BNE.S scorehealthadd
scoregood:
LDA #244
LDY #1
scorehealthadd:
JSR scoreadd
scorepersonnext:
DEX
BPL.S scoreperson
LDA score
STA pointshealth
LDA score+1
STA pointshealth+1
LDA #0
STA score
STA score+1
LDA place
CMP #16
BNE.S scnowagon
LDA alive
BEQ.S scnowagon
LDA #50
STA score
scnowagon:
; Four points per ox, two per clothes and spare part.
LDX oxen
BEQ.S scoreclothes
scoreoxloop:
LDA #4
LDY #0
JSR scoreadd
DEX
BNE.S scoreoxloop
scoreclothes:
LDA clothes
CLC
ADC wheels
ADC axles
ADC tongues
ASL A
LDY #0
BCC.S scorecladd
INY
scorecladd:
JSR scoreadd
LDA food
LDX food+1
LDY #25
JSR scorediv
LDA ammo
LDX ammo+1
LDY #50
JSR scorediv
LDA score
STA pointssupply
LDA score+1
STA pointssupply+1
LDA #0
STA score
STA score+1
LDA money
LDX money+1
LDY #5
JSR scorediv
LDA score
STA pointscash
LDA score+1
STA pointscash+1
LDA pointshealth
LDY pointshealth+1
JSR scoreadd
LDA pointssupply
LDY pointssupply+1
JSR scoreadd
LDA score
STA scoretemp
LDA score+1
STA scoretemp+1
LDX profession
CPX #2
BCC.S scoretotaldone
DEX
scoremultip:
LDA scoretemp
LDY scoretemp+1
JSR scoreadd
DEX
BNE.S scoremultip
scoretotaldone:
RTS
scoreadd:
CLC
ADC score
STA score
TYA
ADC score+1
STA score+1
RTS
scorediv:
STA nval
STX nval+1
STY divisor
scoredivloop:
LDA nval+1
BNE.S scoredivsub
LDA nval
CMP divisor
BCC.S scoredivdone
scoredivsub:
SEC
LDA nval
SBC divisor
STA nval
LDA nval+1
SBC #0
STA nval+1
INC score
BNE.S scoredivloop
INC score+1
JMP scoredivloop
scoredivdone:
RTS
endingend:
.org $8E00
engrbase:
.word 0
engrchar:
.byte 0
engrfinished:
.byte 0
engrrow:
.byte 0
engroff:
.byte 0
engraveslot:
.byte 0
engraverockimpl:
LDA #<($9000+36*40+28)
STA engrbase
LDA #>($9000+36*40+28)
STA engrbase+1
LDA #0
STA engraveslot
erloop:
LDX engraveslot
LDA hsoff,X
CLC
ADC #<hsnames
STA @SRC
LDA #>hsnames
ADC #0
STA @SRC+1
JSR engraveline
CLC
LDA engrbase
ADC #240
STA engrbase
LDA engrbase+1
ADC #0
STA engrbase+1
INC engraveslot
LDA engraveslot
CMP #3
BCC.S erloop
RTS
engraveline:
LDA #0
STA engrchar
STA engrfinished
engcharloop:
LDY engrchar
LDA engrfinished
BNE.S engrblank
LDA (SRC),Y
BNE.S engrnonzero
INC engrfinished
engrblank:
LDA #32
engrnonzero:
CMP #97
BCC.S engrupper
CMP #123
BCS.S engrupper
SEC
SBC #32
engrupper:
SEC
SBC #65
CMP #26
BCC.S engrletter
LDA #26
engrletter:
STA engroff
ASL A
ASL A
CLC
ADC engroff
STA engroff
CLC
LDA engrbase
ADC engrchar
STA @PTR
LDA engrbase+1
ADC #0
STA @PTR+1
LDA #0
STA engrrow
engrrowloop:
LDX engroff
LDA engrfont,X
LDY #0
STA (PTR),Y
INC engroff
CLC
LDA @PTR
ADC #40
STA @PTR
BCC.S engrrowok
INC @PTR+1
engrrowok:
INC engrrow
LDA engrrow
CMP #5
BCC.S engrrowloop
INC engrchar
LDA engrchar
CMP #9
BCC.S engcharloop
RTS
engrfont:
.byte 69,17,1,17,17,5,17,5,17,5,65,21,21,21,65,5,17,17,17,5,1,21,5,21,1
.byte 1,21,5,21,21,65,21,17,17,65,17,17,1,17,17,1,69,69,69,1,81,81,81,17,69
.byte 17,17,5,17,17,21,21,21,21,1,17,1,1,17,17,17,1,1,1,17,69,17,17,17,69
.byte 5,17,5,21,21,69,17,17,1,65,5,17,5,17,17,65,21,69,81,5,1,69,69,69,69
.byte 17,17,17,17,1,17,17,17,17,69,17,17,1,1,17,17,17,69,17,17,17,17,69,69,69
.byte 1,81,69,21,1,85,85,85,85,85
engraveend:
.org $9000
scenedatastart:
prairiemap:
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,129,130,131,132,133,134,130,135,129,130,131,132,133,134,130,135,129,130,131,132,133,134,130,135,129,130,131,132,133,134,130,135,129,130,131,132,133,134,130,135,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138,138
mountainmap:
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,139,141,155,156,157,0,0,0,139,141,155,156,157,0,0,0,139,141,155,156,157,0,0,0,139,141,155,156,157,0,0,0,139,141,155,156,157,0,158,160,187,187,188,187,189,190,158,160,187,187,188,187,189,190,158,160,187,187,188,187,189,190,158,160,187,187,188,187,189,190,158,160,187,187,188,187,189,190,191,138,138,138,138,138,138,192,191,138,138,138,138,138,138,192,191,138,138,138,138,138,138,192,191,138,138,138,138,138,138,192,191,138,138,138,138,138,138,192
scpatch1data:
.byte 0,0,0,10,47,191,255,255,0,0,128,232,254,255,255,255,0,0,0,0,160,250,255,255,0,0,0,0,0,10,175,255,0,0,2,43,191,255,255,255,0,42,191,255,255,255,255,255,0,0,0,0,128,234,255,255
scpatch10data:
.byte 255,255,255,255,0,0,0,0,0,2,2,11,11,47,47,191
scpatch13data:
.byte 128,224,224,248,254,254,255,255
scpatch27data:
.byte 0,0,0,0,0,0,130,139,0,0,8,46,190,191,255,255,0,0,0,0,0,128,128,224,0,0,0,0,0,0,2,11
scpatch32data:
.byte 2,2,11,11,47,191,255,255
scpatch59data:
.byte 255,255,255,255,255,255,255,255,239,255,255,255,255,255,255,255,248,248,254,254,255,255,255,255,0,0,0,0,128,224,224,248,47,191,255,255,0,0,0,0,248,254,255,255,0,0,0,0,0,0,0,2,2,10,10,2,0,0,0,170,170,170,170,170,0,0,0,170,154,154,154,154,0,0,0,170,106,106,106,106,0,0,0,160,168,170,170,168,128,32,10,10,42,40,170,42,2,8,170,170,170,170,170,170,0,0,0,128,162,168,170,170,2,2,32,128,0,0,0,240,170,170,170,170,170,170,42,63,154,106,106,106,106,106,106,255,170,170,170,170,170,170,170,255,106,106,106,106,106,106,106,255,168,168,160,160,160,160,128,192,2,0,0,0,0,0,0,0,170,138,10,8,8,2,2,2,170,170,170,170,32,128,128,128,170,168,160,160,32,128,128,128,15,0,0,0,0,0,0,0,255,62,8,32,42,32,8,2,255,175,136,130,170,130,136,160,255,255,0,2,2,2,0,0,255,234,136,8,170,8,136,42,192,192,128,32,160,32,128,0,170,138,10,8,8,32,32,32
scpatch90data:
.byte 170,170,170,170,32,8,8,8,170,168,160,160,32,8,8,8,255,62,8,34,32,34,8,2,255,175,8,34,130,34,8,160,255,234,128,34,8,34,128,42,192,192,128,32,32,32,128,0,4,1,0,1,21,1,0,1,0,84,80,64,80,85,84,84,0,0,0,1,1,5,21,85,5,21,85,85,85,85,85,85,85,85,85,85,85,85,85,85,0,0,64,64,80,84,84,85,0,0,0,0,0,10,42,170,0,0,8,42,170,170,170,170,0,0,0,0,128,168,170,170,0,0,8,8,8,8,8,136,47,47,47,47,47,47,47,42,255,255,239,239,239,239,239,170,254,254,254,254,254,254,254,170,8,8,8,8,8,8,8,8,0,0,10,10,10,10,10,10,0,0,160,160,160,160,160,168,0,0,0,0,2,2,10,42,10,10,42,170,170,170,170,170,168,168,168,170,170,170,170,170,0,0,0,0,128,128,160,168,0,0,0,0,32,40,168,170,0,0,2,2,10,10,42,42,0,0,0,0,128,128,128,160,2,2,10,10,42,42,170,170,170,170,170,170,170,170,170,170
scpatch121data:
.byte 160,160,160,168,168,168,170,170,0,0,0,255,255,0,0,0,24,24,24,24,24,24,24,24,0,0,0,31,31,24,24,24,0,0,0,248,248,24,24,24,24,24,24,31,31,0,0,0,24,24,24,248,248,0,0,0
scenedataend:
.org $A200
; Full bitmap landmark renderer. Disk assets are 51 sectors each.
; Two 80-scanline blocks avoid ANTIC's 4K memory boundary.
landmap:
LDA #1
STA landismap
LDA #17
JMP landavailable
victoryview:
LDA edition
BNE.S victoryviewdone
LDA #3
STA landismap
LDA #19
JSR landavailable
victoryviewdone:
RTS
landshow:
LDA #0
STA landismap
LDX place
LDA landindex,X
CMP #255
BNE.S landavailable
CLC
RTS
landavailable:
STA landwhich
; Normal 64K XL/XE OS screen at $BC40. Do not overwrite a low screen.
LDA SAVMSC+1
CMP #$B0
BCC landreturn
CMP #$BD
BCS landreturn
LDA $02C5
STA landoldpf1
LDA $02C8
STA landoldbk
LDA $022F
STA landolddma
JSR sceneinit
LDA #$40
STA $D40E
LDA #0
STA $022F
STA $D400
; Disk reader (boot resident) inputs: sector, destination, count.
LDX landwhich
LDA landsectorlo,X
STA $08F0
LDA landsectorhi,X
STA $08F1
LDA #0
STA $08F2
LDA #$A1
STA $08F3
LDA #1
STA $08F4
JSR $0780
BCS landfailed
 ; PackBits compressed blocks. Each block expands to exactly 3200 bytes.
LDA #128
STA streampos
LDA #0
STA destlo
LDA #$80
STA desthi
JSR landdecode
BCS landfailed
LDA #0
STA destlo
LDA #$90
STA desthi
JSR landdecode
BCS landfailed
LDA landismap
CMP #1
BNE.S landnormalfooter
JSR markmap
landnormalfooter:
LDA landismap
BNE.S landnoengrave
LDA landwhich
CMP #6
BNE.S landnoengrave
JSR engraverock
landnoengrave:
LDA landwhich
JSR pmload
; Use ordinary screen RAM for the five-line footer only.
LDA SAVMSC
STA @TXT
LDA SAVMSC+1
STA @TXT+1
LDY #0
LDA #0
landclear:
STA (TXT),Y
INY
CPY #200
BCC.S landclear
LDA #0
STA txtinverse
STA txtmargin
STA txtcol
LDA landismap
CMP #2
BEQ loadingfooter
CMP #1
BNE.S landtitle
LDA #<maptitle
LDX #>maptitle
JSR print
LDA #155
JSR put
LDA #<maplast
LDX #>maplast
JSR print
JMP landprintplace
landtitle:
LDA landismap
CMP #3
BNE.S landprintplace
LDA #<valleytitle
LDX #>valleytitle
JSR print
JMP landdate
landprintplace:
LDX place
LDA placelo,X
PHA
LDA placehi,X
TAX
PLA
JSR print
landdate:
LDA #155
JSR put
LDA landismap
CMP #1
BEQ.S landpromptline
LDX month
LDA monthlo,X
PHA
LDA monthhi,X
TAX
PLA
JSR print
LDA #<str72
LDX #>str72
JSR print
LDA day
LDX #0
JSR number
JSR dateyear
; Insert description below title and date. Prompt always at row four.
LDA landismap
CMP #3
BEQ.S landpromptpos
LDX place
LDA desclo,X
PHA
LDA deschi,X
TAX
PLA
JSR print
landpromptpos:
LDA SAVMSC
CLC
ADC #160
STA @TXT
LDA SAVMSC+1
ADC #0
STA @TXT+1
LDA #0
STA txtcol
landpromptline:
LDA #<landprompt
LDX #>landprompt
JSR print
JMP landsetup
loadingfooter:
LDA #<loadtext
LDX #>loadtext
JSR print
JSR putloadnewline
LDA #<loadtown
LDX #>loadtown
JSR print
landsetup:
JSR centerfooter
LDA landismap
CMP #3
BNE.S landnormalcaption
LDA SAVMSC
STA @TXT
LDA SAVMSC+1
STA @TXT+1
LDY #79
valleycaption:
LDA (TXT),Y
ORA #128
STA (TXT),Y
DEY
BPL.S valleycaption
landnormalcaption:
; Copy display list (170 bytes) to $A000, outside bitmap and palette.
LDX #0
landdlcopy:
LDA landdl,X
STA $A000,X
INX
CPX #landdlend-landdl
BCC.S landdlcopy
LDA SAVMSC
STA $A000+landfooter-landdl+1
LDA SAVMSC+1
STA $A000+landfooter-landdl+2
; ANTIC E: 00=background, 01=PF0, 10=PF1, 11=PF2.
LDA $A100
STA $02C8
LDA $A101
STA $02C4
LDA $A102
STA $02C5
LDA $A103
STA $02C6
LDA #$E0
STA $02F4
LDA #0
STA $0230
LDA #$A0
STA $0231
LDA #4
STA landband
LDA #<landdli
STA $0200
LDA #>landdli
STA $0201
LDA #$C0
STA $D40E
LDA landolddma
ORA pmflags
STA $022F
LDA landismap
CMP #2
BEQ.S loadingwait
landwaitkey:
JSR key
CMP #32
BEQ.S landok
LDX landismap
CPX #3
BEQ.S landwaitkey
CMP #13
BNE.S landwaitkey
landok:
JSR landcleanup
SEC
RTS
loadingwait:
LDA RTC
STA loadtick
loadingloop:
LDA RTC
SEC
SBC loadtick
CMP #200
BCC.S loadingloop
JMP landcleanup
landfailed:
; Restore display and allow normal textual landmark information.
JSR landcleanup
LDA landismap
CMP #2
BEQ.S landreturn
LDA #<landerror
LDX #>landerror
JSR print
JSR key
CLC
RTS
landcleanup:
LDA #0
STA $022F
STA $D400
LDA #$40
STA $D40E
JSR pmoff
JSR fontinit
JSR sceneexit
LDA landoldpf1
STA $02C5
LDA landoldbk
STA $02C8
LDA landolddma
LDX landismap
CPX #3
BNE.S landrestoredma
STA transitiondma
JMP landreturn
landrestoredma:
STA $022F
landreturn:
CLC
RTS
landdli:
PHA
TXA
PHA
TYA
PHA
LDX landband
CPX #80
BCS.S landfootercolor
; Preload colors before WSYNC. All three writes complete in horizontal blank.
LDA $A101,X
LDY $A102,X
STA $D40A
STA $D016
STY $D017
LDA $A103,X
STA $D018
TXA
CLC
ADC #4
STA landband
JMP landdliend
landfootercolor:
LDA #4
STA landband
LDY #0
LDA #$0E
STA $D017
STY $D018
STY $D01A
landdliend:
PLA
TAY
PLA
TAX
PLA
RTI
; Read next compressed byte, buffering one SIO sector. Carry set on error.
landget:
LDY streampos
CPY #128
BCC.S landgetready
LDA #0
STA $08F2
LDA #$0A
STA $08F3
LDA #1
STA $08F4
; Verified by the palette load; no user interaction until stream completes.
JSR $0486
BCS.S landgeterror
LDY #0
landgetready:
LDA $0A00,Y
INY
STY streampos
CLC
RTS
landgeterror:
SEC
RTS
; Decode one 3200-byte block. End marker, bounds check and exact length.
landdecode:
LDA desthi
CLC
ADC #12
STA endhi
landtoken:
JSR landget
BCS.S decodeerror
CMP #128
BEQ.S decodeend
BCC.S decodeliteral
EOR #255
CLC
ADC #2
STA decodecount
JSR landget
BCS.S decodeerror
STA decodevalue
decoderun:
LDA decodevalue
JSR landwrite
BCS.S decodeerror
DEC decodecount
BNE.S decoderun
JMP landtoken
decodeliteral:
CLC
ADC #1
STA decodecount
literalnext:
JSR landget
BCS.S decodeerror
JSR landwrite
BCS.S decodeerror
DEC decodecount
BNE.S literalnext
JMP landtoken
decodeend:
LDA desthi
CMP endhi
BNE.S decodeerror
LDA destlo
CMP #128
BNE.S decodeerror
CLC
RTS
decodeerror:
SEC
RTS
landwrite:
PHA
LDA desthi
CMP endhi
BCC.S landwriteok
BNE.S landwritebad
LDA destlo
CMP #128
BCS.S landwritebad
landwriteok:
LDA destlo
STA @SRC
LDA desthi
STA @SRC+1
PLA
LDY #0
STA (SRC),Y
INC destlo
BNE.S landwritedone
INC desthi
landwritedone:
CLC
RTS
landwritebad:
PLA
SEC
RTS
; Mark last reached landmark, 4 pixels wide, 2 scanlines high.
markmap:
LDX place
LDA mapaddrlo,X
STA @SRC
LDA mapaddrhi,X
STA @SRC+1
LDY #0
LDA #255
STA (SRC),Y
LDY #40
STA (SRC),Y
RTS
landdl:
.byte $70,$4E,0,$80
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $4E,0,$90
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $8E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E
.byte $0E,$90
landfooter:
.byte $42,0,0,2,2,2,2,$41,0,$A0
landdlend:
landindex:
.byte 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,20
landcenters:
.byte 14,14,13,14,14,14,11,15,14,14,14,15,14,15,13,15,11
landsectorlo:
.byte 202,33,73,107,143,176,214,246,29,69,108,148,187,225,9,51,92,134,0,<1610,<1742
landsectorhi:
.byte 3,1,1,1,1,1,1,1,2,2,2,2,2,2,3,3,3,3,0,>1610,>1742
mapaddrlo:
.byte 252,129,103,252,225,70,124,178,217,159,37,52,146,160,135,77,220,<$8647
mapaddrhi:
.byte 148,148,147,145,144,140,139,138,144,139,139,138,137,136,135,136,137,>$8647
landismap:
.byte 0
streampos:
.byte 0
destlo:
.byte 0
desthi:
.byte 0
endhi:
.byte 0
decodecount:
.byte 0
decodevalue:
.byte 0
maptitle:
.text 'MAP OF THE OREGON TRAIL'
maplast:
.text 'LAST STOP: '
landwhich:
.byte 0
landoldpf1:
.byte 0
landoldbk:
.byte 0
landolddma:
.byte 0
landband:
.byte 0
valleytitle:
.text 'The Willamette Valley, Oregon'
landprompt:
.text 'PRESS SPACE BAR TO CONTINUE'
landerror:
.text 'ARTWORK DISK READ ERROR. PRESS A KEY.'
; Opening sequence: one fixed palette, native bitmap blue decoration,
; separate bitmap for the party; ordinary ANTIC 2 text rows.
introenter:
STA introkind
LDA SAVMSC+1
CMP #$B0
BCC introret
CMP #$BD
BCS introret
LDA $022F
STA introolddma
LDA #0
STA $022F
STA $D400
LDA $0230
STA oldlistlo
LDA $0231
STA oldlisthi
LDA $02F4
STA oldfont
LDA $02C4
STA oldpf0
LDA $02C5
STA introoldpf1
LDA $02C6
STA oldpf2
LDA $02C7
STA oldpf3
LDA $02C8
STA introoldbk
LDA $0200
STA olddlilo
LDA $0201
STA olddlihi
LDA #$40
STA $D40E
; Decorative motif: copy 8 rows x 40 bytes to $9900.
LDX #0
introbordercopy:
LDA introborder,X
STA $9900,X
INX
BNE.S introbordercopy
LDX #0
introborderlast:
LDA introborder+256,X
STA $9A00,X
INX
CPX #64
BCC.S introborderlast
LDA introkind
BEQ.S intromenuDL
CMP #2
BEQ.S intropanelDL
CMP #3
BEQ tombload
; Read the party bitmap only when naming a new party.
LDA #<PARTYSECTOR
STA $08F0
LDA #>PARTYSECTOR
STA $08F1
LDA #0
STA $08F2
LDA #$90
STA $08F3
LDA #18
STA $08F4
JSR $0780
BCS.S intromenuDL
LDA #18
JSR pmload
intropartysetup:
LDX #0
intropartycopy:
LDA intropartydl,X
STA $A000,X
INX
CPX #intropartydlend-intropartydl
BCC.S intropartycopy
LDA #<intropartytext-intropartydl
STA intropatch
JMP introdisplay
intromenuDL:
LDA #0
STA introkind
LDX #0
intromenucopy:
LDA intromenudl,X
STA $A000,X
INX
CPX #intromenudlend-intromenudl
BCC.S intromenucopy
LDA #<intromenutext-intromenudl
STA intropatch
JMP introdisplay
intropanelDL:
LDA #0
STA introkind
LDX #0
intropanelcopy:
LDA paneldl,X
STA $A000,X
INX
CPX #paneldlend-paneldl
BCC.S intropanelcopy
LDA #<panelhead-paneldl
STA intropatch
; LMS for body = screen + 80, footer = screen + 760.
CLC
LDA SAVMSC
ADC #80
STA $A000+panelbody-paneldl+1
LDA SAVMSC+1
ADC #0
STA $A000+panelbody-paneldl+2
CLC
LDA SAVMSC
ADC #<760
STA $A000+panelfoot-paneldl+1
LDA SAVMSC+1
ADC #>760
STA $A000+panelfoot-paneldl+2
introdisplay:
LDX intropatch
LDA SAVMSC
STA $A001,X
STA @TXT
LDA SAVMSC+1
STA $A002,X
STA @TXT+1
LDA #0
STA txtinverse
STA $02C6
STA $02C8
LDA #2
STA txtmargin
STA txtcol
LDA #$9A
STA $02C4
LDA #$0E
STA $02C5
LDA introkind
BEQ.S intropaletteend
CMP #3
BNE.S intropartycolors
LDA #$0E
STA $02C4
JMP intropartycolors
intropartycolors:
LDA #$36
STA $02C6
LDA #<partydli
STA $0200
LDA #>partydli
STA $0201
LDA #$C0
STA $D40E
intropaletteend:
LDA #$E0
STA $02F4
LDA #0
STA $0230
LDA #$A0
STA $0231
LDA #1
STA sceneactive
STA introactive
LDA introolddma
ORA pmflags
STA $022F
introret:
RTS
introexit:
LDA introactive
BEQ.S introret
LDA #0
STA introactive
STA $022F
STA $D400
JSR pmoff
JSR sceneexit
LDA introoldpf1
STA $02C5
LDA introoldbk
STA $02C8
LDA introolddma
STA $022F
RTS
wagonloading:
LDA place
BNE.S wagonloadret
LDA loadedwagon
BNE.S wagonloadret
LDA #1
STA loadedwagon
LDA #2
STA landismap
LDA #0
JSR landavailable
wagonloadret:
RTS
putloadnewline:
LDA #155
JMP put
introactive:
.byte 0
introkind:
.byte 0
introolddma:
.byte 0
introoldpf1:
.byte 0
introoldbk:
.byte 0
intropatch:
.byte 0
loadedwagon:
.byte 0
loadtick:
.byte 0
introprof:
.text 'Many kinds of people made the\ntrip to Oregon.\n\nYou may:\n\n1. Be a banker from Boston\n2. Be a carpenter from Ohio\n3. Be a farmer from Illinois\n4. Find out the differences\n   between these choices\n5. Select game mode\n'
introhelp:
.text 'Traveling to Oregon is not easy!\n\nA banker has $1600, a carpenter\n$800 and a farmer $400.\n\nThe less money you start with,\nthe higher your score multiplier.\n\nBuy supplies, hunt and rest.\nPress RETURN to pause travel.\n\nPress SPACE BAR to continue.'
introdepart:
.text 'It is 1848. Your jumping off\nplace for Oregon is Independence,\nMissouri. You must decide which\nmonth to leave Independence.\n\n1. March\n2. April\n3. May\n4. June\n5. July\n6. Ask for advice\n\nWhat is your choice?'
introadvice:
.text 'If you leave too early, there\nmay not be grass for your oxen.\nIf you leave too late, winter\nmay catch you in the mountains.\n\nApril or May is a good time to\nbegin your journey.\n\nPress SPACE BAR to continue.'
loadtext:
.text 'NOW LOADING THE WAGON...'
loadtown:
.text 'INDEPENDENCE, MISSOURI'
intromenudl:
.byte $70,$70,$4E,0,153
.byte $0E,$0E,$0E,$0E,$0E,$0E,$0E
intromenutext:
.byte $42,0,0,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
.byte $4E,0,$99,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$41,0,$A0
intromenudlend:
intropartydl:
.byte $70,$70,$4E,0,144
.byte $0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$0E
.byte $90
intropartytext:
.byte $42,0,0,2,2,2,2,2,2,2,2,2,2,2,2,2
.byte $4E,0,$99,$0E,$0E,$0E,$0E,$0E,$0E,$0E,$41,0,$A0
intropartydlend:
introborder:
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,4,4,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,20,1,16,5,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,21,85,85,85,85,85,85,85,85,85,85,85
.byte 85,5,65,64,64,80,80,21,85,85,85,85,85,85,85,85,85,85,85,85,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,80,0,16,1,0,5,64,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,21,85,85,85,85,85,85,85,85,85,85,85,85,85,85,85,64,0,5,20,0,0,85,85,85,85,85,85,85,85,85
.byte 85,85,85,85,85,85,84,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,80,0,64,5,64,0
.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,5,80,5,80,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
.byte 0,0,0,0,0,0,0,0,0,0,0,5,80,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
PARTYSECTOR = 931
mattitemmap0:
.byte 0,0,0,1,2,3,4,5,6,0,0,7,8,9,10,11,12,13,14,15,16,17,18,19
.byte 20,21,22,23,24,25,26,27,28,29,0,0,0,30,31,32,33,34,35,36,37,38,0,0
.byte 0,39,40,41,42,0,43,44,0,0,0,0
mattitemdata0:
.byte 0,0,0,64,64,64,64,17,0,0,0,0,1,1,1,85,0,0,0,80,0,0,0,0
.byte 0,0,0,0,0,0,0,5,0,0,0,0,0,0,0,85,0,0,0,0,0,0,0,80
.byte 0,0,0,0,0,0,0,192,0,0,0,4,4,4,4,1,0,0,0,0,0,0,0,42
.byte 0,0,0,5,16,16,16,96,17,5,5,21,21,21,84,80,85,85,85,85,85,85,0,170
.byte 64,127,127,85,87,87,3,170,85,245,245,125,253,213,245,5,85,85,85,85,85,85,85,85
.byte 93,95,95,95,87,87,80,92,0,212,252,253,255,255,255,253,0,3,15,240,0,64,64,0
.byte 192,0,0,0,0,0,0,0,1,0,0,2,2,2,3,2,42,106,170,138,170,170,234,190
.byte 105,165,169,170,170,170,170,170,74,127,255,171,151,150,85,85,170,170,170,234,234,170,170,170
.byte 170,170,170,170,170,170,170,170,96,86,85,85,149,149,149,149,21,133,69,111,112,88,88,96
.byte 92,112,240,0,0,0,0,0,253,117,84,84,84,20,20,20,170,10,2,0,0,0,0,0
.byte 170,162,0,40,40,40,40,40,85,85,149,5,1,0,0,0,170,106,106,170,165,160,160,160
.byte 170,170,170,170,170,0,0,0,149,169,170,170,170,130,2,2,96,160,128,128,128,128,128,128
.byte 0,0,0,0,0,3,0,0,20,20,16,80,80,240,0,0,0,0,0,0,3,0,0,0
.byte 40,40,160,160,240,0,0,0,0,0,0,2,2,15,0,0,160,160,128,128,128,192,0,0
.byte 2,2,2,10,10,63,0,0,128,128,0,0,0,0,0,0
mattitemmap1:
.byte 0,0,1,2,0,0,0,0,0,0,0,0,0,3,4,5,6,7,8,9,10,11,0,0
.byte 12,13,14,14,15,16,17,17,18,19,0,0,20,21,22,14,23,24,25,26,27,28,29,30
.byte 0,31,32,33,34,35,36,37,38,39,40,41
mattitemdata1:
.byte 0,0,0,0,0,0,0,1,0,0,0,0,0,0,64,16,0,0,0,42,47,47,42,170
.byte 1,4,0,170,255,255,170,170,16,4,0,168,252,254,170,170,0,0,0,0,0,0,0,128
.byte 0,0,0,0,1,21,63,63,0,0,0,21,85,85,255,255,0,0,0,85,85,85,255,255
.byte 0,0,0,64,84,85,255,255,0,0,0,0,0,64,192,192,0,0,0,0,0,2,2,2
.byte 170,170,170,154,154,154,154,154,170,170,170,170,170,170,170,170,128,128,160,160,160,160,168,168
.byte 61,61,61,21,61,61,61,61,255,255,255,85,255,255,255,255,223,223,223,85,223,223,223,223
.byte 192,192,192,64,192,192,192,192,2,2,2,10,10,10,2,2,166,166,166,166,166,169,169,170
.byte 170,170,170,170,170,170,170,106,168,168,170,170,170,170,168,168,61,61,61,61,21,61,61,63
.byte 255,255,255,255,85,255,255,255,255,255,255,255,85,255,255,254,223,223,223,223,90,234,175,174
.byte 192,192,192,234,170,171,254,170,0,0,42,170,171,255,170,165,0,128,160,160,168,168,170,104
.byte 170,170,42,0,0,0,0,0,106,170,170,0,0,0,0,0,170,170,170,0,0,0,0,0
.byte 168,160,160,0,0,0,0,0,63,15,3,0,0,0,0,0,255,255,255,63,0,0,0,0
.byte 250,254,255,255,0,0,0,0,170,165,170,234,0,0,0,0,149,106,170,170,0,0,0,0
.byte 90,170,170,170,0,0,0,0,168,160,160,128,0,0,0,0
mattitemmap2:
.byte 0,0,0,0,0,0,0,0,1,0,0,0,2,3,4,5,6,7,8,9,10,11,12,0
.byte 0,13,14,15,16,145,146,147,148,149,150,151,24,25,26,27,28,157,158,159,160,161,162,163
.byte 36,37,37,37,37,38,167,0,0,0,0,0
mattitemdata2:
.byte 0,0,0,0,0,0,0,128,0,3,3,3,3,3,3,3,0,255,255,127,127,127,127,127
.byte 0,240,240,240,240,240,240,240,0,255,255,223,223,223,223,223,0,252,252,252,252,252,252,252
.byte 0,10,10,10,10,10,42,42,2,170,170,85,170,170,170,170,170,170,170,170,85,170,165,170
.byte 168,170,169,150,106,170,170,85,0,128,106,170,170,170,170,170,0,0,0,160,170,170,168,168
.byte 127,127,127,127,127,127,127,127,192,192,192,192,192,192,192,192,31,31,31,31,31,31,31,31
.byte 240,240,240,240,240,240,240,240,42,42,15,58,63,63,63,255,170,170,250,175,255,255,255,255
.byte 170,170,170,255,255,255,255,255,170,170,170,254,255,255,255,255,86,170,170,170,255,255,255,255
.byte 160,175,175,175,186,255,255,255,0,0,240,240,240,240,240,240,1,1,7,5,15,15,15,15
.byte 255,255,255,85,255,255,255,255,252,255,253,85,255,255,255,255,127,127,255,85,255,255,255,255
.byte 255,255,255,85,253,255,255,255,255,255,255,255,255,255,95,87,255,255,255,255,170,255,255,255
.byte 255,255,255,170,255,255,255,255,255,255,250,175,255,255,255,0,255,255,170,255,255,255,240,0
.byte 255,170,255,255,255,255,0,0,192,192,192,192,192,192,0,0,15,0,0,0,0,0,0,0
.byte 255,0,0,0,0,0,0,0,252,0,0,0,0,0,0,0,192,0,0,0,0,0,0,0
mattitemmap3:
.byte 0,0,0,1,2,3,4,5,6,7,0,0,0,0,8,9,10,11,12,13,14,15,16,0
.byte 0,17,18,19,19,19,20,20,20,21,22,23,0,24,25,26,27,28,29,30,31,32,33,0
.byte 0,0,34,35,36,36,37,38,38,38,39,0
mattitemdata3:
.byte 0,0,0,0,0,0,170,170,0,0,0,0,0,0,170,171,0,0,0,0,0,0,170,255
.byte 0,0,0,0,0,170,170,255,0,0,0,0,0,170,191,234,0,0,0,0,0,170,254,170
.byte 0,0,0,0,128,160,168,170,2,2,10,10,42,42,135,11,191,170,170,170,168,1,87,91
.byte 254,170,170,169,21,85,87,91,170,170,170,85,85,85,87,91,170,170,170,90,87,91,91,91
.byte 170,170,170,170,87,91,91,91,170,170,170,170,167,91,91,91,170,170,170,170,170,170,85,85
.byte 0,128,160,168,160,160,176,112,0,5,13,13,15,15,15,63,91,91,91,91,91,223,223,245
.byte 91,91,91,91,91,95,95,85,91,91,91,95,95,85,85,85,85,85,85,85,85,85,87,87
.byte 252,252,255,255,255,255,255,255,0,0,0,0,192,192,0,0,63,63,63,63,63,15,3,0
.byte 253,253,255,255,253,255,255,63,85,85,127,255,85,255,255,255,85,85,255,253,87,255,255,255
.byte 85,85,255,85,255,255,255,255,85,95,255,85,255,255,255,255,85,255,255,85,255,255,255,255
.byte 85,255,213,127,255,255,255,255,87,255,85,255,255,255,255,255,255,255,124,252,252,252,240,240
.byte 15,3,0,0,0,0,0,0,255,255,192,0,0,0,0,0,255,255,0,0,0,0,0,0
.byte 255,252,0,0,0,0,0,0,255,0,0,0,0,0,0,0,240,0,0,0,0,0,0,0
mattitemmap4:
.byte 0,0,0,0,1,2,3,4,0,0,0,0,0,0,0,5,6,7,8,9,10,0,0,0
.byte 0,0,0,11,12,13,14,15,16,0,0,0,0,0,0,17,18,19,20,21,22,0,0,0
.byte 0,0,0,0,23,24,25,26,0,0,0,0
mattitemdata4:
.byte 0,0,0,0,0,2,10,43,0,0,0,42,170,191,255,245,0,0,0,160,168,250,254,255
.byte 0,0,0,0,0,0,128,160,0,0,0,2,2,2,2,11,47,175,191,148,245,245,241,241
.byte 245,197,5,5,5,5,69,69,63,15,3,1,5,5,20,20,224,232,248,122,254,62,62,63
.byte 0,0,0,0,0,0,0,128,11,11,11,11,11,11,11,11,192,192,192,213,213,192,192,192
.byte 87,95,63,127,126,63,63,31,80,208,240,240,245,245,240,212,15,15,15,15,95,95,15,15
.byte 128,128,128,128,128,128,128,128,11,11,2,2,2,2,0,0,192,240,240,241,253,181,191,175
.byte 23,81,81,65,65,1,1,193,84,69,69,65,65,64,67,79,15,63,62,126,126,90,248,232
.byte 128,128,0,0,0,0,0,0,47,43,10,2,0,0,0,0,241,253,255,191,170,42,0,0
.byte 127,127,254,250,168,160,0,0,224,160,128,0,0,0,0,0
mattitemmap5:
.byte 0,0,0,0,0,0,0,0,0,1,2,0,0,0,0,0,0,0,3,4,5,6,7,0
.byte 0,0,0,8,9,10,11,12,13,14,15,0,0,16,17,18,19,20,21,0,0,0,0,0
.byte 0,22,23,24,0,0,0,0,0,0,0,0
mattitemdata5:
.byte 0,0,0,0,0,2,42,170,0,0,0,0,0,0,128,160,0,0,0,0,0,3,15,61
.byte 0,0,0,15,61,245,85,95,10,58,250,214,86,126,255,255,170,170,186,174,171,170,170,234
.byte 168,170,170,170,170,234,170,168,0,0,0,0,0,0,3,61,0,0,0,3,61,245,85,95
.byte 3,15,245,213,87,127,255,255,213,87,95,255,255,255,255,255,127,255,255,255,255,252,240,0
.byte 255,255,252,240,0,0,0,0,250,194,0,0,0,0,0,0,128,0,0,0,0,0,0,0
.byte 0,0,10,42,42,43,42,42,32,171,170,170,170,170,234,186,213,87,95,191,175,175,175,175
.byte 127,255,255,255,255,255,240,192,255,255,255,240,192,0,0,0,252,192,0,0,0,0,0,0
.byte 42,42,10,0,0,0,0,0,174,170,170,168,32,0,0,0,172,160,128,0,0,0,0,0
mattitemmap6:
.byte 0,0,0,0,0,0,0,0,1,2,3,0,0,0,0,0,0,0,4,5,6,7,8,9
.byte 0,0,0,10,11,12,13,14,15,16,0,0,0,17,18,19,20,21,22,0,0,0,0,0
.byte 0,23,24,25,0,0,0,0,0,0,0,0
mattitemdata6:
.byte 0,0,0,0,0,0,0,15,0,0,0,0,0,0,0,234,0,0,0,0,0,8,170,170
.byte 0,0,0,0,0,3,15,61,0,0,3,63,245,213,87,95,63,245,213,87,95,255,255,255
.byte 234,106,90,250,250,254,255,255,170,162,170,170,170,170,168,32,128,160,160,160,160,128,0,0
.byte 0,0,0,0,0,0,0,3,0,0,0,0,3,13,53,213,0,15,61,245,213,95,127,255
.byte 213,87,95,127,255,255,255,255,127,255,255,255,255,252,240,192,255,255,255,240,192,0,0,0
.byte 240,192,0,0,0,0,0,0,0,0,0,0,0,0,2,13,0,0,0,3,13,213,87,159
.byte 15,53,213,87,95,127,255,255,87,95,255,255,255,255,252,240,255,255,255,252,240,0,0,0
.byte 252,240,192,0,0,0,0,0,15,15,15,15,0,0,0,0,111,251,254,255,0,0,0,0
.byte 255,252,192,0,0,0,0,0
mattitemmaplo:
.byte <mattitemmap0,<mattitemmap1,<mattitemmap2,<mattitemmap3,<mattitemmap4,<mattitemmap5,<mattitemmap6
mattitemmaphi:
.byte >mattitemmap0,>mattitemmap1,>mattitemmap2,>mattitemmap3,>mattitemmap4,>mattitemmap5,>mattitemmap6
mattitemdatalo:
.byte <mattitemdata0,<mattitemdata1,<mattitemdata2,<mattitemdata3,<mattitemdata4,<mattitemdata5,<mattitemdata6
mattitemdatahi:
.byte >mattitemdata0,>mattitemdata1,>mattitemdata2,>mattitemdata3,>mattitemdata4,>mattitemdata5,>mattitemdata6
mattitemlenlo:
.byte 96,72,56,56,208,192,200
mattitemlenhi:
.byte 1,1,1,1,0,0,0

; Two reusable bordered information screens.
paneldl:
.byte $70,$70
panelhead:
.byte $42,0,0,2
.byte $4E,0,$99,$0E,$0E,$0E,$0E,$0E,$0E,$0E
panelbody:
.byte $42,0,0,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
.byte $4E,0,$99,$0E,$0E,$0E,$0E,$0E,$0E,$0E
panelfoot:
.byte $42,0,0,$41,0,$A0
paneldlend:
panelopen:
JSR clear
LDA #2
JMP introenter
panelcontinue:
LDA introactive
BEQ.S panelplain
CLC
LDA SAVMSC
ADC #<760
STA @TXT
LDA SAVMSC+1
ADC #>760
STA @TXT+1
LDA #6
STA txtcol
panelplain:
LDA #<landprompt
LDX #>landprompt
JSR print
panelkey:
JSR key
CMP #32
BEQ.S paneldone
CMP #27
BEQ.S paneldone
CMP #13
BEQ.S paneldone
JMP panelkey
paneldone:
JMP introexit
riverbrief:
LDA edition
BNE riverbriefend
JSR panelopen
LDX place
LDA #8
STA txtcol
LDA placelo,X
PHA
LDA placehi,X
TAX
PLA
JSR print
LDA #<crossheading
LDX #>crossheading
JSR print
LDA #12
STA txtcol
LDX month
LDA monthlo,X
PHA
LDA monthhi,X
TAX
PLA
JSR print
LDA #<str72
LDX #>str72
JSR print
LDA day
LDX #0
JSR number
JSR dateyear
LDA #<riverbrief1
LDX #>riverbrief1
JSR print
LDX place
LDA riverwidthlo,X
PHA
LDA riverwidthhi,X
TAX
PLA
JSR number
LDA #<riverbrief2
LDX #>riverbrief2
JSR print
LDA depth
LDX #0
JSR number
LDA #<riverbrief3
LDX #>riverbrief3
JSR print
JSR panelcontinue
riverbriefend:
RTS
riverwidthlo:
.byte 0,120,44,0,0,0,0,0,0,144,0,0,32
riverwidthhi:
.byte 0,2,1,0,0,0,0,0,0,1,0,0,3
riverbrief1:
.text '\nYou must cross the river in order\nto continue. The river at this\npoint is currently '
riverbrief2:
.text ' feet across\nand '
riverbrief3:
.text ' feet deep in the middle.\n\n'
; Wagon breakdown modal, on the existing travel graphics screen.
breakdialog:
LDX #47
breakpatch1:
LDA brokenart,X
STA $8648,X
DEX
BPL.S breakpatch1
LDX #95
breakpatch2:
LDA brokenart+48,X
STA $8698,X
DEX
BPL.S breakpatch2
LDA #<brokenpose
STA @SRC
LDA #>brokenpose
STA @SRC+1
; scenewagon pointer is normally set here; keep pointer and draw at row 5.
CLC
LDA SAVMSC
ADC #<200
STA @PTR
LDA SAVMSC+1
ADC #>200
STA @PTR+1
JSR scwagondraw
JSR sceneframe
LDX brokenpart
LDA breaklo,X
PHA
LDA breakhi,X
TAX
PLA
JSR print
LDA #<breakask
LDX #>breakask
JSR print
breakkey:
JSR key
CMP #89
BEQ.S breakkeydone
CMP #121
BEQ.S breakyes
CMP #78
BEQ.S breakkeydone
CMP #110
BNE.S breakkey
RTS
breakyes:
LDA #89
breakkeydone:
RTS
breakrepaired:
LDA #<breaksuccess
STA eventptr
LDA #>breaksuccess
STA eventptr+1
breaknotice:
LDA sceneactive
BEQ.S breaknotdone
JSR classictravelview
JSR sceneframe
LDA eventptr
LDX eventptr+1
JSR print
JMP eventack
breaknotdone:
RTS
breaksuccess:
.text 'You repaired the wagon.'
breakcontinue:
.text '\nPress SPACE to continue.'
findmsg:
.text 'Abandoned wagon:\nFound 1 wheel.'
findfoodmsg:
.text 'Abandoned wagon:\nFound 20 lb food.'
diseaseloss:
.byte 30,40,45,25,35,30,20,15
; Centre the five footer rows without changing their contents. TXT points to row.
centerfooter:
LDA SAVMSC
STA @TXT
LDA SAVMSC+1
STA @TXT+1
LDA #5
STA centerrows
centerrow:
LDY #39
centerscan:
LDA (TXT),Y
BNE.S centerfound
DEY
BPL.S centerscan
JMP centernext
centerfound:
STY centerlast
LDA #39
SEC
SBC centerlast
LSR A
BEQ.S centernext
STA centershift
centerloop:
LDY centerlast
LDA (TXT),Y
PHA
TYA
CLC
ADC centershift
TAY
PLA
STA (TXT),Y
DEC centerlast
BPL.S centerloop
LDY centershift
DEY
LDA #0
centerblank:
STA (TXT),Y
DEY
BPL.S centerblank
centernext:
JSR scnewline
DEC centerrows
BNE.S centerrow
RTS
centerrows:
.byte 0
centerlast:
.byte 0
centershift:
.byte 0
crossreport:
; Let the player see the wreck before displaying the loss report.
LDA #48
JSR crosswait
JSR crossreportprep
LDX #6
crossreportdl:
LDA #2
STA $8809,X
DEX
BPL.S crossreportdl
CLC
LDA SAVMSC
ADC #<240
STA @PTR
LDA SAVMSC+1
ADC #>240
STA @PTR+1
LDX #0
crossreportrow:
LDY #0
crossreportcell:
LDA #0
CPY #3
BCC.S crossreportwrite
CPY #37
BCS.S crossreportwrite
CPX #0
BEQ.S crossreporttop
CPX #6
BEQ.S crossreportedge
CPY #3
BNE.S crossreportright
LDA #125
JMP crossreportwrite
crossreportright:
CPY #36
BNE.S crossreportwrite
LDA #126
JMP crossreportwrite
crossreporttop:
LDA #127
JMP crossreportwrite
crossreportedge:
LDA #124
crossreportwrite:
STA (PTR),Y
INY
CPY #40
BCC.S crossreportcell
JSR nextrow
INX
CPX #7
BCC.S crossreportrow
CLC
LDA SAVMSC
ADC #<280
STA @TXT
LDA SAVMSC+1
ADC #>280
STA @TXT+1
LDA #4
STA txtmargin
STA txtcol
LDA crossmethod
BEQ.S crossreportford
LDA #<crossmodalfloat
LDX #>crossmodalfloat
JMP crossreporttitle
crossreportford:
LDA #<crossmodalford
LDX #>crossmodalford
crossreporttitle:
JSR print
LDA #<crossmodallost
LDX #>crossmodallost
JSR print
LDA crossfoodlost
LDX #0
JSR number
LDA #<crossmodalfood
LDX #>crossmodalfood
JSR print
LDA crossoxlost
BEQ.S crossreporthurt
LDX #0
JSR number
LDA #<crossmodalox
LDX #>crossmodalox
JSR print
crossreporthurt:
JSR riverextra_report
CLC
LDA SAVMSC
ADC #<840
STA @TXT
LDA SAVMSC+1
ADC #>840
STA @TXT+1
LDA #7
STA txtcol
LDA #<crossmodalkey
LDX #>crossmodalkey
JSR print
crossreportkey:
JSR key
CMP #32
BEQ.S crossreportexit
CMP #13
BEQ.S crossreportexit
CMP #155
BNE.S crossreportkey
crossreportexit:
JMP sceneexit
str5:
.text 'HOW TO PLAY\n\n'
personstatus:
LDX person
LDA health,X
BEQ.S persondead
LDA illness,X
BEQ.S personwell
LDX #0
JSR number
LDA #<recovertext
LDX #>recovertext
JMP print
personwell:
LDA #<welltext
LDX #>welltext
JMP print
persondead:
LDA #<str39
LDX #>str39
JMP print
recovertext:
.text ' DAYS TO RECOVER'
welltext:
.text 'WELL'
landend:
