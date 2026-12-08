; Resident loader runs entirely outside the cartridge window.
; Entry after ROM has copied two pages to $0700-$08FF.
cartstart:
CLD
SEI
LDA #0
STA $D40E
STA $022F
STA $D400
STA $D580
LDA $D301
ORA #2
STA $D301
LDA #1
STA $03F8
LDA $D013
STA $03FA
LDA #5
STA $08F0
LDA #0
STA $08F1
STA $08F2
LDA #$20
STA $08F3
LDA #192
STA $08F4
JSR $0780
LDA #200
STA $08F0
LDA #0
STA $08F1
STA $08F2
LDA #$A2
STA $08F3
LDA #52
STA $08F4
JSR $0780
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
JMP cartscreen
.org $0780
; Same sector API as the disk. Cartridge banks 1..17 mirror raw ATR sectors.
; Disable interrupts while ROM overlays the OS screen and RAM at A000-BFFF.
readrange:
SEI
LDA #0
STA $D40E
readnext:
SEC
LDA $08F0
SBC #1
STA $08F5
LDA $08F1
SBC #0
ASL A
ASL A
STA $08F6
LDA $08F5
LSR A
LSR A
LSR A
LSR A
LSR A
LSR A
CLC
ADC $08F6
ADC #1
TAX
LDA $08F5
AND #63
LSR A
CLC
ADC #$A0
STA readrom+2
LDA $08F5
AND #1
BEQ readlowzero
LDA #128
readlowzero:
STA readrom+1
STA $D500,X
LDX #0
readrom:
LDA $A000,X
STA $0900,X
INX
CPX #128
BCC readrom
STA $D580
LDA $08F2
STA writedest+1
LDA $08F3
STA writedest+2
LDX #0
writecopy:
LDA $0900,X
writedest:
STA $8000,X
INX
CPX #128
BCC writecopy
INC $08F0
BNE sectorok
INC $08F1
sectorok:
CLC
LDA $08F2
ADC #128
STA $08F2
BCC destok
INC $08F3
destok:
DEC $08F4
BNE readnext
LDA $D013
STA $03FA
LDA #$40
STA $D40E
CLI
CLC
RTS
; Reopen the OS editor after recovering RAM beneath the cartridge.
cartscreen:
; Load v0.9.3 extension in unused single-line PMG base area.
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
JSR $0780
LDA #$C0
STA $6A
STA $02E4
LDA #0
STA $02E7
STA $0E
LDA #$20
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
LDA #$22
STA $022F
JMP $2000
editorname:
.byte 69,58,155
; Mode changes are performed from RAM outside both game engines.
.org $0890
mainframe_enter:
LDA #0
STA $022F
STA $D400
JSR $0780
JMP $1800
.org $08A0
mainframe_return:
; Discard the text game's nested subroutine calls before reloading.
LDX #255
TXS
LDA #1
STA $08EF
JMP $0700
.org $08EF
.byte 0
.org $08F0
.fill 16
