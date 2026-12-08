; MaxFlash 8 Mbit append-only journal: banks $20-$27, 128-byte slots (legacy 64-byte records readable).
; No erase commands. All command addresses are also inside reserved banks.
; Entry $8E00 load; $8E03 save. Executed in RAM below cartridge window.
; First byte marks occupied; byte 127 programmed last commits a record.
JMP sf_load
JMP sf_save
sf_load:
LDA #1
STA hsstatus
STA sf_loading
JSR sf_enter
JSR sf_scan
BCC.S sf_done
LDA #2
STA hsstatus
sf_done:
JMP sf_exit
sf_save:
LDA #0
STA sf_loading
JSR sf_enter
JSR sf_scan
BCS.S sf_failed
; Compose compatible record in RAM, with commit byte separate.
LDX #7
sf_magiccopy:
LDA sl_magic,X
STA $0900,X
DEX
BPL.S sf_magiccopy
LDX #109
sf_copyout:
LDA hsnames,X
STA $0908,X
DEX
BPL.S sf_copyout
JSR sl_checksum
STA $0976
STY $0977
LDY #0
sf_writeloop:
LDA $0900,Y
CMP #$FF
BEQ.S sf_writenext
JSR sf_program
BCS.S sf_failed
sf_writenext:
INY
CPY #120
BCC.S sf_writeloop
; Confirm every payload byte before marking the slot committed.
LDY #119
sf_verify:
LDA ($CB),Y
CMP $0900,Y
BNE.S sf_failed
DEY
BPL.S sf_verify
LDY #127
LDA #0
JSR sf_program
BCS.S sf_failed
LDA #1
STA hsstatus
JMP sf_exit
sf_failed:
; Read/reset only inside reserved bank, never erase.
LDA #$F0
STA $A000
LDA #2
STA hsstatus
JMP sf_exit
sf_enter:
SEI
LDA #0
STA $D40E
STA $D400
LDA @$CB
STA sf_oldptr
LDA @$CC
STA sf_oldptr+1
RTS
sf_exit:
STA $D580
LDA $D013
STA $03FA
LDA sf_oldptr
STA @$CB
LDA sf_oldptr+1
STA @$CC
LDA $022F
STA $D400
LDA #$40
STA $D40E
CLI
RTS
; Scan ascending. Recover latest fully committed valid record; skip torn writes.
; On save leave the live table untouched. Return first completely empty slot.
sf_scan:
LDA #$20
STA sf_bank
sf_newbank:
LDX sf_bank
STA $D500,X
LDA #0
STA @$CB
LDA #$A0
STA @$CC
sf_nextslot:
LDY #0
LDA ($CB),Y
CMP #$FF
BNE.S sf_occupied
; Never program a partially dirty slot even if its marker is FF.
LDY #127
sf_blank:
LDA ($CB),Y
CMP #$FF
BNE.S sf_occupied
DEY
BPL.S sf_blank
CLC
RTS
sf_occupied:
LDA sf_loading
BEQ.S sf_advance
; New records are aligned to 128 bytes. Try the full record first.
LDY #127
LDA ($CB),Y
BNE.S sf_legacy
LDY #119
sf_readcopy:
LDA ($CB),Y
STA $0900,Y
DEY
BPL.S sf_readcopy
JSR sl_validate
BCS.S sf_legacy
LDX #109
sf_copyin:
LDA $0908,X
STA hsnames,X
DEX
BPL.S sf_copyin
JMP sf_advance
sf_legacy:
; Read both halves of an older 64-byte journal pair, ascending.
JSR sl_oldload
LDA @$CB
CLC
ADC #64
STA @$CB
JSR sl_oldload
LDA @$CB
SEC
SBC #64
STA @$CB
sf_advance:
CLC
LDA @$CB
ADC #128
STA @$CB
BCC.S sf_nextslot
INC @$CC
LDA @$CC
CMP #$C0
BCC.S sf_nextslot
INC sf_bank
LDA sf_bank
CMP #$28
BCC.S sf_newbank
SEC
RTS
; AMD/SST byte program using 5555/2AAA unlock addresses in chip 0.
; Banks $22/$21 map $45555/$42AAA; low address lines match unlock.
; A=data, Y=record offset. Bounded poll; no command can erase a sector.
sf_program:
STA sf_wanted
LDA #$AA
STA $D522
STA $B555
LDA #$55
STA $D521
STA $AAAA
LDA #$A0
STA $D522
STA $B555
LDX sf_bank
STA $D500,X
LDA sf_wanted
STA ($CB),Y
LDX #0
sf_poll:
LDA ($CB),Y
CMP sf_wanted
BEQ.S sf_programok
DEX
BNE.S sf_poll
SEC
RTS
sf_programok:
CLC
RTS
sf_loading:
.byte 0
sf_bank:
.byte 0
sf_wanted:
.byte 0
sf_oldptr:
.word 0
sl_error:
SEC
RTS
sl_validate:
LDX #7
sl_magicloop:
LDA $0900,X
CMP sl_magic,X
BNE.S sl_error
DEX
BPL.S sl_magicloop
JSR sl_checksum
CMP $0976
BNE.S sl_error
TYA
CMP $0977
BNE.S sl_error
LDX #9
sl_names:
LDY hsoff,X
LDA $0910,Y
BNE.S sl_error
DEX
BPL.S sl_names
; Scores must be sorted descending.
LDX #0
sl_order:
LDA $0972-6,X
CMP $0972-5,X
BCC.S sl_error
BNE.S sl_ordernext
LDA $0962,X
CMP $0963,X
BCC.S sl_error
sl_ordernext:
INX
CPX #9
BCC.S sl_order
CLC
RTS
; Read and migrate a legacy 3-entry record if valid.
sl_oldload:
LDY #63
LDA ($CB),Y
BNE.S sl_oldret
LDY #42
sl_oldread:
LDA ($CB),Y
STA $0900,Y
DEY
BPL.S sl_oldread
LDX #7
sl_oldmagic:
LDA $0900,X
CMP sl_legacy_magic,X
BNE.S sl_oldret
DEX
BPL.S sl_oldmagic
LDX #32
JSR sl_checksum_x
CMP $0929
BNE.S sl_oldret
TYA
CMP $092A
BNE.S sl_oldret
LDA $0910
ORA $0919
ORA $0922
BNE.S sl_oldret
LDX #109
LDA #0
sl_oldclear:
STA hsnames,X
DEX
BPL.S sl_oldclear
LDX #26
sl_oldnames:
LDA $0908,X
STA hsnames,X
DEX
BPL.S sl_oldnames
LDX #2
sl_oldscores:
LDA $0923,X
STA hslo,X
LDA $0926,X
STA hshi,X
DEX
BPL.S sl_oldscores
sl_oldret:
RTS
; Two independent checksums, sum and XOR of table bytes.
sl_checksum:
LDX #109
sl_checksum_x:
LDA #0
STA sl_sum
STA sl_xor
sl_sumloop:
CLC
LDA sl_sum
ADC $0908,X
STA sl_sum
LDA sl_xor
EOR $0908,X
STA sl_xor
DEX
BPL.S sl_sumloop
LDY sl_xor
LDA sl_sum
RTS
sl_sum:
.byte 0
sl_xor:
.byte 0
sl_magic:
.byte 79,84,72,83,48,57,57,33
sl_legacy_magic:
.byte 79,84,72,83,48,57,54,33
