; Two enhanced density disks. Logical sectors 1..1040 on D1,
; 1041..1846 on D2 sector 1..806; 2497..2704 on D2 807..1014.
; Atari OS boot header, four 128-byte sectors at $0700.
.byte 0,4
.word $0700,bootinit
boot:
CLD
LDA #0
STA $08EF
JSR reload
RTS
bootinit:
RTS
reload:
LDA #0
STA $022F
STA $D400
LDA #$40
STA $D40E
LDA #5
STA $08F0
LDA #0
STA $08F1
STA $08F2
LDA #$20
STA $08F3
LDA #192
STA $08F4
JSR readrange
BCS.S bootbad
LDA #200
STA $08F0
LDA #0
STA $08F1
STA $08F2
LDA #$A2
STA $08F3
LDA #52
STA $08F4
JSR readrange
BCS.S bootbad
LDA #252
STA $08F0
LDA #0
STA $08F1
STA $08F2
LDA #$0B
STA $08F3
LDA #26
STA $08F4
JSR readrange
BCS.S bootbad
JMP loadextra
bootbad:
LDA #$22
STA $022F
SEC
RTS
.org $0780
readrange:
LDA #$31
STA $0300
LDA #1
STA $0301
LDA #$52
STA $0302
LDA #$40
STA $0303
LDA $08F2
STA $0304
LDA $08F3
STA $0305
LDA #15
STA $0306
LDA #0
STA $0307
STA $0309
LDA #128
STA $0308
LDA $08F0
STA $030A
LDA $08F1
STA $030B
CMP #4
BCC.S diskread
BNE.S diskext
LDA $08F0
CMP #17
BCC.S diskread
diskext:
LDA #2
STA $0301
LDA $08F1
CMP #9
BCS.S diskmain
SEC
LDA $08F0
SBC #$10
STA $030A
LDA $08F1
SBC #4
STA $030B
JMP diskread
diskmain:
SEC
LDA $08F0
SBC #$9A
STA $030A
LDA $08F1
SBC #6
STA $030B
diskread:
JSR $E459
CLD
TYA
BMI.S readerror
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
BNE readrange
CLC
RTS
readerror:
SEC
RTS
loadextra:
LDA #<1668
STA $08F0
LDA #>1668
STA $08F1
LDA #0
STA $08F2
LDA #$18
STA $08F3
LDA #8
STA $08F4
JSR readrange
BCS bootbad
LDA #$C0
STA $6A
STA $02E4
LDA #0
STA $0A
STA $02E7
STA $0E
LDA #$20
STA $0B
STA $02E8
STA $0F
LDA #12
STA $0342
LDX #0
JSR $E456
LDA #3
STA $0342
LDA #<editorname
STA $0344
LDA #>editorname
STA $0345
LDA #12
STA $034A
LDA #0
STA $034B
LDX #0
JSR $E456
JMP screenready
.org $0890
mainframe_enter:
LDA #0
STA $022F
STA $D400
JSR readrange
BCS.S mainframe_return
JMP $1800
.org $08A0
mainframe_return:
LDX #255
TXS
LDA #1
STA $08EF
retryreload:
JSR reload
BCS.S retryreload
JMP $2000
screenready:
LDA #$22
STA $022F
CLC
RTS
editorname:
.byte 69,58,155
.org $08EF
.byte 0
.org $08F0
.fill 16
