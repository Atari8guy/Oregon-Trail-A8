; Shared append-only journal. Separate magic from OTHS score records.
; $8E00 load newest grave; $8E03 save a party grave. 128-byte slots.
JMP gf_load
JMP gf_save
gf_load:
LDA #0
STA gravevalid
LDA #1
STA gf_loading
JSR gf_enter
JSR gf_scan
JMP gf_exit
gf_save:
LDA #0
STA gf_loading
JSR gf_enter
JSR gf_scan
BCS gf_exit
; record: 8 magic, 15 payload, 1 checksum, commit at 127.
LDX #7
gf_magiccopy:
LDA gf_magic,X
STA $0900,X
DEX
BPL.S gf_magiccopy
LDX #8
gf_name:
LDA name0,X
STA $0908,X
DEX
BPL.S gf_name
LDA #0
STA $0910
LDA miles
STA $0911
LDA miles+1
STA $0912
LDA place
STA $0913
LDA graveepitaph
STA $0914
LDA routejump
STA $0915
LDA remain
LDX loc
BEQ.S gf_remain
LDA #255
gf_remain:
STA $0916
JSR gf_sum
STA $0917
LDY #0
gf_write:
LDA $0900,Y
CMP #255
BEQ.S gf_nextwrite
JSR gf_program
BCS gf_fail
gf_nextwrite:
INY
CPY #24
BCC.S gf_write
LDY #23
gf_verify:
LDA ($CB),Y
CMP $0900,Y
BNE.S gf_fail
DEY
BPL.S gf_verify
LDY #127
LDA #0
JSR gf_program
BCS.S gf_fail
JMP gf_exit
gf_fail:
LDA #$F0
STA $A000
JMP gf_exit
gf_scan:
LDA #$20
STA gf_bank
gf_newbank:
LDX gf_bank
STA $D500,X
LDA #0
STA @$CB
LDA #$A0
STA @$CC
gf_nextslot:
LDY #0
LDA ($CB),Y
CMP #255
BNE.S gf_occupied
LDY #127
gf_blank:
LDA ($CB),Y
CMP #255
BNE.S gf_occupied
DEY
BPL.S gf_blank
CLC
RTS
gf_occupied:
LDA gf_loading
BEQ.S gf_advance
LDY #127
LDA ($CB),Y
BNE.S gf_advance
LDY #7
gf_match:
LDA ($CB),Y
CMP gf_magic,Y
BNE.S gf_advance
DEY
BPL.S gf_match
LDY #23
gf_read:
LDA ($CB),Y
STA $0900,Y
DEY
BPL.S gf_read
JSR gf_sum
CMP $0917
BNE.S gf_advance
LDA $0910
BNE.S gf_advance
LDA $0913
CMP #18
BCS.S gf_advance
LDA $0914
CMP #3
BCS.S gf_advance
LDA $0915
CMP #3
BCS.S gf_advance
LDX #14
gf_copy:
LDA $0908,X
STA gravedata,X
DEX
BPL.S gf_copy
LDA #1
STA gravevalid
gf_advance:
CLC
LDA @$CB
ADC #128
STA @$CB
BCC.S gf_nextslot
INC @$CC
LDA @$CC
CMP #$C0
BCC gf_nextslot
INC gf_bank
LDA gf_bank
CMP #$28
BCC gf_newbank
SEC
RTS
gf_sum:
LDA #0
LDX #14
gf_sumloop:
CLC
ADC $0908,X
DEX
BPL.S gf_sumloop
RTS
gf_magic:
.text 'OTGR099'
gf_loading:
.byte 0
gf_bank:
.byte 0
gf_wanted:
.byte 0
gf_oldptr:
.word 0
gf_enter:
SEI
LDA #0
STA $D40E
STA $D400
LDA @$CB
STA gf_oldptr
LDA @$CC
STA gf_oldptr+1
RTS
gf_exit:
STA $D580
LDA $D013
STA $03FA
LDA gf_oldptr
STA @$CB
LDA gf_oldptr+1
STA @$CC
LDA $022F
STA $D400
LDA #$40
STA $D40E
CLI
RTS
gf_program:
STA gf_wanted
LDA #$AA
STA $D522
STA $B555
LDA #$55
STA $D521
STA $AAAA
LDA #$A0
STA $D522
STA $B555
LDX gf_bank
STA $D500,X
LDA gf_wanted
STA ($CB),Y
LDX #0
gf_poll:
LDA ($CB),Y
CMP gf_wanted
BEQ.S gf_programok
DEX
BNE.S gf_poll
SEC
RTS
gf_programok:
CLC
RTS
