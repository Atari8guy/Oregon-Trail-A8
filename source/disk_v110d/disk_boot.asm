; Two enhanced-density disks, logical mapping in layout.py and disk_swap.asm.
; D1 boot/history/Mainframe; D2 complete graphical runtime and saves.
; Atari OS boot header, four 128-byte sectors at $0700.
.byte 0,4
.word $0700,bootinit
boot:
JMP bootstrap
.byte 79,84,66,49,49,67,33,33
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
JMP loadextra
bootbad:
LDA #$22
STA $022F
SEC
RTS
.org $0780
readrange:
JMP $0480
bootstrap:
CLD
LDA #0
STA $08EF
STA $08F5
LDA #$31
STA $0300
LDA #1
STA $0301
LDA #$52
STA $0302
LDA #$40
STA $0303
LDA #0
STA $0304
LDA #4
STA $0305
LDA #15
STA $0306
LDA #0
STA $0307
STA $0309
LDA #128
STA $0308
LDA #<278
STA $030A
LDA #>278
STA $030B
LDA #6
STA $08F4
boothelper:
LDA #$40
STA $0303
JSR $E459
CLD
TYA
BMI.S helperbad
INC $030A
CLC
LDA $0304
ADC #128
STA $0304
BCC.S helpernext
INC $0305
helpernext:
DEC $08F4
BNE.S boothelper
JSR $0483
JMP reload
helperbad:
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
promptdl:
.byte $70,$70,$70,$70,$70,$70,$70,$42,<prompttext,>prompttext,$41,<promptdl,>promptdl
prompttext:
.byte 0,0,0,0,41,46,51,37,50,52,0,36,41,51,43,0,17,0,41,46,0,36,17,0,13,0,50,37,52,53,50,46,0,0,0,0,0,0,0,0
.org $08EF
.byte 0
.org $08F0
.fill 5
mode:
.byte 0
.fill 10
