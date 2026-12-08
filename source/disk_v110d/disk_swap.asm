; Logical-to-physical mapping. All graphical assets reside on D2.
startlo:
.byte 1,150,132,193,33,190,41,96,64,74,124,144,10
starthi:
.byte 0,5,6,9,1,3,4,4,6,6,6,6,7
endlo:
.byte 27,63,139,144,186,5,89,133,72,113,131,249,54
endhi:
.byte 1,6,6,10,3,4,4,4,6,6,6,6,7
offsetlo:
.byte 0,122,190,243,32,35,70,76,6,7,17,29,45
offsethi:
.byte 0,4,4,7,1,1,1,1,3,3,3,3,3
units:
.byte 1,1,1,1,2,2,2,2,2,2,2,2,2
; On an asset read failure, retry once after verifying the media.
; A second failure requests operator intervention, as in v1.1c.
.org $0460
retried:
.byte 0
recover:
LDA retried
BNE.S recoverprompt
INC retried
JMP ensure
recoverprompt:
JSR prompt
JMP ensure
.org $0480
; Resident disk mapping and manager in application RAM $0400-$06ff, BASIC disabled.
; No floating-point OS routines are used. $0680-$06ff is the media ID buffer.
JMP range
JMP detect
; $0486: continuation only, during an uninterrupted compressed bitmap stream.
JMP next
mode = $08F5
promptdl = $08BA
prompttext = $08C7
probe:
STA wanted
JSR dcb
LDA #$80
STA $0304
LDA #6
STA $0305
LDX wanted
LDA idlo-1,X
STA $030A
LDA idhi-1,X
STA $030B
JSR $E459
CLD
TYA
BMI.S bad
LDX wanted
CPX #1
BNE.S iddata
LDX #7
idbootloop:
LDA $0689,X
CMP bootid,X
BNE.S bad
DEX
BPL.S idbootloop
CLC
RTS
iddata:
LDX #7
idloop:
LDA $0680,X
CMP dataid,X
BNE.S bad
DEX
BPL.S idloop
CLC
RTS
bad:
SEC
RTS
idlo:
.byte 1,<1040
idhi:
.byte 0,>1040
bootid:
.byte 79,84,66,49,49,67,33,33
dataid:
.byte 79,84,68,49,49,67,33,33
detect:
LDA #1
STA mode
LDA #2
JSR probe
BCC.S detected
LDA #0
STA mode
detected:
RTS
; Set DCB fields common to both media verification and asset reads.
dcb:
LDA #$31
STA $0300
LDA #1
LDX mode
BEQ.S setunit
LDA wanted
setunit:
STA $0301
LDA #$52
STA $0302
LDA #$40
STA $0303
LDA #15
STA $0306
LDA #0
STA $0307
STA $0309
LDA #128
STA $0308
RTS
range:
LDA #0
STA verified
next:
LDX #0
maploop:
LDA $08F1
CMP starthi,X
BCC.S mapnext
BNE.S checkend
LDA $08F0
CMP startlo,X
BCC.S mapnext
checkend:
LDA endhi,X
CMP $08F1
BCC.S mapnext
BNE.S mapfound
LDA endlo,X
CMP $08F0
BCC.S mapnext
mapfound:
SEC
LDA $08F0
SBC offsetlo,X
STA physlo
LDA $08F1
SBC offsethi,X
STA physhi
LDA units,X
TAX
JMP mapped
mapnext:
INX
CPX #13
BCC.S maploop
SEC
RTS
mapped:
STX wanted
CPX verified
BEQ.S transfer
ensure:
LDA wanted
JSR probe
BCC.S ready
JSR prompt
JMP ensure
ready:
LDA wanted
STA verified
transfer:
JSR dcb
LDA $08F2
STA $0304
LDA $08F3
STA $0305
LDA physlo
STA $030A
LDA physhi
STA $030B
JSR $E459
CLD
TYA
BMI.S retry
LDA #0
STA retried
INC $08F0
BNE.S sectorok
INC $08F1
sectorok:
CLC
LDA $08F2
ADC #128
STA $08F2
BCC.S destok
INC $08F3
destok:
DEC $08F4
BNE next
CLC
RTS
retry:
JMP recover
; Private display list uses ROM font. Never overwrite gameplay screen data.
; No DLI instructions in this list, so existing DLI vector remains untouched.
prompt:
LDA wanted
CLC
ADC #16
STA prompttext+16
LDA #17
LDX mode
BEQ.S digit
LDA wanted
CLC
ADC #16
digit:
STA prompttext+22
LDA $022F
PHA
LDA #0
STA $022F
STA $D400
LDA $0230
PHA
LDA $0231
PHA
LDA $02F4
PHA
LDA $02C5
PHA
LDA $02C6
PHA
LDA $02C8
PHA
LDA #<promptdl
STA $0230
LDA #>promptdl
STA $0231
LDA #$E0
STA $02F4
LDA #14
STA $02C5
LDA #0
STA $02C6
STA $02C8
LDA #34
STA $022F
LDA #255
STA $02FC
waitreturn:
LDA $02FC
CMP #12
BNE.S waitreturn
LDA #255
STA $02FC
LDA #0
STA $022F
STA $D400
PLA
STA $02C8
PLA
STA $02C6
PLA
STA $02C5
PLA
STA $02F4
PLA
STA $0231
PLA
STA $0230
PLA
STA $022F
RTS
wanted:
.byte 0
verified:
.byte 0
physlo:
.byte 0
physhi:
.byte 0
.org $0680
.fill 128
