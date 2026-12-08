 ; graves: primary D2 sector 1037, backup 1039. Validate before writes.
JMP load
JMP save
load:
LDA #0
STA gravevalid
JSR readvalid
BCS failed
LDA $0917
BEQ.S loadend
LDX #14
copyin:
LDA $0908,X
STA gravedata,X
DEX
BPL.S copyin
LDA #1
STA gravevalid
loadend:
RTS
failed:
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
LDX #8
copyout:
LDA name0,X
STA $0908,X
DEX
BPL.S copyout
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
BEQ.S keepremain
LDA #255
keepremain:
STA $0916
LDA #1
STA $0917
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
LDA #<1037
STA sector
JSR writeverify
BCS failed
; Mirror only after verified primary; a failure here still leaves a valid primary.
LDA #<1039
STA sector
JSR writeverify
BCS failed
RTS
readvalid:
LDA #<1037
STA sector
JSR read
BCS.S backup
JSR validate
BCC.S good
backup:
LDA #<1039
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
LDA $0917
CMP #2
BCS bad
LDA $0910
BNE bad
LDA $0913
CMP #18
BCS bad
LDA $0914
CMP #3
BCS bad
LDA $0915
CMP #3
BCS bad
CLC
RTS
checksum:
LDA #0
STA sum
STA xor
LDX #15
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
.byte 79,84,68,71,49,49,48,33
