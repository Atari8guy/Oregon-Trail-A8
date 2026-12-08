PTR = $CB
DST = $CD
G = $CF
initvideo:
LDA #0
STA $022F
STA $D400
STA $D01D
STA $026F
STA $D01B
LDA #$40
STA $D40E
LDA #$20
STA $02C6
STA $D018
LDA #$2E
STA $02C5
STA $D017
LDA #0
STA $02C8
STA $D01A
LDA #<displaylist
STA $0230
STA $D402
LDA #>displaylist
STA $0231
STA $D403
STA activeDL
RTS
initkeys:
LDA #3
STA $03A2
LDA #<keyname
STA $03A4
LDA #>keyname
STA $03A5
LDA #4
STA $03AA
LDA #0
STA $03AB
LDX #$60
JSR $E456
RTS
keyname:
.byte 75,58,155
key:
LDA #7
STA $03A2
LDA #0
STA $03A8
STA $03A9
LDX #$60
JSR $E456
RTS
clear:
LDA #0
STA $022F
STA $D400
STA column
STA row
STA top
LDX #0
clearrows:
STX clearslot
JSR clearrow
LDX clearslot
INX
CPX #25
BCC clearrows
JSR updateDL
LDA #34
STA $022F
STA $D400
RTS
clearrow:
LDA rowlo,X
STA @DST
LDA rowhi,X
STA @DST+1
LDY #0
LDA #0
crloop:
STA (DST),Y
INY
BNE crloop
INC @DST+1
crloop2:
STA (DST),Y
INY
CPY #64
BCC crloop2
RTS
updateDL:
; Build the inactive display list. Both lists share low byte zero.
LDA activeDL
EOR #1
STA nextDL
STA @DST+1
LDA #0
STA @DST
LDA top
STA dlrow
LDY #4
udloop:
LDX dlrow
LDA rowlo,X
STA (DST),Y
INY
LDA rowhi,X
STA (DST),Y
INC dlrow
LDA dlrow
CMP #25
BCC udnext
LDA #0
STA dlrow
udnext:
TYA
CLC
ADC #9
TAY
CPY #244
BCC udloop
; Publish one byte atomically; OS VBI copies SDLST into ANTIC.
LDA nextDL
STA $0231
STA activeDL
; Wait for the OS VBI before allowing reuse of the old list.
LDA $14
udwait:
CMP $14
BEQ.S udwait
RTS
newline:
LDA #0
STA column
INC row
LDA row
CMP #24
BCC nlend
DEC row
; Clear the spare row (not currently visible) before scrolling.
LDX top
BNE nlspare
LDX #25
nlspare:
DEX
JSR clearrow
INC top
LDA top
CMP #25
BCC nlupdate
LDA #0
STA top
nlupdate:
JSR updateDL
nlend:
RTS
; ASCII uppercase, 5 pixels per character, 64 columns. 4 pixel glyph + gap.
put:
CMP #124
BNE.S putnormal
LDA #91
putnormal:
CMP #10
BEQ newline
CMP #155
BEQ newline
CMP #32
BCS putrange
LDA #32
putrange:
CMP #96
BCC putascii
CMP #123
BCS putunknown
SEC
SBC #32
JMP putascii
putunknown:
LDA #63
putascii:
CMP #96
BCC putvalid
LDA #63
putvalid:
SEC
SBC #32
TAX
LDA fontlo,X
STA @G
LDA fonthi,X
STA @G+1
LDA row
CLC
ADC top
CMP #25
BCC putrow
SBC #25
putrow:
TAX
LDA rowlo,X
STA @DST
LDA rowhi,X
STA @DST+1
LDX column
LDA shift,X
STA bitshift
LDA bytecol,X
CLC
ADC @DST
STA @DST
BCC putdest
INC @DST+1
putdest:
LDA #0
STA glyphrow
putloop:
LDY glyphrow
LDA (G),Y
STA pixhi
LDA #0
STA pixlo
LDA #$F8
STA maskhi
LDA #0
STA masklo
LDX bitshift
BEQ putblend
putshift:
LSR pixhi
ROR pixlo
LSR maskhi
ROR masklo
DEX
BNE putshift
putblend:
LDY #0
LDA maskhi
EOR #255
AND (DST),Y
ORA pixhi
STA (DST),Y
LDA masklo
BEQ putnext
INY
LDA masklo
EOR #255
AND (DST),Y
ORA pixlo
STA (DST),Y
putnext:
CLC
LDA @DST
ADC #40
STA @DST
BCC putrownext
INC @DST+1
putrownext:
INC glyphrow
LDA glyphrow
CMP #8
BCC putloop
INC column
LDA column
CMP #64
BCC putdone
JSR newline
putdone:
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
BEQ printdone
JSR put
INC strptr
BNE printloop
INC strptr+1
JMP printloop
printdone:
RTS
; Wait for RETURN without echo or newline, keeping a full page visible.
waitreturn:
JSR key
CMP #27
BEQ exitmainframe
CMP #155
BEQ waitreturndone
CMP #13
BNE waitreturn
waitreturndone:
RTS
inputword:
LDA #0
STA inputlen
wordloop:
JSR key
CMP #27
BEQ exitmainframe
CMP #155
BEQ worddone
CMP #13
BEQ worddone
CMP #126
BEQ worddelete
AND #127
CMP #97
BCC wordupper
CMP #123
BCS wordupper
SEC
SBC #32
wordupper:
CMP #32
BCC wordloop
CMP #96
BCS wordloop
LDX inputlen
CPX #12
BCS wordloop
STA wordbuf,X
INC inputlen
JSR put
JMP wordloop
worddelete:
LDA inputlen
BEQ wordloop
LDA column
BEQ wordloop
DEC inputlen
DEC column
LDA #32
JSR put
DEC column
JMP wordloop
exitmainframe:
JMP $08A0
worddone:
LDA timingactive
BEQ worduntimed
JSR clockread
LDA #0
STA timingactive
worduntimed:
LDX inputlen
LDA #0
STA wordbuf,X
JSR newline
RTS
inputnum:
JSR inputword
LDA #0
STA inputvalue
STA inputvalue+1
LDX #0
LDA inputlen
BEQ numinvalid
CMP #3
BCS numchecklen
JMP numparse
numchecklen:
CMP #4
BCS numinvalid
numparse:
LDA wordbuf,X
BEQ inputdone
CMP #48
BCC numinvalid
CMP #58
BCS numinvalid
SEC
SBC #48
STA diginput
; multiply current number by 10
LDA inputvalue
STA multold
LDA inputvalue+1
STA multold+1
ASL inputvalue
ROL inputvalue+1
ASL inputvalue
ROL inputvalue+1
CLC
LDA inputvalue
ADC multold
STA inputvalue
LDA inputvalue+1
ADC multold+1
STA inputvalue+1
ASL inputvalue
ROL inputvalue+1
CLC
LDA inputvalue
ADC diginput
STA inputvalue
LDA inputvalue+1
ADC #0
STA inputvalue+1
INX
JMP numparse
numinvalid:
LDA #255
STA inputvalue
STA inputvalue+1
inputdone:
RTS
randbelow:
STA randmax
LDA #255
randlimitloop:
CMP randmax
BCC randlimitdone
SEC
SBC randmax
JMP randlimitloop
randlimitdone:
EOR #255
STA randlimit
randtry:
LDA $D20A
CMP randlimit
BCC randreduce
JMP randtry
randreduce:
CMP randmax
BCC randend
SEC
SBC randmax
JMP randreduce
randend:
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
tenshi:
.byte 39,3,0,0,0
column:
.byte 0
row:
.byte 0
top:
.byte 0
clearslot:
.byte 0
dlrow:
.byte 0
activeDL:
.byte 0
nextDL:
.byte 0
glyphrow:
.byte 0
bitshift:
.byte 0
pixhi:
.byte 0
pixlo:
.byte 0
maskhi:
.byte 0
masklo:
.byte 0
strptr:
.word 0
inputvalue:
.word 0
inputlen:
.byte 0
wordbuf:
.fill 13
multold:
.word 0
diginput:
.byte 0
randmax:
.byte 0
randlimit:
.byte 0
expected:
.word 0
; Capture RTCLOK before echoing the final newline. Retry if upper bytes
; change during the read, including rollover from $FFFFFF to zero.
clockread:
LDA $12
STA clockend+2
LDA $13
STA clockend+1
LDA $14
STA clockend
LDA $13
CMP clockend+1
BNE.S clockread
LDA $12
CMP clockend+2
BNE.S clockread
RTS
clockstart:
.fill 3
clockend:
.fill 3
elapsed:
.fill 3
timingactive:
.byte 0
nval:
.word 0
divisor:
.word 0
digitpos:
.byte 0
leading:
.byte 0
digit:
.byte 0
