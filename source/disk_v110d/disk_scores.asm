 ; scores: primary D2 sector 1036, backup 1038. Validate before writes.
JMP load
JMP save
load:
LDA #0
STA hsstatus
JSR readvalid
BCS failed
LDX #109
copyin:
LDA $0908,X
STA hsnames,X
DEX
BPL.S copyin
LDA #1
STA hsstatus
loadend:
RTS
failed:
LDA #2
STA hsstatus
RTS
save:
; Refuse to write an unrecognised disk.
JSR readvalid
BCS failed
LDX #127
LDA #0
zero:
STA $0900,X
DEX
BPL.S zero
LDX #7
magiccopy:
LDA magic,X
STA $0900,X
DEX
BPL.S magiccopy
LDX #109
copyout:
LDA hsnames,X
STA $0908,X
DEX
BPL.S copyout
JSR checksum
STA $0976
STY $0977
; Stash desired record for verification; preserve fallback until primary is verified.
LDX #127
stash:
LDA $0900,X
STA $0980,X
DEX
BPL.S stash
LDA #<1036
STA sector
JSR writeverify
BCS failed
; Mirror only after verified primary; a failure here still leaves a valid primary.
LDA #<1038
STA sector
JSR writeverify
BCS failed
LDA #1
STA hsstatus
RTS
readvalid:
LDA #<1036
STA sector
JSR read
BCS.S backup
JSR validate
BCC.S good
backup:
LDA #<1038
STA sector
JSR read
BCS bad
JSR validate
RTS
good:
CLC
RTS
writeverify:
LDX #127
restore:
LDA $0980,X
STA $0900,X
DEX
BPL.S restore
LDA #$57
LDY #$80
JSR sio
BCS bad
JSR read
BCS bad
LDX #127
verify:
LDA $0900,X
CMP $0980,X
BNE bad
DEX
BPL.S verify
CLC
RTS
read:
LDA #$52
LDY #$40
sio:
STA $0302
STY $0303
LDA #$31
STA $0300
LDA $08F5
CLC
ADC #1
STA $0301
LDA #0
STA $0304
STA $0307
STA $0309
LDA #9
STA $0305
LDA #15
STA $0306
LDA #128
STA $0308
LDA sector
STA $030A
LDA #4
STA $030B
JSR $E459
CLD
TYA
BMI bad
CLC
RTS
bad:
SEC
RTS
validate:
LDX #7
match:
LDA $0900,X
CMP magic,X
BNE bad
DEX
BPL.S match
JSR checksum
CMP $0976
BNE bad
TYA
CMP $0977
BNE bad
LDX #9
names:
LDY hsoff,X
LDA $0910,Y
BNE bad
DEX
BPL.S names
LDX #0
ordered:
LDA $096C,X
CMP $096D,X
BCC bad
BNE.S ordernext
LDA $0962,X
CMP $0963,X
BCC bad
ordernext:
INX
CPX #9
BCC.S ordered
CLC
RTS
checksum:
LDA #0
STA sum
STA xor
LDX #109
loop:
CLC
LDA sum
ADC $0908,X
STA sum
LDA xor
EOR $0908,X
STA xor
DEX
BPL.S loop
LDY xor
LDA sum
RTS
sector:
.byte 0
sum:
.byte 0
xor:
.byte 0
magic:
.byte 79,84,68,83,49,49,48,33
