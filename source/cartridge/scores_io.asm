; Dedicated D2 score disk. Code overlays the engraving module, never active together.
; Entry $8E00 load; $8E03 save. D2 sector 720, 128 bytes.
JMP sl_load
JMP sl_save
sl_load:
LDA #0
STA hsstatus
JSR sl_read
BCS.S sl_return
JSR sl_validate
BCS.S sl_return
LDX #32
sl_copyin:
LDA $0908,X
STA hsnames,X
DEX
BPL.S sl_copyin
LDA $0929
STA hsdiskcheck
LDA $092A
STA hsdiskxor
LDA #1
STA hsstatus
sl_return:
RTS
sl_save:
LDA hsstatus
BEQ.S sl_return
JSR sl_read
BCS.S sl_failed
JSR sl_validate
BCS.S sl_failed
LDA $0929
CMP hsdiskcheck
BNE.S sl_failed
LDA $092A
CMP hsdiskxor
BNE.S sl_failed
LDX #32
sl_copyout:
LDA hsnames,X
STA $0908,X
DEX
BPL.S sl_copyout
JSR sl_checksum
STA $0929
STY $092A
LDA #$57
LDY #$80
JSR sl_sio
BCS.S sl_failed
; Read back the complete record rather than trusting the drive status alone.
JSR sl_read
BCS.S sl_failed
JSR sl_validate
BCS.S sl_failed
LDX #32
sl_verify:
LDA $0908,X
CMP hsnames,X
BNE.S sl_failed
DEX
BPL.S sl_verify
LDA $0929
STA hsdiskcheck
LDA $092A
STA hsdiskxor
LDA #1
STA hsstatus
RTS
sl_failed:
LDA #2
STA hsstatus
RTS
sl_read:
LDA #$52
LDY #$40
sl_sio:
STA $0302
STY $0303
LDA #$31
STA $0300
LDA #2
STA $0301
LDA #0
STA $0304
STA $0307
STA $0309
LDA #9
STA $0305
LDA #1
STA $0306
LDA #128
STA $0308
LDA #<720
STA $030A
LDA #>720
STA $030B
JSR $E459
CLD
TYA
BMI.S sl_error
CLC
RTS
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
CMP $0929
BNE.S sl_error
TYA
CMP $092A
BNE.S sl_error
; Require all three fixed-length names to be terminated.
LDA $0910
ORA $0919
ORA $0922
BNE.S sl_error
; Ranking must be descending, including equal scores.
LDX #0
sl_order:
LDA $0926,X
CMP $0927,X
BCC.S sl_error
BNE.S sl_ordernext
LDA $0923,X
CMP $0924,X
BCC.S sl_error
sl_ordernext:
INX
CPX #2
BCC.S sl_order
CLC
RTS
; Two independent simple checksums of the 33-byte record: sum modulo 256 and XOR.
sl_checksum:
LDA #0
STA sl_sum
STA sl_xor
LDX #32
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
.byte 79,84,72,83,48,57,54,33
