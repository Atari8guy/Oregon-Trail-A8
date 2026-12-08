; Four 128-byte boot sectors, resident $0700-$08FF.
.byte 0,4
.word $0700,bootinit
boot:
CLD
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
BCS booterror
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
BCS booterror
LDA #252
STA $08F0
LDA #0
STA $08F1
STA $08F2
LDA #$0B
STA $08F3
LDA #26
STA $08F4
JSR $0780
BCS booterror
LDA #0
STA $0A
STA $02E7
STA $0E
LDA #$20
STA $0B
STA $02E8
STA $0F
CLC
RTS
booterror:
SEC
RTS
bootinit:
RTS
.org $0780
; Inputs 08F0/1 sector, 08F2/3 destination, 08F4 count. Updates all.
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
JSR $E459
TYA
BMI readerror
INC $08F0
BNE readsectorok
INC $08F1
readsectorok:
CLC
LDA $08F2
ADC #128
STA $08F2
BCC readptrok
INC $08F3
readptrok:
DEC $08F4
BNE readrange
CLC
RTS
readerror:
SEC
RTS
.org $08F0
.fill 16
